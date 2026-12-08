import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gal/gal.dart';
import 'package:kolaa/core/constants/app_strings.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class ExportResult {
  const ExportResult({
    required this.success,
    this.errorMessage,
    this.fileName,
  });

  final bool success;
  final String? errorMessage;
  final String? fileName;
}

/// Captures the collage [RepaintBoundary] to PNG bytes, exports to the
/// device gallery via `gal`, and shares directly via native OS share sheet.
class CollageExportService {
  const CollageExportService();

  /// Builds a clean lowercase export filename using `_` for title spaces and
  /// `-` to separate the app identity suffix (`kolaa`) and date (`YYYYMMDD-HHmm`).
  /// Example: `liburan_bali-kolaa-20261208-0135`
  static String buildExportFileName(String title, {DateTime? now}) {
    final sanitized = title
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'_+'), '_')
        .replaceAll(RegExp(r'^_|_$'), '');
    final baseName = sanitized.isEmpty ? 'kolase' : sanitized;
    final dt = now ?? DateTime.now();
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '$baseName-kolaa-$y$m$d-$hh$mm';
  }

  /// Renders the widget bound to [boundaryKey] into PNG bytes.
  Future<Uint8List?> capturePng(
    GlobalKey boundaryKey, {
    double pixelRatio = 3.0,
  }) async {
    final renderObject = boundaryKey.currentContext?.findRenderObject();
    if (renderObject is! RenderRepaintBoundary) {
      return null;
    }

    final ui.Image image = await renderObject.toImage(pixelRatio: pixelRatio);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    return byteData?.buffer.asUint8List();
  }

  /// Saves PNG bytes directly into the device's Gallery under the "Kolaa" album.
  Future<ExportResult> saveToGallery(
    Uint8List pngBytes, {
    String? title,
  }) async {
    try {
      final hasPermission = await Gal.hasPermission(toAlbum: true);
      if (!hasPermission) {
        final granted = await Gal.requestPermission(toAlbum: true);
        if (!granted) {
          return const ExportResult(
            success: false,
            errorMessage: AppStrings.exportPermissionError,
          );
        }
      }

      final fileName =
          buildExportFileName(title ?? AppStrings.defaultExportBaseTitle);
      await Gal.putImageBytes(
        pngBytes,
        album: AppStrings.galleryAlbumName,
        name: fileName,
      );
      return ExportResult(success: true, fileName: fileName);
    } on GalException catch (e) {
      return ExportResult(
        success: false,
        errorMessage: AppStrings.exportGalleryErrorWithCode(e.type.name),
      );
    } catch (_) {
      return const ExportResult(
        success: false,
        errorMessage: AppStrings.exportGalleryGenericError,
      );
    }
  }

  /// Shares PNG bytes directly to social media or other apps via native share sheet.
  Future<ExportResult> shareImage(
    Uint8List pngBytes, {
    String? title,
    Rect? sharePositionOrigin,
  }) async {
    try {
      final tempDir = await getTemporaryDirectory();
      final fileName =
          buildExportFileName(title ?? AppStrings.defaultExportBaseTitle);
      final file = File(
        '${tempDir.path}${Platform.pathSeparator}$fileName.png',
      );
      await file.writeAsBytes(pngBytes, flush: true);

      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: 'image/png', name: '$fileName.png')],
          subject: title ?? AppStrings.defaultShareSubject,
          sharePositionOrigin: sharePositionOrigin,
        ),
      );
      return ExportResult(success: true, fileName: fileName);
    } catch (e) {
      debugPrint('CollageExportService.shareImage error: $e');
      return const ExportResult(
        success: false,
        errorMessage: AppStrings.shareGenericError,
      );
    }
  }
}

final collageExportServiceProvider = Provider<CollageExportService>((ref) {
  return const CollageExportService();
});
