# Development Roadmap

## Milestone 0.1 — Studio Foundation

- [x] Godot project launch scene and application shell.
- [x] Shared visual system and reusable panel/button helpers.
- [x] Responsive compact sidebar and basic page transitions.
- [x] Separate Fantasy Veil and community sample shelves.
- [x] Story reading-preview screen and chapter navigation.
- [x] Project setup flow.
- [x] Local JSON project persistence.
- [x] Editor outline and stage-preview foundation.
- [x] Dialogue line creation and storage.
- [x] Character-slot, background, effect, audio-cue, and variable data foundations.
- [x] Local settings and reduced-motion/effect-quality controls.
- [x] Product vision, architecture, and roadmap documentation.

## Milestone 0.2 — Editor usability

- Typed project/story schemas and versioned migrations.
- Dedicated chapter and scene selection, scene reorder, duplicate, and delete.
- Real character manager: image import, sprite/pose/expression states, positioning, layers, and reusable character profiles.
- Background/map manager with crop, pan, layers, parallax options, and resolution budgeting.
- Dialogue layout system: speaker styles, text placement, reveal speed, choices, and branching.
- Timeline for dialogue, transitions, character motion, and VFX.
- Undo/redo, dirty-state tracking, autosave intervals, recovery, and version snapshots.
- Functional preview player with keyboard/touch controls.

## Milestone 0.3 — Art and presentation

- Asset import and validation pipeline.
- Free/original asset packs and documented licenses.
- Texture and map quality settings, memory estimates, caching, and lazy loading.
- More distinctive scene art, environment layers, and controlled particles.
- Animation presets and transition editor.
- Accessibility and typography controls.

## Milestone 0.4 — Reading experience

- Full story reader with persistent progress and bookmarks.
- Chapter/episode navigation and table of contents.
- Responsive text and image presentation.
- Search, tags, categories, creator attribution, and reading preferences.
- Official Fantasy Veil editorial/curation workflow.

## Milestone 0.5 — Export and creator workflow

- Project validation and diagnostics.
- Local playable preview and export formats.
- Shareable project packages and backup/restore.
- Templates, reusable assets, keyboard shortcuts, and touch-friendly editor interactions.

## Milestone 0.6+ — Community and publishing

- Evaluate a free/open-source backend and available free tiers.
- Design data ownership, moderation, reporting, privacy, and abuse prevention before public launch.
- Creator accounts and profiles.
- Upload pipeline with file limits and validation.
- Community library search, discovery, and reader feedback.
- Publishing dashboard, revisions, and takedown/report flows.

## Quality gates for every milestone

- Open and run on the user's actual Godot version.
- Test a low-end desktop configuration before increasing visual complexity.
- Test mobile layout and interaction before calling mobile support complete.
- Preserve the local project data schema or migrate it safely.
- Do not add paid dependencies or assets without explicit approval.
- Keep the UI replaceable so future visual references can change the look without rewriting core data systems.
