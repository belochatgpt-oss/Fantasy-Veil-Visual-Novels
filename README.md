# Fantasy Veil: Visual Novel Studio

A free-first, performance-aware visual novel reading and creation studio for the Fantasy Veil universe and independent creators.

## Current milestone: 0.1 — Studio Foundation

This first playable foundation includes:
- A responsive studio shell and custom visual system.
- Separate Fantasy Veil and community story shelves with clearly labelled sample entries.
- A reading-preview screen with chapter navigation.
- A new-project setup flow.
- A local scene editor foundation with chapters, scenes, backgrounds, dialogue, character slots, effect presets, audio-cue records, and story variables.
- Local project and settings persistence.
- A low-cost animated vector backdrop, reduced-motion option, and quality setting.
- Separate product vision, architecture, and roadmap documents.

The sample stories are illustrative placeholders. They are not established Fantasy Veil canon, and the community shelf is not yet connected to a public publishing service.

## Open in Godot

1. Clone or download this repository.
2. Open Godot 4.8.
3. Choose **Import** and select this repository's project.godot file.
4. Open the project and press **F5** to run it. The main scene is scenes/main.tscn.

## Local data

Drafts and settings are stored in the operating system's Godot user-data directory:
- user://projects/*.json
- user://settings.json

These local files are not automatically uploaded to GitHub or a cloud service.

## Design and engineering principles

- Free and open-source tooling and assets wherever possible.
- Low-end desktop and mobile-class performance are primary constraints.
- UI clarity and detail must remain strong when world effects are reduced.
- Modular systems should support a larger editor without turning the first version into a monolith.
- No cloud publishing, accounts, or user uploads are claimed until the required backend, security, moderation, and storage exist.

See docs/PROJECT_VISION.md, docs/ARCHITECTURE.md, and docs/ROADMAP.md.
