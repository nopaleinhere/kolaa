import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:kolaa/core/storage/local_storage_service.dart';
import 'package:kolaa/features/editor/data/models/collage_project.dart';

/// Repository for persisting and restoring Kolaa edit history / drafts.
class DraftRepository {
  const DraftRepository(this._storage);

  final LocalStorageService _storage;

  /// Loads all saved drafts sorted by most recently updated first.
  Future<List<CollageProject>> loadDrafts() async {
    final raw = await _storage.readDraftsJson();
    if (raw == null || raw.trim().isEmpty) {
      return [];
    }

    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      final drafts = decoded
          .map((item) => CollageProject.fromJson(item as Map<String, dynamic>))
          .toList()
        ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      return drafts;
    } on FormatException {
      return [];
    }
  }

  /// Loads only drafts that have not been exported/saved to gallery yet.
  Future<List<CollageProject>> loadUnsavedDrafts() async {
    final all = await loadDrafts();
    return all.where((p) => !p.isSavedToGallery).toList();
  }

  Future<CollageProject?> getDraftById(String id) async {
    final drafts = await loadDrafts();
    for (final draft in drafts) {
      if (draft.id == id) return draft;
    }
    return null;
  }

  /// Inserts or updates a draft project in local storage.
  Future<void> saveDraft(CollageProject project) async {
    final drafts = await loadDrafts();
    final updatedList = [
      project,
      ...drafts.where((d) => d.id != project.id),
    ]..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

    final encoded = jsonEncode(updatedList.map((e) => e.toJson()).toList());
    await _storage.writeDraftsJson(encoded);
  }

  /// Deletes a draft and cleans up its copied media files.
  Future<void> deleteDraft(String id) async {
    final drafts = await loadDrafts();
    final remaining = drafts.where((d) => d.id != id).toList();
    final encoded = jsonEncode(remaining.map((e) => e.toJson()).toList());
    await _storage.writeDraftsJson(encoded);
    await _storage.deleteProjectMedia(id);
  }

  Future<String> copyImageToProject(String projectId, String sourcePath) {
    return _storage.copyMediaForProject(projectId, sourcePath);
  }

  Future<String> saveProjectThumbnail(String projectId, Uint8List pngBytes) {
    return _storage.saveProjectThumbnail(projectId, pngBytes);
  }
}

final draftRepositoryProvider = Provider<DraftRepository>((ref) {
  final storage = ref.read(localStorageServiceProvider);
  return DraftRepository(storage);
});
