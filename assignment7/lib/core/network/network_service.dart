import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart';

import '../constants/api_constants.dart';

/// Monitors device network interfaces via `connectivity_plus` combined with a
/// real `HTTP HEAD` probe to [ApiConstants.baseUrl].
class NetworkService extends GetxService {
  NetworkService({
    Connectivity? connectivity,
    Dio? probeDio,
  })  : _connectivity = connectivity ?? Connectivity(),
        _probeDio = probeDio ??
            Dio(
              BaseOptions(
                baseUrl: ApiConstants.baseUrl,
                connectTimeout: const Duration(seconds: 5),
                receiveTimeout: const Duration(seconds: 5),
                sendTimeout: const Duration(seconds: 5),
                validateStatus: (status) => status != null && status < 500,
              ),
            );

  final Connectivity _connectivity;
  final Dio _probeDio;

  final isOnline = true.obs;
  final isChecking = false.obs;
  final justRestored = false.obs;

  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;
  Timer? _offlineRetryTimer;
  Timer? _restoredBannerTimer;

  /// Performs initial network check and starts listening for connectivity changes.
  Future<NetworkService> init() async {
    await checkConnection();
    _connectivitySub = _connectivity.onConnectivityChanged.listen((results) {
      _handleConnectivityResults(results);
    });
    return this;
  }

  Future<void> _handleConnectivityResults(
    List<ConnectivityResult> results,
  ) async {
    final hasInterface =
        results.isNotEmpty && !results.every((r) => r == ConnectivityResult.none);

    if (!hasInterface) {
      _setOnline(false);
      return;
    }

    await checkConnection();
  }

  /// Verifies real reachability to the live server using an HTTP HEAD request.
  Future<bool> checkConnection() async {
    if (isChecking.value) return isOnline.value;

    isChecking.value = true;
    try {
      final results = await _connectivity.checkConnectivity();
      final hasInterface = results.isNotEmpty &&
          !results.every((r) => r == ConnectivityResult.none);

      if (!hasInterface) {
        _setOnline(false);
        return false;
      }

      final response = await _probeDio.head<void>('/');
      final reachable = response.statusCode != null && response.statusCode! < 500;
      _setOnline(reachable);
      return reachable;
    } on DioException catch (e) {
      // Any non-5xx HTTP response proves the server is reachable over the network.
      final status = e.response?.statusCode;
      if (status != null && status < 500) {
        _setOnline(true);
        return true;
      }
      _setOnline(false);
      return false;
    } catch (_) {
      _setOnline(false);
      return false;
    } finally {
      isChecking.value = false;
    }
  }

  void _setOnline(bool online) {
    final wasOffline = !isOnline.value;
    isOnline.value = online;

    if (online) {
      _offlineRetryTimer?.cancel();
      _offlineRetryTimer = null;

      if (wasOffline) {
        justRestored.value = true;
        _restoredBannerTimer?.cancel();
        _restoredBannerTimer = Timer(const Duration(seconds: 3), () {
          justRestored.value = false;
        });
      }
    } else {
      justRestored.value = false;
      _offlineRetryTimer ??= Timer.periodic(
        const Duration(seconds: 12),
        (_) => checkConnection(),
      );
    }
  }

  @override
  void onClose() {
    _connectivitySub?.cancel();
    _offlineRetryTimer?.cancel();
    _restoredBannerTimer?.cancel();
    super.onClose();
  }
}
