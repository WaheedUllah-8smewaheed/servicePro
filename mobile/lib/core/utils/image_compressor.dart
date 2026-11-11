import 'package:flutter/foundation.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:mobile/core/config/app_config.dart';

class CompressedImageData {
  const CompressedImageData({
    required this.bytes,
    required this.filename,
  });

  final Uint8List bytes;
  final String filename;
}

abstract final class ImageCompressor {
  static Future<CompressedImageData> compress(XFile file) async {
    final originalBytes = await file.readAsBytes();
    final filename = file.name.isNotEmpty ? file.name : 'upload.jpg';

    if (kIsWeb) {
      // image_picker on web already honors maxWidth/maxHeight/imageQuality when supported;
      // flutter_image_compress web can also be attempted with safe fallback.
      try {
        final compressed = await FlutterImageCompress.compressWithList(
          originalBytes,
          minWidth: AppConfig.maxImageDimension,
          minHeight: AppConfig.maxImageDimension,
          quality: AppConfig.imageQuality,
        );
        if (compressed.isNotEmpty && compressed.length < originalBytes.length) {
          return CompressedImageData(bytes: compressed, filename: filename);
        }
      } catch (_) {
        // Fallback to original bytes on unsupported browsers/environments
      }
      return CompressedImageData(bytes: originalBytes, filename: filename);
    }

    try {
      final compressed = await FlutterImageCompress.compressWithList(
        originalBytes,
        minWidth: AppConfig.maxImageDimension,
        minHeight: AppConfig.maxImageDimension,
        quality: AppConfig.imageQuality,
      );
      if (compressed.isNotEmpty) {
        return CompressedImageData(bytes: compressed, filename: filename);
      }
    } catch (_) {
      // Fallback if running inside widget tests or unsupported host
    }
    return CompressedImageData(bytes: originalBytes, filename: filename);
  }
}
