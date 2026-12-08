# Kolaa Editor File Map

## Models & Services (`lib/features/editor/data/`)
- `models/collage_project.dart` — Root immutable project model + JSON serialization + `withLayout` / `withSlotCount`.
- `models/grid_layout_type.dart` — Rectangular grid presets (2, 3, 4, 6 slots).
- `models/grid_shape_style.dart` — `rectangle` + 10 fixed artistic compositions (`fixedSlotCount`, `isArtistic`).
- `models/grid_photo_slot.dart` — Per-slot photo path, scale, and offset.
- `models/frame_style.dart` — `FrameStyleId`, `FrameStrokeStyle`, `FrameDecorationType`, and preset definitions.
- `models/canvas_overlay.dart` — Sealed `CanvasOverlay` hierarchy (`TextOverlayItem`, `EmojiOverlayItem`, `ImageOverlayItem`).
- `collage_export_service.dart` — `capturePng`, `saveToGallery` (`gal`), `shareImage` (`share_plus`), `buildExportFileName`.
- `font_catalog.dart` — 8 curated Google Fonts for text overlays.
- `icon_catalog.dart` — Curated emoji list and Material icon catalog.

## ViewModel (`lib/features/editor/view_model/`)
- `editor_view_model.dart` — `EditorState`, `EditorTool`, `EditorViewModel` (undo/redo stack, slot transforms, grid splits, frame/gradient updates, overlay CRUD, expand toggle on active tab tap, draft persistence).

## Views & Widgets (`lib/features/editor/view/`)
- `editor_screen.dart` — Main screen orchestrator (`InteractiveViewer`, `PopScope`, `AnnotatedRegion`, `RepaintBoundary`).
- `widgets/editor_app_bar.dart` — Transparent-on-expand AppBar, inline title rename, 3-dot dropdown (`Simpan` / `Share`).
- `widgets/editor_bottom_deck.dart` — Studio bar (`Undo`, `Redo`, `Pratinjau`), semi-transparent tool sheet, 5-tab bottom bar.
- `widgets/collage_frame_container.dart` — Frame renderer (textures, custom 2/3-stop gradient, 4 stroke styles, transparent flush mode).
- `widgets/collage_grid_canvas.dart` — Rectangular grid + flush outer rounding + `_GridDividerOverlay` + `_ArtisticPhotoSlot`.
- `widgets/artistic_grid_paths.dart` — Mathematical path builders for all 10 artistic shapes + `ArtisticGridPreview`.
- `widgets/movable_grid_wrapper.dart` — Free move/scale wrapper for the whole grid block.
- `widgets/collage_overlay_layer.dart` — Positioned overlay renderer with PicsArt corner handles.
- `widgets/collage_preview_dialog.dart` — Full-screen dark preview modal with `InteractiveViewer` and X close icon.
- `widgets/grid_tool_panel.dart` — Shape picker, layout count, ratio, scale/spacing/corner sliders, and `Pindah Grid` button.
- `widgets/frame_tool_panel.dart` — Frame picker, 2/3-color custom gradient controls, `GradientStopSlider`, stroke controls.
- `widgets/gradient_stop_slider.dart` — Custom 2/3-dot draggable gradient stop track.
- `widgets/text_tool_panel.dart` & `widgets/text_editor_dialog.dart` — Text overlay list and live-preview typography sheet.
- `widgets/emoji_tool_panel.dart` — Emoji & `Ikon Cantik` picker with live color swatches.
- `widgets/image_overlay_tool_panel.dart` — Gallery/Camera overlay picker and layer list.
- `widgets/overlay_style_bar.dart` — Shared opacity slider + `Depan` / `Belakang Grid` toggle.
- `widgets/photo_slot_action_sheet.dart` — Per-slot photo actions (Gallery, Camera, Zoom, Reset, Delete).
- `widgets/export_success_dialog.dart` — Post-save confirmation modal built on `KolaaDialog`.

## Automated Tests (`test/`)
- `test/features/editor/artistic_grid_test.dart` — Honeycomb equilateral geometry & independent tap hit-testing for all 10 artistic shapes.
- `test/features/editor/collage_project_test.dart` — JSON round-trip & layout switching.
- `test/features/editor/editor_view_model_test.dart` — Undo/redo, overlays, 3-stop gradients, filename formatting, persistence.
- `test/features/history/draft_repository_test.dart` — Draft CRUD and durable media cleanup.
- `test/widget_test.dart` — End-to-end Home → Editor → Export → Draft flows + 360px overflow guard.
