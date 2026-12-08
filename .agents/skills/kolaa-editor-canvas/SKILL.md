---
name: kolaa-editor-canvas
description: >-
  Use this skill whenever modifying the Kolaa collage editor: rectangular or
  artistic grid shapes, custom/textured frames, text/emoji/icon/image overlays,
  pinch-zoom canvas, preview modal, PNG export, native Share Sheet, or draft
  persistence and thumbnails.
---

# Kolaa Editor Canvas & Persistence Guide

Consult [file-map.md](./references/file-map.md) for the exact file locations of every editor model, widget, and test.

## 1. Grid Modes (`CollageGridCanvas`)
Kolaa supports two distinct grid modes controlled by `CollageProject.gridShape`:
- **Rectangular Grid (`GridShapeStyle.rectangle`)**:
  - Uses `project.layoutType` (2, 3, 4, or 6 slots) with `project.spacing` and `project.cornerRadius`.
  - **Flush rule (`spacing <= 0.5`)**: Inner cell corners are `0` and outer corners of the whole grid block are rounded as one unified unit; when `frameId == FrameStyleId.none && spacing <= 0.5 && cornerRadius > 0`, `CollageFrameContainer` uses `transparentBackground: true`.
  - **Translucent Blue Dividers (`_GridDividerOverlay`)**: Overlaid in a `Stack` with zero layout footprint (never pushes cells apart), visible **only** when `!isExportMode && selectedSlotIndex != null`.
  - **Photo Pan/Zoom Guard**: `onScaleStart`/`onScaleUpdate` on a photo slot is enabled **only** when `widget.isSelected == true`, so pinching anywhere on an unselected canvas zooms/pans the entire frame via `InteractiveViewer`.
- **Artistic Grid Shapes (`GridShapeStyle.isArtistic == true`)**:
  - 10 fixed, curated compositions defined in `GridShapeStyle` and `ArtisticGridPaths.buildSlots`.
  - When active, `GridToolPanel` hides manual slot count, spacing, and corner sliders; `EditorViewModel.setGridShape` auto-adjusts `project.slots` to `shape.fixedSlotCount`.
  - **Mandatory Hit-Testing Rules** (prevents swallowed taps in `Stack`):
    1. `ClipPath` MUST wrap `DragTarget`, `LongPressDraggable`, and `GestureDetector` inside `_ArtisticPhotoSlot`.
    2. Both `_PathSlotPainter` and `_PathSlotBorderPainter` MUST override `bool hitTest(Offset position) => false;`.
    3. Fit each slot's photo inside `Positioned.fromRect(rect: path.getBounds())` so photos center and zoom around their own shape.
  - **Geometry Rules**: Compute gaps in uniform pixel units from `math.min(w, h)` so shapes stay proportional across `1:1`, `4:5`, `4:3`, `9:16`, and `16:9`. Verify with `test/features/editor/artistic_grid_test.dart`.

## 2. Frames (`CollageFrameContainer` & `FrameToolPanel`)
- Built-in frames live in `FrameStyle.all` (textures in `assets/frames/`).
- Custom Solid (`customColor`) & Custom Gradient (`customGradient`) support:
  - 2 or 3 colors controlled by the draggable `GradientStopSlider` (`customFrameStop1`, `customFrameStop2`, `customFrameStop3`).
  - 4 stroke styles (`FrameStrokeStyle`: `solid`, `dashed`, `dotted`, `doubleLine`) with custom color and width.

## 3. Overlays (`CollageOverlayLayer` & `TextEditorSheet`)
- Types: `TextOverlayItem` (8 Google Fonts via `FontCatalog`), `EmojiOverlayItem` (emoji or `IconCatalog` Material icon with live color), `ImageOverlayItem`.
- Each overlay supports `opacity` (`0.15..1.0`) and `behindFrame` (rendered behind the grid inside `CollageFrameContainer.behindFrameOverlays`).
- Active selected overlay renders unclipped in Layer 2 of `EditorScreen` with `16px` padded corner handles (delete top-left, resize/rotate bottom-right).
- In `TextEditorSheet.initState`, always preserve explicit `null` (`Tanpa Latar`) when `widget.existing != null` (do not coalesce `null` to white).

## 4. Export, Native Share & Draft Thumbnails
- **Filename format** (`CollageExportService.buildExportFileName`): strictly lowercase, `_` for spaces in title, `-` before app suffix and timestamp: `<title>-kolaa-<YYYYMMDD>-<HHmm>` (e.g., `liburan_bali-kolaa-20261208-0135`).
- **Save & Share**: Accessible via `EditorAppBar`'s 3-dot `PopupMenuButton` (`Simpan` via `gal` to album `"Kolaa"`, `Share` via `share_plus` native share sheet).
- **Anti-Cache Thumbnails**: `LocalStorageService.saveProjectThumbnail` writes `thumbnail_<epochMs>.png` and deletes older `thumbnail*.png` files so Flutter's `ImageCache` never displays a stale draft preview on Home.
- **Exit Confirmation**: Both AppBar back and Android system back (`PopScope`) route through `EditorScreen._handleExit()`, showing `KolaaConfirmDialog` before capturing a fresh `1.5x` thumbnail and persisting the draft.

## 5. Performance & Verification
- Never call `File.existsSync()` inside `build()`; cache existence in `initState`/`didUpdateWidget` or use `Image.file(..., errorBuilder: ...)`.
- Always pass `cacheWidth` (`isExportMode ? 2048 : 1080`, `256` for thumbnails/drag previews) and `gaplessPlayback: true`.
- Run `flutter analyze` and `flutter test` after every change. In `testWidgets`, always override `localStorageServiceProvider` and `collageExportServiceProvider` with in-memory fakes to avoid FakeAsync disk hangs.
