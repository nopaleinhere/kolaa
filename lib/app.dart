import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:kolaa/core/constants/app_constants.dart';
import 'package:kolaa/core/router/app_router.dart';
import 'package:kolaa/core/theme/app_theme.dart';

class KolaaApp extends ConsumerWidget {
  const KolaaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: AppConstants.appName,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      routerConfig: router,
    );
  }
}
