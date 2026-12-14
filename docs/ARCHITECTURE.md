# Architecture Notes

## Active application shell

Godot 4.8 project using the 2D Compatibility renderer. The main scene is a modular route host:

- `scenes/main.tscn` loads `scripts/app/screen_manager.gd`.
- Startup routes: `scenes/startup/loading_screen.tscn` and `scenes/startup/start_screen.tscn`.
- Main menu: `scenes/menu/game_menu.tscn`.
- Settings: `scenes/settings/settings_screen.tscn`.
- Read and Create currently enter the preserved legacy studio through `scenes/legacy/legacy_bridge_screen.gd`; dedicated Read and Create screens are not complete yet.

## Code layers

- `scripts/app/screen_manager.gd`: route registry, navigation history, lifecycle calls, Android back/Escape/gamepad back handling, and shared fade/slide transitions.
- `scripts/app/app_session.gd`: cached project and story indexes.
- `scripts/screens/screen_base.gd`: shared `enter(data)`, `exit()`, `on_back()`, and navigation helper.
- `scripts/screens/startup/`, `scripts/screens/menu/`, `scripts/screens/settings/`: separate screen scripts.
- `scripts/ui/design_tokens.gd`: shared palette ramps, theme values, typography paths, motion timings, radii, spacing, and layout measurements.
- `scripts/ui/theme_manager.gd`: theme, quality, reduced motion, UI scale, bundled font loading, persisted display mode, and audio-bus levels.
- `scripts/ui/responsive_layout.gd`: shared safe-area inset and aspect-ratio helpers.
- `scripts/components/`: reusable glass panels, hexagonal menu buttons, dialogs, frame, logo, compass mark, and background.
- `resources/shaders/`: Compatibility-renderer glass blur and sky treatment shaders.
- `assets/icons/` and `assets/fonts/`: SVG line icons and bundled SIL OFL fonts with license files.
- `scripts/services/`: local project, settings, and reader-save persistence.
- `scripts/data/story_catalog.gd`: separate Fantasy Veil and community sample shelves.

## Screen lifecycle and navigation

Each modular screen inherits the common screen base and may implement:

- `enter(data)` to receive route data.
- `exit()` before it is removed.
- `on_back()` to intercept Back when needed.

The Screen Manager keeps route/data history. Loading is shown on every launch, followed by the Start screen, then the Game Menu after the user activates `Click to start`. The Game Menu intercepts Back to show the exit confirmation. Read and Create remain bridged to the existing studio until their dedicated scenes are implemented.

## Persistence and migration

- Existing project drafts remain at `user://projects/<project-id>.json`.
- Studio settings remain at `user://settings.json`.
- Reader data is separate under `user://reader_saves/`, with a global Continue record at `user://reader_continue.json`.
- Settings use schema version 2. The migration merges defaults with existing values and retains unknown keys.
- Project-store data is not rewritten by the startup/menu/settings foundation.

Any future project-schema changes must use explicit versioned migrations. Never clear existing user data as a side effect of an update.

## Visual system

- Light and Dark palettes are centralized in `design_tokens.gd`.
- Fonts: Cinzel Variable, Cormorant Garamond Italic Variable, and Inter Variable; font license files are bundled beside them.
- Menu/background art is loaded only from the required asset path. Missing art is reported rather than replaced with a generated approximation.
- Glass panels use the shared shader component. High quality uses live screen-texture blur; Balanced requires a cached blurred image; Low uses a flat tint.
- Startup, menu, and Settings content apply the shared safe-area helper. The sky image uses aspect-cover rather than stretching to a different ratio.

## Validation and known limitations

The merged M1–M3 foundation passed the repository's Godot 4.8 GitHub Actions import/parser and main-scene smoke-test workflow. A CI pass does not replace testing on the user's actual Android device.

The following items are still open:

- `assets/backgrounds/fantasy_veil_sky.jpg` is not yet present in the repository. The source image currently attached in the conversation is 1536 × 864 (16:9), not the 1920 × 1080 value originally specified. Keep the original aspect ratio; do not stretch it.
- `assets/backgrounds/fantasy_veil_sky_blur.jpg` is not present. Balanced glass quality therefore falls back to a flat tint with a warning until a cached blur is added.
- The five reference screenshots are not committed under `docs/reference/`; the current README records the expected filenames.
- Pixel-accurate image comparison, live blur speed, touch target comfort, safe-area behavior, 2.25:1 and 16:9 visual checks, and theme persistence need device/render testing.
- The requested dissolve transition is not implemented yet; the current Screen Manager supports fade and slide.
- Loading uses staged resource tasks and a minimum 2.5-second display, but it is not a byte-weighted asynchronous loader.
- Read and Create are still served by the legacy studio. The dedicated Read/Reader and Create/Editor milestones remain outstanding.
- The glass Settings cards, category navigation, saved preferences, audio bus resource, and reader-save storage are foundations; full application behavior still requires the later Read and Create milestones.

Do not describe M1–M3 as pixel-matched or device-verified until the missing artwork is committed and the user tests the build on the target device.
