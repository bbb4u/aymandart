import 'package:get/get.dart';

/// MainNavController manages the bottom navigation bar active tab index.
/// Utilizes GetBuilder notification and reactive bindings.
class MainNavController extends GetxController {
  int currentIndex = 0;

  void changeTab(int index) {
    if (currentIndex != index) {
      currentIndex = index;
      update(); // Updates GetBuilder<MainNavController>
    }
  }
}
