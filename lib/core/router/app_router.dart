import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:kolaa/features/editor/data/models/frame_style.dart';
import 'package:kolaa/features/editor/data/models/grid_layout_type.dart';
import 'package:kolaa/features/editor/view/editor_screen.dart';
import 'package:kolaa/features/home/view/home_screen.dart';

class AppRoutes {
  const AppRoutes._();

  static const String home = '/';
  static const String editor = '/editor';
}

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.home,
    routes: [
      GoRoute(
        path: AppRoutes.home,
        name: 'home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.editor,
        name: 'editor',
        builder: (context, state) {
          final draftId = state.uri.queryParameters['draftId'];
          final layoutId = state.uri.queryParameters['layout'];
          final frameId = state.uri.queryParameters['frame'];
          final title = state.uri.queryParameters['title'];
          return EditorScreen(
            draftId: draftId,
            initialLayout: GridLayoutType.fromId(layoutId),
            initialFrame: FrameStyleId.fromName(frameId),
            initialTitle: title,
          );
        },
      ),
    ],
  );
});
