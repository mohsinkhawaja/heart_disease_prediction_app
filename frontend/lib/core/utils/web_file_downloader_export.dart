// lib/core/utils/web_file_downloader_export.dart
// Conditional export that selects the correct implementation based on platform

export 'web_file_downloader_stub.dart'
    if (dart.library.html) 'web_file_downloader.dart';
