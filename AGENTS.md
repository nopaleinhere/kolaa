# Kolaa — Agent & Developer Guidelines

Kolaa is a Flutter photo-grid collage editor built with **Feature-First + MVVM** architecture, sharing a unified developer brand identity with **KotoLog**.

## Core Architecture & Stack
- **State Management**: `flutter_riverpod` (`Notifier` / `AsyncNotifier`). ViewModels live in `lib/features/<feature>/view_model/`.
- **Routing**: `go_router` configured in `lib/core/router/app_router.dart` (`AppRoutes.home`, `AppRoutes.editor`).
- **UI Package**: Uses `package:material_ui/material_ui.dart` (NOT `package:flutter/material.dart`).
- **Dart SDK**: `^3.14.2` with strict lints (`unnecessary_underscores`: use `(_, _)` instead of `(_, __)`; `use_null_aware_elements`: use `?widget`).

## Non-Negotiable Conventions
1. **No Hardcoded UI Strings**: Place every user-facing string in `lib/core/constants/app_strings.dart` (`AppStrings`).
2. **Unified Components (`lib/core/widgets/`)**:
   - Use `KolaaActionButton` with semantic `KolaaButtonTone` (`primary`, `success`, `amber`, `violet`, `danger`, `neutral`) so every action type has a distinct, consistent color.
   - Use `KolaaDialog` / `KolaaConfirmDialog` for all modals and confirmations.
   - Use `KolaaWatermarkFooter` for brand footers (`Kolaa · Studio Kolase Foto · Versi 1.0.0`).
3. **Parent-Friendly & 360px Safe**: Keep typography legible, touch targets comfortable, and layouts overflow-free on 360px-wide screens.
4. **Performance / Anti-ANR**:
   - Never call `File.existsSync()` inside `build()` of high-frequency widgets (cache in `initState`/`didUpdateWidget` or use `errorBuilder`).
   - Always pass `cacheWidth` (`1080` in editor, `2048` in export, `256` in thumbnails) and `gaplessPlayback: true` to `Image.file`.
5. **Verification**: Always run `flutter analyze` (0 issues) and `flutter test` before finishing any change.

## Workspace Skills
Load the relevant skill in `.agents/skills/` before making feature changes:
- `.agents/skills/kolaa-architecture-and-ui/SKILL.md` — UI components, theme, strings, Home & navigation.
- `.agents/skills/kolaa-editor-canvas/SKILL.md` — Artistic grids, frames, overlays, export/share, and draft persistence.
- `.agents/skills/kolaa-flutter-mvvm-stack/SKILL.md` — Flutter, Dart 3.14, MVVM + Riverpod v3, GoRouter, and all installed packages.
- `.agents/skills/kolaa-add-resources/SKILL.md` — Step-by-step guide to add new grid shapes, grid counts, frames, fonts/text, colors, emojis, and icons.
