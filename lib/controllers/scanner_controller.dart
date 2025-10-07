import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/scan_record.dart';
import '../services/storage_service.dart';
import '../utils/url_debug_helper.dart';

class ScannerController extends GetxController {
  // Mobile scanner controller
  late MobileScannerController mobileScannerController;

  // Reactive variables
  final isScanning = true.obs;
  final currentScanResult = Rxn<ScanRecord>();
  final isFlashOn = false.obs;
  final showResult = false.obs;
  final isProcessing = false.obs;

  @override
  void onInit() {
    super.onInit();
    initializeScanner();
  }

  @override
  void onClose() {
    mobileScannerController.dispose();
    super.onClose();
  }

  // Initialize the mobile scanner
  void initializeScanner() {
    mobileScannerController = MobileScannerController(
      detectionSpeed: DetectionSpeed.noDuplicates,
      facing: CameraFacing.back,
      torchEnabled: false,
    );
  }

  // Handle barcode detection
  void onDetect(BarcodeCapture capture) async {
    if (isProcessing.value) return;

    final List<Barcode> barcodes = capture.barcodes;
    if (barcodes.isEmpty) return;

    final barcode = barcodes.first;
    final String? code = barcode.rawValue;

    if (code == null || code.isEmpty) return;

    isProcessing.value = true;

    try {
      // Debug: Print the scanned content
      print('Scanned content: "$code"');

      // Debug URL detection
      UrlDebugHelper.debugUrlDetection(code);

      // Create scan record
      final scanRecord = ScanRecord.create(code);

      // Debug: Print whether it's detected as URL
      print('Detected as URL: ${scanRecord.isUrl}');

      currentScanResult.value = scanRecord;

      // Save to history
      await StorageService.instance.addScanRecord(scanRecord);

      // Show result overlay
      showResult.value = true;

      // Pause scanning temporarily
      isScanning.value = false;

      // Provide haptic feedback
      HapticFeedback.lightImpact();
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to process scan: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isProcessing.value = false;
    }
  }

  // Toggle flashlight
  void toggleFlash() {
    isFlashOn.value = !isFlashOn.value;
    mobileScannerController.toggleTorch();
  }

  // Copy result to clipboard
  void copyResult() {
    if (currentScanResult.value != null) {
      Clipboard.setData(ClipboardData(text: currentScanResult.value!.content));
      Get.snackbar(
        'Copied',
        'Text copied to clipboard',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );
    }
  }

  // Open URL in browser
  void openUrl() async {
    if (currentScanResult.value?.isUrl == true) {
      try {
        String url = currentScanResult.value!.content.trim();

        // Add https:// if missing
        if (!url.startsWith('http://') && !url.startsWith('https://')) {
          url = 'https://$url';
        }

        final uri = Uri.parse(url);

        // Debug the URL launch process
        await UrlDebugHelper.debugUrl(url);

        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        } else {
          Get.snackbar(
            'Error',
            'Cannot open this URL: $url',
            snackPosition: SnackPosition.BOTTOM,
            duration: const Duration(seconds: 3),
          );
        }
      } catch (e) {
        Get.snackbar(
          'Error',
          'Failed to open URL: $e',
          snackPosition: SnackPosition.BOTTOM,
          duration: const Duration(seconds: 3),
        );
      }
    }
  }

  // Resume scanning
  void resumeScanning() {
    showResult.value = false;
    currentScanResult.value = null;
    isScanning.value = true;
  }

  // Navigate to history
  void goToHistory() {
    Get.toNamed('/history');
  }
}
