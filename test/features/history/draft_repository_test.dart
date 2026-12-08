import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:kolaa/core/storage/local_storage_service.dart';
import 'package:kolaa/features/editor/data/models/collage_project.dart';
import 'package:kolaa/features/editor/data/models/frame_style.dart';
import 'package:kolaa/features/history/data/draft_repository.dart';

void main() {
  late Directory tempDir;
  late DraftRepository repository;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('kolaa_draft_test_');
    final storage = LocalStorageService(
      directoryProvider: () async => tempDir,
    );
    repository = DraftRepository(storage);
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  group('DraftRepository', () {
    test('saves, loads, sorts, filters unsaved, and deletes drafts', () async {
      final older = CollageProject.createNew(
        id: 'draft-old',
        title: 'Draft Lama',
        now: DateTime(2026, 12, 1, 9, 0),
      ).copyWith(isSavedToGallery: true);

      final newer = CollageProject.createNew(
        id: 'draft-new',
        title: 'Draft Belum Disimpan',
        now: DateTime(2026, 12, 7, 14, 0),
      ).copyWith(
        frameId: FrameStyleId.warmWood,
        isSavedToGallery: false,
      );

      await repository.saveDraft(older);
      await repository.saveDraft(newer);

      final all = await repository.loadDrafts();
      expect(all.length, 2);
      expect(all.first.id, 'draft-new');
      expect(all.last.id, 'draft-old');

      final unsaved = await repository.loadUnsavedDrafts();
      expect(unsaved.length, 1);
      expect(unsaved.first.id, 'draft-new');
      expect(unsaved.first.frameId, FrameStyleId.warmWood);

      final fetched = await repository.getDraftById('draft-new');
      expect(fetched, isNotNull);
      expect(fetched!.title, 'Draft Belum Disimpan');

      await repository.deleteDraft('draft-new');
      final afterDelete = await repository.loadDrafts();
      expect(afterDelete.length, 1);
      expect(afterDelete.first.id, 'draft-old');
    });

    test('copies project media into durable storage and deletes it with draft', () async {
      final sourceFile = File('${tempDir.path}${Platform.pathSeparator}sample.jpg');
      await sourceFile.writeAsBytes([1, 2, 3, 4]);

      final copiedPath = await repository.copyImageToProject(
        'proj-media',
        sourceFile.path,
      );
      final copiedFile = File(copiedPath);
      expect(await copiedFile.exists(), true);
      expect(copiedPath, isNot(sourceFile.path));

      final draft = CollageProject.createNew(id: 'proj-media');
      await repository.saveDraft(draft);
      await repository.deleteDraft('proj-media');

      expect(await copiedFile.exists(), false);
    });
  });
}
