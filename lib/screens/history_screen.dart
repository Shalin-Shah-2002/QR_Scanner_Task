import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/history_controller.dart';
import '../models/scan_record.dart';

class HistoryScreen extends GetView<HistoryController> {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan History'),
        actions: [
          Obx(
            () => controller.isEmpty.value
                ? const SizedBox.shrink()
                : IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: controller.clearHistoryWithConfirmation,
                    tooltip: 'Clear all history',
                  ),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.isEmpty.value) {
          return const _EmptyHistoryWidget();
        }

        return RefreshIndicator(
          onRefresh: controller.refreshHistory,
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: controller.scanHistory.length,
            itemBuilder: (context, index) {
              final record = controller.scanHistory[index];
              return _HistoryItem(
                record: record,
                onTap: () => controller.showRecordDetails(record),
                onCopy: () => controller.copyRecord(record),
                onOpenUrl: record.isUrl
                    ? () => controller.openUrl(record)
                    : null,
                onDelete: () => controller.removeRecord(record.id),
              );
            },
          ),
        );
      }),
    );
  }
}

class _HistoryItem extends StatelessWidget {
  final ScanRecord record;
  final VoidCallback onTap;
  final VoidCallback onCopy;
  final VoidCallback? onOpenUrl;
  final VoidCallback onDelete;

  const _HistoryItem({
    required this.record,
    required this.onTap,
    required this.onCopy,
    this.onOpenUrl,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _TypeBadge(isUrl: record.isUrl),
                  const Spacer(),
                  Text(
                    record.formattedTimestamp,
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
                  ),
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      switch (value) {
                        case 'copy':
                          onCopy();
                          break;
                        case 'open':
                          onOpenUrl?.call();
                          break;
                        case 'delete':
                          onDelete();
                          break;
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'copy',
                        child: Row(
                          children: [
                            Icon(Icons.copy, size: 20),
                            SizedBox(width: 8),
                            Text('Copy'),
                          ],
                        ),
                      ),
                      if (record.isUrl)
                        const PopupMenuItem(
                          value: 'open',
                          child: Row(
                            children: [
                              Icon(Icons.open_in_browser, size: 20),
                              SizedBox(width: 8),
                              Text('Open URL'),
                            ],
                          ),
                        ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete, size: 20, color: Colors.red),
                            SizedBox(width: 8),
                            Text('Delete', style: TextStyle(color: Colors.red)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: record.isUrl ? Colors.blue[50] : Colors.grey[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: record.isUrl ? Colors.blue[200]! : Colors.grey[200]!,
                  ),
                ),
                child: Text(
                  record.preview,
                  style: TextStyle(
                    fontSize: 14,
                    fontFamily: 'monospace',
                    color: record.isUrl ? Colors.blue[700] : Colors.black87,
                    fontWeight: record.isUrl
                        ? FontWeight.w500
                        : FontWeight.normal,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onCopy,
                      icon: const Icon(Icons.copy, size: 16),
                      label: const Text('Copy'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                      ),
                    ),
                  ),
                  if (record.isUrl) ...[
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: onOpenUrl,
                        icon: const Icon(Icons.open_in_browser, size: 16),
                        label: const Text('Open'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TypeBadge extends StatelessWidget {
  final bool isUrl;

  const _TypeBadge({required this.isUrl});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isUrl ? Colors.blue[50] : Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isUrl ? Colors.blue[200]! : Colors.grey[300]!,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isUrl ? Icons.link : Icons.text_fields,
            size: 14,
            color: isUrl ? Colors.blue[700] : Colors.grey[600],
          ),
          const SizedBox(width: 4),
          Text(
            isUrl ? 'URL' : 'Text',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: isUrl ? Colors.blue[700] : Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyHistoryWidget extends StatelessWidget {
  const _EmptyHistoryWidget();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.qr_code_scanner, size: 80, color: Colors.grey[400]),
            const SizedBox(height: 24),
            Text(
              'No Scan History',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: Colors.grey[600],
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Start scanning QR codes to see your history here',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: Colors.grey[500]),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () => Get.back(),
              icon: const Icon(Icons.qr_code_scanner),
              label: const Text('Start Scanning'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
