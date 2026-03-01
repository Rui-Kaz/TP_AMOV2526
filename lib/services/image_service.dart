import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

class ImageService {
  static final ImagePicker _picker = ImagePicker();

  /// Pick an image from gallery, compress it, and save locally.
  /// [targetName] is the desired filename (e.g., "convento.jpg").
  /// [isIcon] determines save location (icon/ vs imagens/).
  /// Returns the absolute path of the saved file, or null if cancelled.
  static Future<String?> pickAndSaveImage({
    required String targetName,
    bool isIcon = false,
  }) async {
    try {
      final XFile? picked = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: isIcon ? 512 : 1200,
        maxHeight: isIcon ? 512 : 1200,
        imageQuality: isIcon ? 80 : 75,
      );

      if (picked == null) return null;

      final appDir = await getApplicationDocumentsDirectory();
      final subDir = isIcon ? 'icon' : 'imagens';
      final targetDir = Directory(p.join(appDir.path, subDir));

      if (!await targetDir.exists()) {
        await targetDir.create(recursive: true);
      }

      // Ensure filename ends with .jpg
      String fileName = targetName;
      if (!fileName.toLowerCase().endsWith('.jpg') &&
          !fileName.toLowerCase().endsWith('.png')) {
        fileName = '$fileName.jpg';
      }

      final targetPath = p.join(targetDir.path, fileName);

      // Compress and save
      final XFile? compressed = await FlutterImageCompress.compressAndGetFile(
        picked.path,
        targetPath,
        minWidth: isIcon ? 256 : 800,
        minHeight: isIcon ? 256 : 600,
        quality: isIcon ? 80 : 70,
      );

      if (compressed != null) {
        return compressed.path;
      }

      // Fallback: just copy the file
      final File source = File(picked.path);
      final File copied = await source.copy(targetPath);
      return copied.path;
    } catch (e) {
      debugPrint('Error picking/saving image: $e');
      return null;
    }
  }

  /// Resolve an image path to the correct ImageProvider.
  /// - If it's an absolute path and file exists → FileImage
  /// - If it starts with 'imagens/' or 'icon/' → try local file first, then AssetImage
  /// - Otherwise → placeholder
  static ImageProvider resolveImageProvider(String imagePath) {
    if (imagePath.isEmpty) {
      return const AssetImage('assets/icon/icon.png');
    }

    // Absolute path (user-uploaded image)
    if (p.isAbsolute(imagePath)) {
      final file = File(imagePath);
      if (file.existsSync()) {
        return FileImage(file);
      }
      return const AssetImage('assets/icon/icon.png');
    }

    // Relative path - try asset
    return AssetImage('assets/$imagePath');
  }

  /// Build an Image widget with proper error handling and placeholder fallback.
  static Widget buildImage(
    String imagePath, {
    double? width,
    double? height,
    BoxFit fit = BoxFit.cover,
    BorderRadius? borderRadius,
  }) {
    Widget imageWidget;

    if (imagePath.isEmpty) {
      imageWidget = _buildPlaceholder(width: width, height: height);
    } else if (p.isAbsolute(imagePath)) {
      // User-uploaded image (absolute path)
      final file = File(imagePath);
      if (file.existsSync()) {
        imageWidget = Image.file(
          file,
          width: width,
          height: height,
          fit: fit,
          errorBuilder: (context, error, stack) =>
              _buildPlaceholder(width: width, height: height),
        );
      } else {
        imageWidget = _buildPlaceholder(width: width, height: height);
      }
    } else {
      // Asset image (relative path)
      imageWidget = Image.asset(
        'assets/$imagePath',
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (context, error, stack) =>
            _buildPlaceholder(width: width, height: height),
      );
    }

    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius, child: imageWidget);
    }
    return imageWidget;
  }

  static Widget _buildPlaceholder({double? width, double? height}) {
    return Container(
      width: width,
      height: height,
      color: Colors.grey[300],
      child: const Icon(Icons.image_not_supported, size: 32, color: Colors.grey),
    );
  }

  /// Generate a sanitized file name from a display name
  static String generateFileName(String displayName) {
    return displayName
        .toLowerCase()
        .replaceAll(RegExp(r'[^\w\s-]'), '')
        .replaceAll(RegExp(r'\s+'), '_')
        .replaceAll(RegExp(r'-+'), '_');
  }
}

