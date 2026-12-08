import 'package:material_ui/material_ui.dart';

import 'package:kolaa/core/constants/app_strings.dart';
import 'package:kolaa/core/theme/app_colors.dart';
import 'package:kolaa/core/widgets/kolaa_action_button.dart';
import 'package:kolaa/features/editor/data/font_catalog.dart';
import 'package:kolaa/features/editor/data/models/canvas_overlay.dart';

class TextEditorResult {
  const TextEditorResult({
    required this.text,
    required this.fontFamily,
    required this.colorValue,
    required this.backgroundColorValue,
  });

  final String text;
  final String fontFamily;
  final int colorValue;
  final int? backgroundColorValue;
}

/// Parent-friendly bottom sheet for typing custom text, choosing an attractive
/// font, picking text color, and toggling a readable background badge.
class TextEditorSheet extends StatefulWidget {
  const TextEditorSheet({
    super.key,
    this.existing,
  });

  final TextOverlayItem? existing;

  static Future<TextEditorResult?> show(
    BuildContext context, {
    TextOverlayItem? existing,
  }) {
    return showModalBottomSheet<TextEditorResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => TextEditorSheet(existing: existing),
    );
  }

  @override
  State<TextEditorSheet> createState() => _TextEditorSheetState();
}

class _TextEditorSheetState extends State<TextEditorSheet> {
  late final TextEditingController _controller;
  late String _fontFamily;
  late int _colorValue;
  int? _backgroundColorValue;

  static const List<int> _textColors = [
    0xFF1C1917, // Hitam hangat
    0xFFFFFFFF, // Putih
    0xFF0F766E, // Hijau Kolaa
    0xFFB91C1C, // Merah
    0xFF1D4ED8, // Biru
    0xFFB45309, // Emas / Cokelat
    0xFF7E22CE, // Ungu
    0xFFBE185D, // Merah Muda
  ];

