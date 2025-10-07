import 'package:url_launcher/url_launcher.dart';

class UrlDebugHelper {
  static Future<void> debugUrl(String originalUrl) async {
    print('=== URL Debug Info ===');
    print('Original URL: "$originalUrl"');

    // Test the URL as-is
    try {
      final uri1 = Uri.parse(originalUrl);
      print('Parsed original URI: ${uri1.toString()}');
      print('Has scheme: ${uri1.hasScheme}, Scheme: ${uri1.scheme}');
      print('Has authority: ${uri1.hasAuthority}, Host: ${uri1.host}');

      final canLaunch1 = await canLaunchUrl(uri1);
      print('Can launch original URL: $canLaunch1');
    } catch (e) {
      print('Error parsing original URL: $e');
    }

    // Test with https:// prefix if missing
    String modifiedUrl = originalUrl.trim();
    if (!modifiedUrl.startsWith('http://') &&
        !modifiedUrl.startsWith('https://')) {
      modifiedUrl = 'https://$modifiedUrl';

      try {
        final uri2 = Uri.parse(modifiedUrl);
        print('Modified URL: "$modifiedUrl"');
        print('Parsed modified URI: ${uri2.toString()}');
        print('Has scheme: ${uri2.hasScheme}, Scheme: ${uri2.scheme}');
        print('Has authority: ${uri2.hasAuthority}, Host: ${uri2.host}');

        final canLaunch2 = await canLaunchUrl(uri2);
        print('Can launch modified URL: $canLaunch2');
      } catch (e) {
        print('Error parsing modified URL: $e');
      }
    }

    print('====================');
  }

  static void debugUrlDetection(String content) {
    print('=== URL Detection Debug ===');
    print('Content: "$content"');

    // Check what our detection logic thinks
    try {
      String urlToTest = content.trim();
      print('Trimmed content: "$urlToTest"');

      if (!urlToTest.startsWith('http://') &&
          !urlToTest.startsWith('https://')) {
        if (urlToTest.contains('.') && !urlToTest.contains(' ')) {
          urlToTest = 'https://$urlToTest';
          print('Auto-prefixed: "$urlToTest"');
        }
      }

      final uri = Uri.parse(urlToTest);
      print('Final URI: ${uri.toString()}');
      print('Scheme: ${uri.scheme}, Host: ${uri.host}');
      print('Has scheme: ${uri.hasScheme}, Has authority: ${uri.hasAuthority}');
    } catch (e) {
      print('Error in detection: $e');
    }

    print('===========================');
  }
}
