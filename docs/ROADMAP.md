# Development Roadmap

## M1 — Foundation
- [x] Screen manager, route history, and screen lifecycle hooks.
- [x] Shared design tokens and runtime theme manager.
- [x] Responsive ratio and safe-area helper.
- [x] Bundled SIL OFL fonts and SVG icon set.
- [x] Shared glass component foundations and Compatibility renderer shader.
- [x] Settings schema migration and reader-store foundation.
- [ ] Verify shader performance and actual layout in Godot 4.8 on the target device.
- [ ] Commit the supplied background and reference images as binary assets.

## M2 — Loading, Start, and Game Menu
- [x] Loading route with staged preload progress and minimum display duration.
- [x] Start screen shown after Loading on every launch.
- [x] Exact Click to start action by touch, mouse, Enter, and Space.
- [x] Illustrated menu composition, custom hexagonal glass controls, and exit confirmation.
- [x] Read and Create bridge to preserve existing functionality.
- [ ] Pixel-match after the supplied background artwork is committed and tested at 2.25:1 and 16:9.

## M3 — Settings
- [x] Light/Dark setting and instant theme signal.
- [x] UI scale, text size, text speed, auto-advance, audio, quality, reduced motion, fullscreen, autosave, and data actions.
- [x] Saved toast and confirmation dialogs.
- [x] Master/Music/Sound audio bus layout.
- [ ] Test actual bus volume, cached blur, live blur, and theme cross-fade in Godot.

## M4 — Read flow
- Dedicated library, story details, and reader scenes.
- Per-story save slots, global Continue, history, typewriter, choices, branching, and original playable sample.

## M5 — Create flow
- Create hub and new visual novel wizard.
- Draft management and functional editor.
- Shared character/background asset library with import and reuse.

## M6 — Polish
- Accessibility, landscape/touch QA, reduced-motion behavior, responsive ratios, performance, recovery, documentation, and final reference comparisons.

## Quality gates
- Open in Godot 4.8 and resolve all parser/import errors.
- Test at 2.25:1 wide phone, 16:9, and safe-area insets.
- Verify Light and Dark themes and saved settings across relaunch.
- Verify existing project JSON and settings remain readable.
- Test touch targets, Android back, keyboard, and gamepad navigation.
- Never claim a feature is tested until it has been run on the actual project.
