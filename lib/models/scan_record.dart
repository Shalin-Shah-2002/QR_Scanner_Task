import 'package:intl/intl.dart';

class ScanRecord {
  final String id;
  final String content;
  final bool isUrl;
  final DateTime timestamp;

  ScanRecord({
    required this.id,
    required this.content,
    required this.isUrl,
    required this.timestamp,
  });

  factory ScanRecord.fromJson(Map<String, dynamic> json) {
    return ScanRecord(
      id: json['id'] as String,
      content: json['content'] as String,
      isUrl: json['isUrl'] as bool,
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'content': content,
      'isUrl': isUrl,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  String get formattedTimestamp {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inDays < 1) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return DateFormat('MMM d, y').format(timestamp);
    }
  }

  String get detailedTimestamp {
    return DateFormat('MMM d, y \'at\' h:mm a').format(timestamp);
  }

  String get preview {
    if (content.length <= 50) {
      return content;
    }
    return '${content.substring(0, 50)}...';
  }

  static bool isValidUrl(String content) {
    try {
      String urlToTest = content.trim();
      if (!urlToTest.startsWith('http://') &&
          !urlToTest.startsWith('https://')) {
        if (urlToTest.contains('.') && !urlToTest.contains(' ')) {
          urlToTest = 'https://$urlToTest';
        }
      }
      final uri = Uri.parse(urlToTest);
      if (!uri.hasScheme ||
          !(uri.scheme.toLowerCase() == 'http' ||
              uri.scheme.toLowerCase() == 'https')) {
        return false;
      }
      if (!uri.hasAuthority || uri.host.isEmpty) {
        return false;
      }
      if (uri.host == 'localhost') {
        return true;
      }
      if (uri.host.startsWith('.') || uri.host.endsWith('.')) {
        return false;
      }
      if (!uri.host.contains('.') && uri.host != 'localhost') {
        return false;
      }
      return true;
    } catch (e) {
      return false;
    }
  }

  factory ScanRecord.create(String content) {
    return ScanRecord(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      content: content,
      isUrl: isValidUrl(content),
      timestamp: DateTime.now(),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ScanRecord && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
