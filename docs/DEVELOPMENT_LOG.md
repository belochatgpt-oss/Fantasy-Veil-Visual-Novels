# Development Log

## 2026-12-14 — Modular startup/menu/settings foundation

### Added
- Screen manager with route history and common transitions.
- Separate Loading, Start, Game Menu, Settings, and legacy bridge scenes.
- Shared design tokens for supplied color ramps, theme palettes, typography paths, motion timings, radii, and spacing.
- Runtime theme manager with Light/Dark, quality, reduce-motion, and UI-scale settings.
- Responsive safe-area and ratio helper.
- Shared glass components, hexagonal menu button, custom compass/logo marks, dialog, and toast.
- SVG icon set and three SIL Open Font License font families.
- Reader-store foundation for per-story save slots, history, and global Continue.
- Settings schema migration that preserves unknown and existing values.
- Master, Music, and Sound audio buses.
- Architecture and reference-asset notes.

### Compatibility
- The previous all-in-one studio remains available through a legacy bridge for Read and Create while dedicated modules are built.
- Existing project JSON is not rewritten by this change.
- Existing settings are merged with new defaults and assigned schema version 2; unknown keys are retained.

### Not yet verified
- The supplied background artwork and screenshots have not yet been transferred into the repository as binary assets. The app expects the sky at assets/backgrounds/fantasy_veil_sky.jpg and the original reference screenshots in docs/reference/.
- Godot 4.8 is not installed in the editing environment, so parser, shader, rendering, touch, and viewport checks must be run in Godot before calling this milestone runtime-verified.
- Live screen-texture blur performance in Compatibility renderer remains untested on the target device.
- The Read and Create routes still use the preserved legacy studio; the new dedicated Read and Create flows are later milestones.


## 2026-12-14 — Post-merge M1–M3 corrections (PR #2)

### Corrected
- Settings icon rail now loads the bundled SVG assets instead of showing resource paths as button labels.
- Reading text-size preview now changes while the slider moves.
- Light/Dark changes rebuild Settings with the selected palette and a short transition; the transition is omitted when Reduce Motion is enabled.
- Persisted fullscreen and Master/Music/Sound levels are applied when ThemeManager starts and when settings are reset.
- Startup, Start, Game Menu, and Settings now use the shared safe-area helper.
- Sky artwork keeps its aspect ratio on wide displays; the Continue chip no longer overlaps Create.
- Loading preloads all bundled SVG icons as part of its staged progress.
- Settings cards now use the shared glass-panel component and its High/Balanced/Low quality handling.

### Documentation
- Added `scripts/ui/responsive_layout.gd` and layout tokens.
- Updated architecture notes and recorded the true source-art dimensions and missing image dependencies.

### Verification
- PR #2 GitHub Actions: Godot 4.8 import/parser completed successfully.
- PR #2 GitHub Actions: main-scene smoke-test completed successfully.
- Not yet tested on the user's Android device: touch feel, safe-area behavior, 2.25:1 and 16:9 composition, live blur performance, and saved-data behavior.

### Remaining blockers / scope
- The sky image and five reference screenshots are not yet committed as binary repository files. The supplied sky source is 1536 × 864; it is still 16:9 and must be preserved without stretching.
- Balanced blur requires `assets/backgrounds/fantasy_veil_sky_blur.jpg`, which is not present.
- Fade and slide transitions exist; dissolve remains outstanding.
- The Loading progress is staged by resource groups rather than byte-weighted asynchronous loading.
- Read and Create still use the legacy bridge. Dedicated Read and Create/Editor milestones have not started.


## 2026-12-14 — Startup control and Settings corrections

### Added or corrected
- Loading progress now uses a reusable ornate star-ended progress control with the supplied track/fill palette tokens.
- Loading quote now places the sparkle immediately after the first line.
- Loading uses the reference wording `LOADING...` and the Loading logo subtitle is `VISUAL NOVEL`; the Game Menu keeps `VISUAL NOVELS`.
- Loading, Start, and Game Menu instantiate the sky script on a `TextureRect`, matching the script's native base type.
- Settings' icon rail uses the actual SVG textures, its reading-size preview responds live, and Light/Dark switching refreshes the screen.
- Persisted fullscreen and audio levels are applied during ThemeManager startup and reset.
- Shared safe-area handling is applied to startup/menu and Settings layouts.
- Sky artwork uses aspect-cover to avoid distortion on wide phone layouts.
- Architecture and asset notes now state the source image's measured dimensions and outstanding binary files.

### Validation
- GitHub Actions run #17 (Godot 4.8) passed after the latest code changes:
  - Import project and parse scripts: success.
  - Main-scene smoke test: success.
- CI does not replace actual device testing. Touch behavior, 2.25:1/16:9 visual composition, screen safe areas, live blur performance, and pixel-level comparison remain unverified on the target device.

### Outstanding
- The sky artwork and five original reference images still need to be uploaded as binary assets in the repository.
- Balanced glass blur still needs `assets/backgrounds/fantasy_veil_sky_blur.jpg`.
- Dissolve transition, dedicated Read and Create scenes, and the M4–M6 feature set remain outstanding.
