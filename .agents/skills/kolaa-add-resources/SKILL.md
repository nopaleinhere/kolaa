---
name: kolaa-add-resources
description: >-
  Step-by-step runbook for adding new creative resources to Kolaa: artistic grid
  shapes (Bentuk Grid), rectangular grid layouts (Jumlah Grid), frames/textures
  (Bingkai), fonts & text styles (Teks), color palettes (Warna), emojis, and
  Material icons (Ikon Cantik). Use whenever extending Kolaa's creative catalog.
---

# Kolaa Resource Authoring Runbook

Follow the exact checklist for each resource type so serialization, UI pickers, export, and tests stay 100% in sync.

## 1. Adding a New Artistic Grid Shape (`Bentuk Grid`)
1. **Enum (`lib/features/editor/data/models/grid_shape_style.dart`)**:
   - Add a new `GridShapeStyle` entry with its Indonesian label and `fixedSlotCount` (e.g., `starBurst('Bintang', 4)`).
2. **Geometry (`lib/features/editor/view/widgets/artistic_grid_paths.dart`)**:
   - Add the `case` in `ArtisticGridPaths.buildSlots(style, size)` returning exactly `fixedSlotCount` `ArtisticSlotSpec`s.
   - Compute gaps from `math.min(w, h)` so the composition stays crisp across `1:1`, `4:5`, `4:3`, `9:16`, and `16:9`.
   - Ensure every `labelCenter` lies strictly inside `spec.path` (`spec.path.contains(spec.labelCenter) == true`).
   - Set `hasCutoutRing: true` for floating inset shapes (like `heartInset`, `circleCenter`).
3. **Preview & Verification**:
   - `ArtisticGridPreview` renders the miniature automatically from `buildSlots`.
   - Run `flutter test test/features/editor/artistic_grid_test.dart` — it automatically verifies `fixedSlotCount`, `labelCenter` containment, and independent tap hit-testing for EVERY `GridShapeStyle`!

## 2. Adding a New Rectangular Grid Layout (`Jumlah Grid`)
1. **Enum (`lib/features/editor/data/models/grid_layout_type.dart`)**:
   - Add the enum entry with unique `id`, Indonesian `label`, and `slotCount`.
2. **Canvas & Dividers (`lib/features/editor/view/widgets/collage_grid_canvas.dart`)**:
   - Add the `case` in `CollageGridCanvas.build` using `slotWidget(i, flex: ...)` and `vGap()` / `hGap()`.
   - Register matching `addVerticalOverlay(...)` / `addHorizontalOverlay(...)` calls inside `if (showDividers)` so translucent blue divider lines align with the exact seams.
3. **Mini Preview (`lib/features/home/view/widgets/grid_layout_preview.dart`)**:
   - Add the miniature icon layout `case` so it renders in `GridLayoutPickerSheet` and `GridToolPanel`.
4. **Splits (`lib/features/editor/view_model/editor_view_model.dart`)**:
   - Update `updateGridSplits` / `resetGridSplits` if the layout needs more than `splitX`, `splitY`, `splitX2`.

## 3. Adding a New Frame (`Bingkai`)
1. **Texture Asset (optional)**:
   - Place a high-res `512×512` PNG in `assets/frames/<name>.png` (folder `assets/frames/` is already declared in `pubspec.yaml`).
2. **Model (`lib/features/editor/data/models/frame_style.dart`)**:
   - Add a new `FrameStyleId` value and matching `FrameStyle` entry in `FrameStyle.all` (set `decorationType`, `textureAsset`, `outerPadding`, `cornerRadius`, `gradientColors`, `borderColor`).
3. **Renderer (`lib/features/editor/view/widgets/collage_frame_container.dart`)**:
   - If using a new `FrameDecorationType`, add its rendering case inside `CollageFrameContainer`.
4. **Home Template (optional)**:
   - Reference the new `FrameStyleId` in `lib/features/home/data/collage_template.dart` (`CollageTemplate.featured`).

## 4. Adding Fonts & Text Backgrounds (`Teks`)
1. **Google Fonts (`lib/features/editor/data/font_catalog.dart`)**:
   - Add a `KolaaFontOption(family: '<GoogleFontName>', label: '<Indonesian Label>')` to `FontCatalog.options`.
   - Add the corresponding `case` in `FontCatalog.resolveStyle(...)` returning `GoogleFonts.<font>(...)`.
2. **Text Background Options (`lib/features/editor/view/widgets/text_editor_dialog.dart`)**:
   - Add the label constant to `lib/core/constants/app_strings.dart`.
   - Add `(AppStrings.<label>, 0xAARRGGBB)` to `_TextEditorSheetState._bgOptions`.

## 5. Adding Colors (`Warna`)
- **Brand / Semantic UI Colors**: `lib/core/theme/app_colors.dart` (`AppColors`) and `lib/core/widgets/kolaa_action_button.dart` (`KolaaButtonTone`).
- **Frame Solid / Gradient / Stroke Swatches**: `FrameToolPanel._palette` in `lib/features/editor/view/widgets/frame_tool_panel.dart`.
- **Text Color Swatches**: `_TextEditorSheetState._textColors` in `lib/features/editor/view/widgets/text_editor_dialog.dart`.
- **Icon Color Swatches**: `_EmojiToolPanelState._iconColors` in `lib/features/editor/view/widgets/emoji_tool_panel.dart`.

## 6. Adding Emojis & Material Icons (`Emoji` & `Ikon Cantik`)
1. **Emojis (`lib/features/editor/data/icon_catalog.dart`)**:
   - Append the emoji string to `IconCatalog.emojis`.
2. **Icons (`lib/features/editor/data/icon_catalog.dart`)**:
   - Add `KolaaIconOption(icon: Icons.<name>, label: '<Label>')` to `IconCatalog.icons`.
   - **CRITICAL**: `IconCatalog.resolveIcon(int? codePoint)` maps saved `codePoint`s back to `const IconData` instances from `IconCatalog.icons` so Flutter's release icon tree-shaker does NOT strip them. Always keep icons in `IconCatalog.icons` as `const` `Icons.*` references — never construct `IconData(codePoint, fontFamily: 'MaterialIcons')` dynamically!

## 7. Final Verification
After adding any resource, always run:
```powershell
flutter analyze
flutter test
```
