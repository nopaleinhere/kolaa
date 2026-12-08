---
name: kolaa-flutter-mvvm-stack
description: >-
  Use this skill when implementing ViewModels, state management, routing,
  dependency injection, native plugin integrations, or tests in Kolaa. Covers
  Flutter + Dart 3.14 conventions, Feature-First MVVM with flutter_riverpod v3,
  go_router v18, material_ui, gal v3, share_plus v13, image_picker, google_fonts,
  and path_provider.
---

# Kolaa Flutter, MVVM & Libraries Guide

## 1. Feature-First + MVVM Pattern
Every feature under `lib/features/<feature>/` follows strict MVVM separation:
- **`data/`**: Immutable models (`toJson`/`fromJson`/`copyWith`), catalogs, repositories, and platform services. No `BuildContext` or widget imports.
- **`view_model/`**: Riverpod `Notifier` / `AsyncNotifier` classes holding immutable state and pure business logic (`EditorViewModel`, `HomeViewModel`). Exposed via `NotifierProvider.autoDispose` or `AsyncNotifierProvider`.
- **`view/`**: Thin `ConsumerWidget` / `ConsumerStatefulWidget` screens and modular `view/widgets/` components. Views read state via `ref.watch(...)` and dispatch intents via `ref.read(...notifier)`.

### State Mutation Rules
- Keep state classes (`EditorState`, `CollageProject`) deeply immutable with `copyWith`.
- Route all project mutations through `EditorViewModel._commitProjectChange(updated, recordUndo: ...)`:
  - Pass `recordUndo: true` for discrete user actions (layout/shape/frame/overlay add/remove, title rename).
  - Pass `recordUndo: false` for high-frequency continuous drags (sliders, divider drags, pinch/pan) to avoid flooding the 25-step undo stack.

## 2. Dart 3.14 & Flutter Conventions
- **UI import**: Always import `package:material_ui/material_ui.dart` (never `package:flutter/material.dart`).
- **Strict lints (`flutter_lints ^6.0.0`)**:
  - Use `(_, _)` instead of `(_, __)` (`unnecessary_underscores`).
  - Use `?widget` instead of `if (widget != null) widget!` (`use_null_aware_elements`).
  - Prefer `Color.withValues(alpha: ...)` over deprecated `withOpacity`.
  - Prefer `Color.toARGB32()` over deprecated `.value`.
- **Safe layout**: Wrap `clamp(min, max)` upper bounds when container dimensions may be smaller than a fixed hit-zone (`(maxW - hit).clamp(0.0, double.infinity)`).

## 3. Installed Libraries & Exact Usage in Kolaa
| Package | Version | Role & Key API Notes |
| :--- | :--- | :--- |
| `flutter_riverpod` | `^3.5.0` | `Notifier`, `AsyncNotifier`, `Provider`, `NotifierProvider.autoDispose`, `ProviderScope` overrides in tests. |
| `go_router` | `^18.1.5` | Declared in `lib/core/router/app_router.dart` (`AppRoutes.home`, `AppRoutes.editor`). Pass `draftId`, `layout`, `frame`, `title` as query parameters. |
| `material_ui` | `^1.1.0` | Primary Material UI toolkit imported across all widgets. |
| `google_fonts` | `^9.0.0` | Used via `FontCatalog.resolveStyle(...)`. In widget tests set `GoogleFonts.config.allowRuntimeFetching = false`. |
| `image_picker` | `^1.2.4` | `ImagePicker().pickImage(source: ImageSource.gallery / camera)`. Always copy picked files into durable app storage via `DraftRepository.copyImageToProject` so drafts survive OS cache clears. |
| `gal` | `^3.0.1` | Use `Gal.hasPermission(toAlbum: true)` / `Gal.requestPermission(toAlbum: true)` and `Gal.putImageBytes(bytes, album: AppStrings.galleryAlbumName, name: fileName)`. (Do NOT use v2 `hasAccess`/`requestAccess`). |
| `share_plus` | `^13.3.1` | Use `SharePlus.instance.share(ShareParams(files: [XFile(path, mimeType: 'image/png', name: '$fileName.png')], subject: ...))`. Requires a full native rebuild (`flutter run`) after first install. |
| `path_provider` | `^2.1.6` | `getApplicationDocumentsDirectory()` for durable drafts (`LocalStorageService`) and `getTemporaryDirectory()` for transient share PNGs. |
| `uuid` | `^4.6.0` | `const Uuid().v4()` for project IDs, overlay IDs, and durable copied media filenames. |

## 4. Testing Pattern
- **Unit tests** (`ProviderContainer`): Keep `autoDispose` providers alive with `final sub = container.listen(editorViewModelProvider, (_, _) {}); addTearDown(sub.close);`.
- **Widget tests** (`testWidgets`): Always override `localStorageServiceProvider` and `collageExportServiceProvider` with in-memory fakes (`_InMemoryStorageService`, `_FakeExportService`) because real `dart:io` calls stall `pumpAndSettle` inside FakeAsync.
- Always run `flutter analyze` and `flutter test` before finishing.
