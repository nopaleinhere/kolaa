import 'package:material_ui/material_ui.dart';

import 'package:kolaa/core/constants/app_strings.dart';
import 'package:kolaa/core/theme/app_colors.dart';

/// Editor AppBar featuring transparent expand mode, inline editable project
/// title, and a backgroundless 3-dot dropdown menu (Simpan & Share).
class EditorAppBar extends StatelessWidget implements PreferredSizeWidget {
  const EditorAppBar({
    super.key,
    required this.title,
    required this.isExpanded,
    required this.isSaving,
    required this.isEditingTitle,
    required this.titleController,
    required this.titleFocusNode,
    required this.onExit,
    required this.onStartEditTitle,
    required this.onCommitTitle,
    required this.onSave,
    required this.onShare,
  });

  final String title;
  final bool isExpanded;
  final bool isSaving;
  final bool isEditingTitle;
  final TextEditingController titleController;
  final FocusNode titleFocusNode;
  final VoidCallback onExit;
  final VoidCallback onStartEditTitle;
  final VoidCallback onCommitTitle;
  final VoidCallback onSave;
  final VoidCallback onShare;

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: isExpanded
          ? Colors.transparent
          : AppColors.background.withValues(alpha: 0.88),
      surfaceTintColor: Colors.transparent,
      toolbarHeight: 56,
      leadingWidth: 54,
      bottom: isExpanded
          ? null
          : const PreferredSize(
              preferredSize: Size.fromHeight(1),
              child: Divider(
                height: 1,
                thickness: 1,
                color: AppColors.border,
              ),
            ),
      leading: Padding(
        padding: const EdgeInsets.only(left: 10),
        child: Center(
          child: IconButton(
            onPressed: onExit,
            tooltip: AppStrings.back,
            icon: const Icon(
              Icons.arrow_back_rounded,
              size: 22,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ),
      title: isEditingTitle
          ? Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: titleController,
                    focusNode: titleFocusNode,
                    textInputAction: TextInputAction.done,
                    maxLength: 40,
                    onSubmitted: (_) => onCommitTitle(),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                    decoration: InputDecoration(
                      isDense: true,
                      counterText: '',
                      hintText: AppStrings.renameHint,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 7,
                      ),
                      filled: true,
                      fillColor: AppColors.surface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(
                          color: AppColors.primary,
                          width: 1.2,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(
                          color: AppColors.primary,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                IconButton(
                  onPressed: onCommitTitle,
                  tooltip: AppStrings.saveTitleTooltip,
                  icon: const Icon(
                    Icons.check_rounded,
                    color: AppColors.primary,
                    size: 22,
                  ),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            )
          : InkWell(
              onTap: onStartEditTitle,
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        title,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 5),
                    Icon(
                      Icons.edit_outlined,
                      size: 15,
                      color: AppColors.textSecondary.withValues(alpha: 0.8),
                    ),
                  ],
                ),
              ),
            ),
      actions: [
        if (isSaving)
          const Padding(
            padding: EdgeInsets.only(right: 16),
            child: SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2.2,
                color: AppColors.primary,
              ),
            ),
          )
        else
          PopupMenuButton<String>(
            tooltip: AppStrings.moreMenu,
            icon: const Icon(
              Icons.more_vert_rounded,
              color: AppColors.textPrimary,
              size: 24,
            ),
            color: AppColors.surface,
            surfaceTintColor: Colors.transparent,
            elevation: 6,
            offset: const Offset(0, 44),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: const BorderSide(color: AppColors.border, width: 0.8),
            ),
            onSelected: (value) {
              if (value == 'save') {
                onSave();
              } else if (value == 'share') {
                onShare();
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem<String>(
                value: 'save',
                child: Row(
                  children: [
                    Icon(
                      Icons.save_alt_rounded,
                      size: 19,
                      color: AppColors.primary,
                    ),
                    SizedBox(width: 10),
                    Text(
                      AppStrings.save,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'share',
                child: Row(
                  children: [
                    Icon(
                      Icons.share_rounded,
                      size: 19,
                      color: AppColors.primary,
                    ),
                    SizedBox(width: 10),
                    Text(
                      AppStrings.share,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
      ],
    );
  }
}