  static const List<(String label, int? color)> _bgOptions = [
    (AppStrings.bgNone, null),
    (AppStrings.bgWhite, 0xE6FFFFFF),
    (AppStrings.bgDark, 0xCC1C1917),
    (AppStrings.bgWarmCream, 0xF2FEF3C7),
  ];

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.existing?.text ?? '');
    _fontFamily = widget.existing?.fontFamily ?? FontCatalog.options.first.family;
    _colorValue = widget.existing?.colorValue ?? 0xFF1C1917;
    // Preserve null ("Tanpa Latar") when editing an existing text overlay
    _backgroundColorValue = widget.existing != null
        ? widget.existing!.backgroundColorValue
        : 0xE6FFFFFF;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    Navigator.of(context).pop(
      TextEditorResult(
        text: text,
        fontFamily: _fontFamily,
        colorValue: _colorValue,
        backgroundColorValue: _backgroundColorValue,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final previewText = _controller.text.trim().isEmpty
        ? AppStrings.textPreviewFallback
        : _controller.text;
    final isDarkPreview = _colorValue == 0xFFFFFFFF &&
        (_backgroundColorValue == null || _backgroundColorValue == 0xCC1C1917);

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.existing == null
                          ? AppStrings.addTextSheetTitle
                          : AppStrings.editTextButton,
                      style: const TextStyle(
                        fontSize: 17.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.2,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    tooltip: AppStrings.close,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints.tightFor(
                      width: 34,
                      height: 34,
                    ),
                    icon: const Icon(
                      Icons.close_rounded,
                      size: 22,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              // Aesthetic studio live preview stage
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: double.infinity,
                constraints: const BoxConstraints(minHeight: 84),
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 18,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: isDarkPreview
                        ? const [Color(0xFF1E293B), Color(0xFF0F172A)]
                        : const [Color(0xFFF8FAFC), Color(0xFFE0F2FE)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isDarkPreview
                        ? const Color(0xFF334155)
                        : AppColors.primary.withValues(alpha: 0.22),
                    width: 1,
                  ),
                ),
                child: Center(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    padding: EdgeInsets.symmetric(
                      horizontal: _backgroundColorValue != null ? 14 : 4,
                      vertical: _backgroundColorValue != null ? 7 : 2,
                    ),
                    decoration: _backgroundColorValue != null
                        ? BoxDecoration(
                            color: Color(_backgroundColorValue!),
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.08),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          )
                        : null,
                    child: Text(
                      previewText,
                      textAlign: TextAlign.center,
                      style: FontCatalog.resolveStyle(
                        fontFamily: _fontFamily,
                        fontSize: 24,
                        color: Color(_colorValue),
                        isBold: true,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Clean modern rounded text field
              TextField(
                controller: _controller,
                autofocus: widget.existing == null,
                maxLines: 2,
                minLines: 1,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
                decoration: InputDecoration(
                  hintText: AppStrings.textInputHint,
                  hintStyle: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w400,
                    color: AppColors.textSecondary,
                  ),
                  filled: true,
                  fillColor: AppColors.background,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 13,
                  ),
                  suffixIcon: _controller.text.isNotEmpty
                      ? IconButton(
                          onPressed: () {
                            _controller.clear();
                            setState(() {});
                          },
                          icon: const Icon(
                            Icons.cancel_rounded,
                            size: 18,
                            color: AppColors.textSecondary,
                          ),
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(
                      color: AppColors.primary,
                      width: 1.5,
                    ),
                  ),
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 12),
              const _SectionLabel(AppStrings.fontSectionTitle),
              const SizedBox(height: 6),
              SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: FontCatalog.options.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final opt = FontCatalog.options[index];
                    final selected = opt.family == _fontFamily;
                    return InkWell(
                      onTap: () => setState(() => _fontFamily = opt.family),
                      borderRadius: BorderRadius.circular(12),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 140),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.primaryLight
                              : AppColors.background,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: selected
                                ? AppColors.primary
                                : AppColors.border,
                            width: selected ? 1.5 : 1,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            opt.label,
                            style: FontCatalog.resolveStyle(
                              fontFamily: opt.family,
                              fontSize: 15,
                              color: selected
                                  ? AppColors.primaryDark
                                  : AppColors.textPrimary,
                              isBold: true,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              const _SectionLabel(AppStrings.textColorSectionTitle),
              const SizedBox(height: 6),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final colorVal in _textColors)
                    GestureDetector(
                      onTap: () => setState(() => _colorValue = colorVal),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 140),
                        width: 34,
                        height: 34,
                        padding: const EdgeInsets.all(2.5),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: _colorValue == colorVal
                                ? AppColors.primary
                                : Colors.transparent,
                            width: 2.2,
                          ),
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Color(colorVal),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: colorVal == 0xFFFFFFFF
                                  ? AppColors.border
                                  : Colors.black.withValues(alpha: 0.08),
                              width: 1,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              const _SectionLabel(AppStrings.textBgSectionTitle),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final option in _bgOptions)
                    _BackgroundOptionPill(
                      label: option.$1,
                      colorValue: option.$2,
                      isSelected: _backgroundColorValue == option.$2,
                      onTap: () =>
                          setState(() => _backgroundColorValue = option.$2),
                    ),
                ],
              ),
              Padding(
                padding: EdgeInsets.only(top: 24, bottom: 16 + bottomInset),
                child: KolaaActionButton(
                  label: widget.existing == null
                      ? AppStrings.applyTextButton
                      : AppStrings.saveChangesButton,
                  tone: KolaaButtonTone.primary,
                  isSolid: true,
                  height: 48,
                  fontSize: 15,
                  borderRadius: 14,
                  onTap: _controller.text.trim().isEmpty ? null : _submit,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.1,
        color: AppColors.textSecondary,
      ),
    );
  }
}

class _BackgroundOptionPill extends StatelessWidget {
  const _BackgroundOptionPill({
    required this.label,
    required this.colorValue,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final int? colorValue;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(11),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryLight : AppColors.background,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (colorValue == null)
              Icon(
                Icons.block_rounded,
                size: 15,
                color: isSelected
                    ? AppColors.primaryDark
                    : AppColors.textSecondary,
              )
            else
              Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: Color(colorValue!),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.border,
                    width: 1,
                  ),
                ),
              ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color:
                    isSelected ? AppColors.primaryDark : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
