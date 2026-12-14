# Architecture — Fantasy Veil: Visual Novels

## Runtime and stack
- Godot 4.8, GDScript, 2D Control-driven interface.
- Compatibility renderer for broad GPU support.
- Main scene is a Control-based Screen Manager.
- ThemeManager and AppSession are autoload singletons.
- Local persistence uses JSON under user://.

## Navigation
Each full-screen route has its own scene under scenes/ and a paired script under scripts/screens/.
The Screen Manager owns:
- named routes and current route data
- navigation history
- enter(data), exit(), and on_back() lifecycle calls
- common fade, slide, and dissolve transition hooks
- keyboard Escape, gamepad B, and operating-system back requests

Current routes:
- Loading -> Start -> Game Menu
- Game Menu -> Settings
- Game Menu -> legacy Read/Create bridge (preserves the existing studio until those modules are migrated)

## Shared UI
- scripts/ui/design_tokens.gd is the canonical source for palette ramps, theme colors, font paths, motion values, radii, spacing, and typography sizes.
- scripts/ui/theme_manager.gd applies Light/Dark, quality, reduced motion, and UI scaling at runtime.
- scripts/ui/responsive_layout.gd contains ratio classification and safe-area calculations.
- scripts/components contains shared glass controls, icon buttons, logo, compass, sky background, ornamental frame, dialogs, and notifications.
- resources/shaders contains the sky grade and glass screen-texture shader.

## Font assets
- Cinzel Variable — title/heading serif.
- Cormorant Garamond Italic Variable — menu and quote serif.
- Inter Variable — utility UI sans.
All three are bundled with their SIL Open Font License text files. Missing fonts produce explicit errors rather than silently using Godot's default font.

## Persistence
- Existing projects remain at user://projects/<id>.json. The existing ProjectStore remains in place and this milestone does not rewrite project files.
- Settings remain at user://settings.json. SettingsStore now merges defaults and migrates to schema version 2 without dropping unknown keys.
- ReaderStore adds user://reader_saves/<story-id>.json and user://reader_continue.json for per-story slots, history, and global Continue.

## Data boundaries
- StoryCatalog continues to keep the official Fantasy Veil shelf separate from the community shelf.
- The current Read and Create destinations use the legacy studio bridge. Dedicated screens and reader/editor runtime remain later milestones.
- Online accounts, publishing, moderation, and cloud storage are not represented as working features by this local foundation.

## Artwork and references
- Required full-bleed artwork path: assets/backgrounds/fantasy_veil_sky.jpg (1920x1080).
- Required original comparison references belong in docs/reference/.
- The binary artwork/reference images are not yet present in the repository. The app reports a missing sky asset instead of substituting shapes or placeholder artwork.

## Performance and accessibility
- Compatibility renderer is configured for desktop and mobile.
- Reduce Motion disables ambient animation and screen transitions.
- Quality modes are exposed for glass rendering. Live blur performance must be verified on the target device before High is recommended.
- ResponsiveLayout accounts for landscape ratios and platform safe areas; actual device validation remains required.
