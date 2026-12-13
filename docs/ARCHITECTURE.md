# Architecture Notes

## Current structure

    project.godot
    scenes/
      main.tscn
    scripts/
      app.gd
      ui/
        design_system.gd
      components/
        ambient_backdrop.gd
        portal_art.gd
      data/
        story_catalog.gd
      services/
        project_store.gd
        settings_store.gd
    docs/
      PROJECT_VISION.md
      ARCHITECTURE.md
      ROADMAP.md

## Layers and responsibilities

- **app.gd**: screen composition, navigation, and high-level interaction orchestration. Keep business logic and persistence in services.
- **design_system.gd**: palette, labels, button states, panel styles, and common layout helpers. This should be the primary replacement point if the user later supplies a new UI reference.
- **components/**: reusable visual elements such as the ambient backdrop and vector illustration. Keep drawing code lightweight and self-contained.
- **data/**: sample catalog data and, later, typed story/project schemas and validation.
- **services/**: local persistence today; repository/API adapters can be added later without tying UI directly to cloud services.
- **docs/**: product intent and decisions, separate from the README as requested.

## Project data shape

A local project is JSON-backed and versioned. Current fields include:
- id, name, created_at, updated_at, version, summary.
- chapters, each with an id, name, and scenes.
- scenes with id, name, background, dialogue, characters, and effects.
- project-level character, audio, variable, and asset collections.

Future schema changes should use explicit migrations keyed by version. Do not discard a user's saved local project when adding new fields.

## Persistence

- Project drafts: user://projects/<project-id>.json.
- Studio settings: user://settings.json.
- These are local to the device and are not synchronized to GitHub.
- Any eventual cloud sync must be opt-in, conflict-aware, and designed around user ownership and backups.

## Performance rules

- Prefer Control/CanvasItem composition and avoid unnecessary 3D.
- Keep the ambient background to a bounded number of simple vector draws.
- Respect reduce-motion and quality settings.
- Avoid loading full-resolution art until needed; future asset import must validate dimensions, formats, and memory cost.
- Avoid rebuilding large editor documents on every keystroke.
- Separate UI scale and readability from VFX quality.

## Current limitations

- Story catalogue is local demo data.
- Reader excerpt content is illustrative.
- Editor supports a basic local chapter/scene structure and simple dialogue insertion.
- Character slots, background presets, effect presets, audio cues, and variables are data foundations, not finished production-grade tools.
- No image import pipeline, layered maps, advanced dialogue layout, branching runtime, export pipeline, user accounts, online publishing, remote database, or moderation system yet.
- CI/headless validation and actual low-end PC/mobile testing remain outstanding.
