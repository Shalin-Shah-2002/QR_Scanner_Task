import 'package:get/get.dart';
import '../bindings/app_binding.dart';
import '../screens/scanner_screen.dart';
import '../screens/history_screen.dart';

class AppRoutes {
  static const scanner = '/';
  static const history = '/history';

  static List<GetPage> routes = [
    GetPage(
      name: scanner,
      page: () => const ScannerScreen(),
      binding: AppBinding(),
    ),
    GetPage(
      name: history,
      page: () => const HistoryScreen(),
      binding: AppBinding(),
    ),
  ];
}
