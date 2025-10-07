import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/scan_record.dart';

class StorageService {
  static const String _historyKey = 'scan_history';
  static const int _maxHistoryItems = 10;

  static StorageService? _instance;
  SharedPreferences? _prefs;

  StorageService._();

  static StorageService get instance {
    _instance ??= StorageService._();
    return _instance!;
  }

  // For testing - reset the singleton instance
  static void resetInstance() {
    _instance = null;
  }

  // Initialize SharedPreferences
  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  // Get all scan history
  Future<List<ScanRecord>> getHistory() async {
    await init();

    final historyJson = _prefs!.getString(_historyKey);
    if (historyJson == null) {
      return [];
    }

    try {
      final List<dynamic> decoded = jsonDecode(historyJson);
      return decoded
          .map((item) => ScanRecord.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      // If there's an error parsing, return empty list and clear corrupted data
      await clearHistory();
      return [];
    }
  }

  // Add a new scan record to history
  Future<void> addScanRecord(ScanRecord record) async {
    await init();

    List<ScanRecord> history = await getHistory();

    // Check if this is a duplicate of the most recent scan
    // (to avoid adding the same code multiple times in quick succession)
    if (history.isNotEmpty &&
        history.first.content == record.content &&
        DateTime.now().difference(history.first.timestamp).inSeconds < 5) {
      return; // Skip duplicate
    }

    // Add to the beginning of the list
    history.insert(0, record);

    // Keep only the most recent items
    if (history.length > _maxHistoryItems) {
      history = history.take(_maxHistoryItems).toList();
    }

    // Save back to storage
    await _saveHistory(history);
  }

  // Clear all history
  Future<void> clearHistory() async {
    await init();
    await _prefs!.remove(_historyKey);
  }

  // Private method to save history to storage
  Future<void> _saveHistory(List<ScanRecord> history) async {
    await init();

    final historyJson = jsonEncode(
      history.map((record) => record.toJson()).toList(),
    );

    await _prefs!.setString(_historyKey, historyJson);
  }

  // Get history count
  Future<int> getHistoryCount() async {
    final history = await getHistory();
    return history.length;
  }

  // Remove a specific record by id
  Future<void> removeRecord(String id) async {
    await init();

    List<ScanRecord> history = await getHistory();
    history.removeWhere((record) => record.id == id);

    await _saveHistory(history);
  }

  // Check if history is empty
  Future<bool> isHistoryEmpty() async {
    final history = await getHistory();
    return history.isEmpty;
  }
}
