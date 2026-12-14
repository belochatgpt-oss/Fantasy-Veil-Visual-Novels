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
