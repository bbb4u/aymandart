/// Represents RFC 7807 ProblemDetails / ASP.NET Core HttpValidationProblemDetails.
class ProblemDetails {
  const ProblemDetails({
    this.type,
    this.title,
    this.status,
    this.detail,
    this.instance,
    this.errors = const {},
  });

  final String? type;
  final String? title;
  final int? status;
  final String? detail;
  final String? instance;
  final Map<String, List<String>> errors;

  factory ProblemDetails.fromJson(Map<String, dynamic> json) {
    final parsedErrors = <String, List<String>>{};
    final rawErrors = json['errors'];

    if (rawErrors is Map) {
      rawErrors.forEach((key, value) {
        final field = key.toString();
        if (value is List) {
          final messages = value
              .map((item) => item?.toString().trim() ?? '')
              .where((msg) => msg.isNotEmpty)
              .toList();
          if (messages.isNotEmpty) {
            parsedErrors[field] = messages;
          }
        } else if (value != null && value.toString().trim().isNotEmpty) {
          parsedErrors[field] = [value.toString().trim()];
        }
      });
    }

    return ProblemDetails(
      type: json['type'] as String?,
      title: json['title'] as String?,
      status: json['status'] is int
          ? json['status'] as int
          : int.tryParse(json['status']?.toString() ?? ''),
      detail: json['detail'] as String?,
      instance: json['instance'] as String?,
      errors: parsedErrors,
    );
  }

  /// Extracts the most informative human-readable message from ProblemDetails.
  String? get primaryMessage {
    if (errors.isNotEmpty) {
      final flattened = errors.values.expand((messages) => messages).toList();
      if (flattened.isNotEmpty) {
        return flattened.join('\n');
      }
    }

    if (detail != null && detail!.trim().isNotEmpty) {
      return detail!.trim();
    }

    if (title != null && title!.trim().isNotEmpty) {
      return title!.trim();
    }

    return null;
  }
}
