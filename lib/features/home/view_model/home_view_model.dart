import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:kolaa/features/editor/data/models/collage_project.dart';
import 'package:kolaa/features/history/data/draft_repository.dart';

/// Manages the list of collage drafts / edit history shown on the Home screen.
class HomeViewModel extends AsyncNotifier<List<CollageProject>> {
  @override
  Future<List<CollageProject>> build() async {
    final repository = ref.read(draftRepositoryProvider);
    return repository.loadDrafts();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final repository = ref.read(draftRepositoryProvider);
      return repository.loadDrafts();
    });
  }

  Future<void> deleteDraft(String id) async {
    final repository = ref.read(draftRepositoryProvider);
    await repository.deleteDraft(id);
    await refresh();
  }
}

final homeViewModelProvider =
    AsyncNotifierProvider<HomeViewModel, List<CollageProject>>(
  HomeViewModel.new,
);
