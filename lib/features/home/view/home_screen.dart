import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:kolaa/core/constants/app_strings.dart';
import 'package:kolaa/core/router/app_router.dart';
import 'package:kolaa/core/theme/app_colors.dart';
import 'package:kolaa/core/widgets/kolaa_action_button.dart';
import 'package:kolaa/core/widgets/kolaa_confirm_dialog.dart';
import 'package:kolaa/core/widgets/kolaa_watermark_footer.dart';
import 'package:kolaa/features/editor/data/models/collage_project.dart';
import 'package:kolaa/features/home/data/collage_template.dart';
import 'package:kolaa/features/home/view/widgets/draft_history_card.dart';
import 'package:kolaa/features/home/view/widgets/grid_layout_picker_sheet.dart';
import 'package:kolaa/features/home/view/widgets/home_hero_card.dart';
import 'package:kolaa/features/home/view/widgets/template_catalog_card.dart';
import 'package:kolaa/features/home/view_model/home_view_model.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  Future<void> _onCreateNew(BuildContext context, WidgetRef ref) async {
    final selectedLayout = await GridLayoutPickerSheet.show(context);
    if (selectedLayout == null || !context.mounted) return;

    await context.push('${AppRoutes.editor}?layout=${selectedLayout.id}');
    if (context.mounted) {
      await ref.read(homeViewModelProvider.notifier).refresh();
    }
  }

  Future<void> _onOpenTemplate(
    BuildContext context,
    WidgetRef ref,
    CollageTemplate template,
  ) async {
    final uri = Uri(
      path: AppRoutes.editor,
      queryParameters: {
        'layout': template.layoutType.id,
        'frame': template.frameId.name,
        'title': template.title,
      },
    );
    await context.push(uri.toString());
    if (context.mounted) {
      await ref.read(homeViewModelProvider.notifier).refresh();
    }
  }

  Future<void> _onContinueDraft(
    BuildContext context,
    WidgetRef ref,
    CollageProject project,
  ) async {
    await context.push('${AppRoutes.editor}?draftId=${project.id}');
    if (context.mounted) {
      await ref.read(homeViewModelProvider.notifier).refresh();
    }
  }

  Future<void> _onDeleteDraft(
    BuildContext context,
    WidgetRef ref,
    CollageProject project,
  ) async {
    final confirmed = await KolaaConfirmDialog.show(
      context,
      title: AppStrings.deleteDraftTitle,
      message: AppStrings.deleteDraftMessage(project.title),
      confirmLabel: AppStrings.deleteDraftConfirm,
      cancelLabel: AppStrings.cancel,
      isDestructive: true,
    );
    if (!confirmed) return;

    await ref.read(homeViewModelProvider.notifier).deleteDraft(project.id);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final draftsAsync = ref.watch(homeViewModelProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // KotoLog-style TopHeader
            Container(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
              decoration: const BoxDecoration(
                color: AppColors.background,
                border: Border(
                  bottom: BorderSide(color: AppColors.border, width: 1),
                ),
              ),
              child: const Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          AppStrings.appName,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                            height: 1.2,
                          ),
                        ),
                        SizedBox(height: 1),
                        Text(
                          AppStrings.appTagline,
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () =>
                    ref.read(homeViewModelProvider.notifier).refresh(),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                  children: [
                    HomeHeroCard(
                      onCreateNew: () => _onCreateNew(context, ref),
                    ),
                    const SizedBox(height: 14),
                    TemplateCatalogCard(
                      onChooseGrid: () => _onCreateNew(context, ref),
                      onOpenTemplate: (template) =>
                          _onOpenTemplate(context, ref, template),
                    ),
                    const SizedBox(height: 14),
                    // Recent Drafts / History Card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border, width: 1),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(
                                Icons.history_rounded,
                                size: 20,
                                color: AppColors.primary,
                              ),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  AppStrings.historySectionTitle,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            AppStrings.historySectionSubtitle,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 14),
                          draftsAsync.when(
                            loading: () => const Padding(
                              padding: EdgeInsets.symmetric(vertical: 28),
                              child: Center(child: CircularProgressIndicator()),
                            ),
                            error: (error, _) => _ErrorState(
                              onRetry: () => ref
                                  .read(homeViewModelProvider.notifier)
                                  .refresh(),
                            ),
                            data: (items) {
                              if (items.isEmpty) {
                                return const _EmptyDraftsState();
                              }
                              return Column(
                                children: [
                                  for (final project in items) ...[
                                    DraftHistoryCard(
                                      project: project,
                                      onContinue: () => _onContinueDraft(
                                        context,
                                        ref,
                                        project,
                                      ),
                                      onDelete: () => _onDeleteDraft(
                                        context,
                                        ref,
                                        project,
                                      ),
                                    ),
                                    if (project != items.last)
                                      const SizedBox(height: 12),
                                  ],
                                ],
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    const KolaaWatermarkFooter(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyDraftsState extends StatelessWidget {
  const _EmptyDraftsState();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 22),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: Column(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              color: AppColors.primaryLight,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.photo_library_outlined,
              size: 24,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            AppStrings.emptyDraftsTitle,
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          const Text(
            AppStrings.emptyDraftsSubtitle,
            style: TextStyle(
              fontSize: 12.5,
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          const Text(
            AppStrings.loadDraftsError,
            style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 10),
          KolaaActionButton(
            label: AppStrings.retry,
            tone: KolaaButtonTone.primary,
            expand: false,
            height: 38,
            onTap: onRetry,
          ),
        ],
      ),
    );
  }
}
