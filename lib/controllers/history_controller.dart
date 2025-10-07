import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/scan_record.dart';
import '../services/storage_service.dart';

class HistoryController extends GetxController {
  // Reactive variables
  final scanHistory = <ScanRecord>[].obs;
  final isLoading = false.obs;
  final isEmpty = true.obs;

  @override
  void onInit() {
    super.onInit();
    loadHistory();
  }

  // Load history from storage
  Future<void> loadHistory() async {
    isLoading.value = true;
    try {
      final history = await StorageService.instance.getHistory();
      scanHistory.assignAll(history);
      isEmpty.value = history.isEmpty;
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to load history: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Refresh history
  Future<void> refreshHistory() async {
    await loadHistory();
  }

  // Clear all history with confirmation
  void clearHistoryWithConfirmation() {
    Get.dialog(
      AlertDialog(
        title: const Text('Clear History'),
        content: const Text(
          'Are you sure you want to clear all scan history? This action cannot be undone.',
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              Get.back();
              clearHistory();
            },
            child: const Text('Clear', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  // Clear all history
  Future<void> clearHistory() async {
    try {
      await StorageService.instance.clearHistory();
      scanHistory.clear();
      isEmpty.value = true;

      Get.snackbar(
        'History Cleared',
        'All scan history has been cleared',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to clear history: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  // Remove a single record
  Future<void> removeRecord(String id) async {
    try {
      await StorageService.instance.removeRecord(id);
      scanHistory.removeWhere((record) => record.id == id);
      isEmpty.value = scanHistory.isEmpty;

      Get.snackbar(
        'Removed',
        'Scan record removed from history',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to remove record: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  // Copy record content to clipboard
  void copyRecord(ScanRecord record) {
    Clipboard.setData(ClipboardData(text: record.content));
    Get.snackbar(
      'Copied',
      'Text copied to clipboard',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
    );
  }

  // Open URL from record
  Future<void> openUrl(ScanRecord record) async {
    if (!record.isUrl) return;

    try {
      String url = record.content.trim();

      // Add https:// if missing
      if (!url.startsWith('http://') && !url.startsWith('https://')) {
        url = 'https://$url';
      }

      final uri = Uri.parse(url);

      // Debug: Show what URL we're trying to open
      print('Attempting to open URL: $url');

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

  // Show record details
  void showRecordDetails(ScanRecord record) {
    Get.dialog(
      AlertDialog(
        title: Text(record.isUrl ? 'URL Details' : 'Text Details'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Content:', style: Get.textTheme.titleSmall),
            const SizedBox(height: 8),
            SelectableText(
              record.content,
              style: Get.textTheme.bodyMedium?.copyWith(
                color: record.isUrl ? Colors.blue[700] : Colors.black87,
                fontWeight: record.isUrl ? FontWeight.w500 : FontWeight.normal,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Scanned: ${record.detailedTimestamp}',
              style: Get.textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            Text(
              'Type: ${record.isUrl ? 'URL' : 'Text'}',
              style: Get.textTheme.bodySmall,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => copyRecord(record),
            child: const Text('Copy'),
          ),
          if (record.isUrl)
            TextButton(
              onPressed: () {
                Get.back();
                openUrl(record);
              },
              child: const Text('Open URL'),
            ),
          TextButton(onPressed: () => Get.back(), child: const Text('Close')),
        ],
      ),
    );
  }

  // Go back to scanner
  void goBackToScanner() {
    Get.back();
  }
}
