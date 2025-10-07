import 'package:get/get.dart';
import '../controllers/scanner_controller.dart';
import '../controllers/history_controller.dart';

class AppBinding extends Bindings {
  @override
  void dependencies() {
    // Lazy load controllers
    Get.lazyPut<ScannerController>(() => ScannerController());
    Get.lazyPut<HistoryController>(() => HistoryController());
  }
}
