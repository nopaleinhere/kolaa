---
name: kolaa-architecture-and-ui
description: >-
  Use this skill whenever editing screens, UI components, dialogs, buttons,
  themes, navigation, or user-facing text in the Kolaa Flutter app. Enforces
  Feature-First + MVVM structure, AppStrings centralization, KolaaActionButton
  semantic colors, KolaaDialog consistency, and Kotolog-family visual identity.
---

# Kolaa Architecture & UI Guide

Follow these rules whenever adding or modifying UI in Kolaa.

## 1. Feature-First + MVVM Directory Layout
```text
lib/
├── core/
│   ├── constants/        # app_constants.dart, app_strings.dart (ALL UI text)
│   ├── router/           # app_router.dart (GoRouter)
│   ├── storage/          # local_storage_service.dart (draft JSON + media + thumbnails)
│   ├── theme/            # app_colors.dart, app_theme.dart (Kotolog Light Theme)
│   └── widgets/          # Reusable UI: KolaaActionButton, KolaaPrimaryButton,
│                         # KolaaDialog, KolaaConfirmDialog, KolaaLabeledIconButton,
│                         # KolaaWatermarkFooter
└── features/
    ├── home/             # HomeScreen, HomeViewModel, HeroCard, TemplateCatalogCard,
    │                     # DraftHistoryCard, GridLayoutPickerSheet, GridLayoutPreview
    ├── editor/           # EditorScreen, EditorViewModel, models, export service,
    │                     # canvas/frame/overlay widgets, tool panels & sheets
    └── history/          # DraftRepository (persists CollageProject drafts)
```
- Keep screen files thin (`HomeScreen`, `EditorScreen`); extract self-contained sections into `view/widgets/`.
- Promote widgets shared across features into `lib/core/widgets/`.

## 2. Zero Hardcoded UI Text (`AppStrings`)
- Add every visible Indonesian label, title, hint, tooltip, dialog message, or snackbar error to `lib/core/constants/app_strings.dart`.
- Use helper methods on `AppStrings` for dynamic text (e.g., `AppStrings.photoCount(n)`, `AppStrings.deleteDraftMessage(title)`).

## 3. Design System & Kotolog Brand Identity
- **Theme**: Kotolog Light Theme (`#F1F5F9` background, `#FFFFFF` surface cards, `#0284C7` sky primary, `#0F172A` primary text, `#64748B` secondary text, `#E2E8F0` borders).
- **App Icon / Developer Family DNA**: Matches KotoLog (`#0B1220` midnight navy base, `#132238` inner circle `r=34/108`, `#F8FAFC` white + `#38BDF8` top-right sky-blue accent in Android vector drawables `ic_launcher_background.xml` & `ic_launcher_foreground.xml`).
- **Buttons (`KolaaActionButton`)**: Never style ad-hoc `ElevatedButton`/`OutlinedButton` for feature actions. Use `KolaaActionButton` with semantic tones:
  - `KolaaButtonTone.primary` (Sky Blue): Main CTA, Lanjutkan, Dari Galeri, Simpan.
  - `KolaaButtonTone.success` (Emerald): Kamera, Selesai Pindah.
  - `KolaaButtonTone.amber` (Warm Amber): Pratinjau, Pindah Grid, Ubah Teks.
  - `KolaaButtonTone.violet` (Soft Violet): Tambah Teks.
  - `KolaaButtonTone.danger` (Rose Red): Hapus / destructive confirmations.
  - `KolaaButtonTone.neutral` (Slate): Batal / Reset.
- **Hero CTA**: Use `KolaaPrimaryButton` for full-width gradient hero actions (`Buat Kolase Baru`).
- **Dialogs**: Always wrap modals in `KolaaDialog` / `KolaaConfirmDialog` (`maxWidth: 340`, `radius: 24`, top icon badge, centered typography, uniform `46px` `KolaaDialogButton`s).
- **System Bars**: In full-bleed screens like `EditorScreen`, wrap with `AnnotatedRegion<SystemUiOverlayStyle>` so `systemNavigationBarColor` matches `AppColors.surface` seamlessly.

## 4. Verification Checklist
1. Import `package:material_ui/material_ui.dart` (not `flutter/material.dart`).
2. Run `flutter analyze` and confirm **No issues found!**.
3. Run `flutter test` (includes the 360px narrow-screen overflow test in `test/widget_test.dart`).
