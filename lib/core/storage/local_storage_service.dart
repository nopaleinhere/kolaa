import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

typedef DirectoryProvider = Future<Directory> Function();

/// Handles durable local file storage for Kolaa drafts and project media.
class LocalStorageService {
  LocalStorageService({DirectoryProvider? directoryProvider})
      : _directoryProvider =
            directoryProvider ?? getApplicationDocumentsDirectory;

  final DirectoryProvider _directoryProvider;

  static const String _rootFolderName = 'kolaa_drafts';
  static const String _draftsFileName = 'drafts.json';
  static const String _mediaFolderName = 'media';

  Future<Directory> _getRootDir() async {
    final baseDir = await _directoryProvider();
    final rootDir = Directory('${baseDir.path}${Platform.pathSeparator}$_rootFolderName');
    if (!await rootDir.exists()) {
      await rootDir.create(recursive: true);
    }
    return rootDir;
  }

  Future<File> _getDraftsFile() async {
    final rootDir = await _getRootDir();
    return File('${rootDir.path}${Platform.pathSeparator}$_draftsFileName');
  }

  Future<String?> readDraftsJson() async {
    final file = await _getDraftsFile();
    if (!await file.exists()) {
      return null;
    }
    return file.readAsString();
  }

  Future<void> writeDraftsJson(String content) async {
    final file = await _getDraftsFile();
    await file.writeAsString(content, flush: true);
  }

  /// Copies a picked image into durable app storage for [projectId] so the
  /// draft remains intact even if the OS clears temporary image picker cache.
  Future<String> copyMediaForProject(
    String projectId,
    String sourcePath,
  ) async {
    final sourceFile = File(sourcePath);
    if (!await sourceFile.exists()) {
      return sourcePath;
    }

    final rootDir = await _getRootDir();
    final projectMediaDir = Directory(
      '${rootDir.path}${Platform.pathSeparator}$_mediaFolderName${Platform.pathSeparator}$projectId',
    );
    if (!await projectMediaDir.exists()) {
      await projectMediaDir.create(recursive: true);
    }

    // If file is already inside this project's durable folder, keep as is.
    if (sourceFile.parent.path == projectMediaDir.path) {
      return sourcePath;
    }

    final ext = _extractExtension(sourcePath);
    final fileName = '${const Uuid().v4()}$ext';
    final destination = File(
      '${projectMediaDir.path}${Platform.pathSeparator}$fileName',
    );
    await sourceFile.copy(destination.path);
    return destination.path;
  }

  /// Saves a PNG thumbnail for [projectId] so Home draft cards show a live
  /// preview of the last edit state.
  Future<String> saveProjectThumbnail(
    String projectId,
    Uint8List pngBytes,
  ) async {
    final rootDir = await _getRootDir();
    final projectMediaDir = Directory(
      '${rootDir.path}${Platform.pathSeparator}$_mediaFolderName${Platform.pathSeparator}$projectId',
    );
    if (!await projectMediaDir.exists()) {
      await projectMediaDir.create(recursive: true);
    }

    // Clean up older thumbnail files so storage stays tidy and Flutter's
    // ImageCache always sees a brand-new path on every edit.
    await for (final entity in projectMediaDir.list()) {
      if (entity is File) {
        final name = entity.path.split(Platform.pathSeparator).last;
        if (name.startsWith('thumbnail') && name.endsWith('.png')) {
          try {
            await entity.delete();
          } catch (_) {}
        }
      }
    }

    final stamp = DateTime.now().millisecondsSinceEpoch;
    final thumbFile = File(
      '${projectMediaDir.path}${Platform.pathSeparator}thumbnail_$stamp.png',
    );
    await thumbFile.writeAsBytes(pngBytes, flush: true);
    return thumbFile.path;
  }

  Future<void> deleteProjectMedia(String projectId) async {
    final rootDir = await _getRootDir();
    final projectMediaDir = Directory(
      '${rootDir.path}${Platform.pathSeparator}$_mediaFolderName${Platform.pathSeparator}$projectId',
    );
    if (await projectMediaDir.exists()) {
      await projectMediaDir.delete(recursive: true);
    }
  }

  String _extractExtension(String path) {
    final lastDot = path.lastIndexOf('.');
    final lastSlash = path.lastIndexOf(RegExp(r'[/\\]'));
    if (lastDot != -1 && lastDot > lastSlash) {
      return path.substring(lastDot);
    }
    return '.jpg';
  }
}

final localStorageServiceProvider = Provider<LocalStorageService>((ref) {
  return LocalStorageService();
});
