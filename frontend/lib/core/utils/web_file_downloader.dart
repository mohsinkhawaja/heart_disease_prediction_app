// lib/core/utils/web_file_downloader.dart
// Web-specific implementation using dart:html

import 'dart:html' as html;

class WebFileDownloader {
  /// Downloads bytes as a file in the browser
  static void downloadBytes(List<int> bytes, String fileName) {
    final blob = html.Blob([bytes]);
    final url = html.Url.createObjectUrlFromBlob(blob);
    html.AnchorElement(href: url)
      ..setAttribute("download", fileName)
      ..click();
    html.Url.revokeObjectUrl(url);
  }
}
