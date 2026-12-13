# Product Vision

## North star

Fantasy Veil: Visual Novel Studio is a visual-novel maker and story ecosystem, not a single story or a read-only application. It should let people discover stories, create their own visual novels, and eventually share them with readers around the world.

The intended feeling is a combination of:
- Wonder and curiosity.
- Adventure and exploration.
- Knowledge and immersion.
- Community and creativity.

## The three experiences

### 1. Read

**Fantasy Veil library**
- The official story collection for the Fantasy Veil universe.
- Distinct collections such as main stories, side stories, short tales, and future categories.
- Designed to scale to a large catalogue (the long-term aspiration is 100+ stories in a category).
- Canon entries must be curated and distinguishable from examples or drafts.

**Community library**
- A separate global shelf for creator-published stories.
- Community works can have unrelated casts, plots, settings, and universes.
- Its final name is undecided.
- Future reader needs: story and chapter navigation, saved progress, search and filters, accessibility, creator pages, ratings or discovery signals only after moderation and anti-abuse rules are designed.

### 2. Create

A beginner-friendly editor with a clear path toward professional creative control.

The user explicitly called out:
- Project setup and configuration before editing.
- Project name, map/background selection, and chapter configuration.
- Characters, custom character management, expressions, details, poses, and appearance.
- Backgrounds and maps.
- VFX.
- Dialogue creation and text placement.

The long-term editor should also be planned for:
- Scene/chapter outline and a timeline.
- Asset library and import management.
- Layer ordering and compositing.
- Dialogue presentation presets and text animation.
- Branching choices, routes, flags, and variables.
- Transitions and camera framing.
- Music and sound effects.
- Preview modes and responsive layout checks.
- Undo/redo, autosave, crash recovery, and version history.
- Templates and reusable presets.
- Import/export and packaging.
- Keyboard shortcuts, touch-friendly editing, and accessibility.
- Asset validation, performance preview, and project diagnostics.

Items in this expanded list are proposed design targets, not claims that they are already implemented.

### 3. Publish

The long-term goal is global discovery and publishing. A real service needs:
- Accounts and creator identity.
- Database and API.
- Story and asset storage.
- Permissions, reporting, and moderation.
- Rate limits, backups, and abuse prevention.
- Clear privacy and content policies.

A Godot client alone cannot provide this infrastructure. Begin with free/open-source components and free tiers where practical; disclose capacity limits and never introduce a paid requirement without explicit approval.

## Visual direction

The application should look handcrafted and cohesive rather than like a generic template:
- Connected, aligned layouts with clear visual hierarchy.
- Rich surface detail, restrained texture, deliberate typography, and memorable story artwork.
- Strong but purposeful transitions and interaction feedback.
- Distinctive scene previews and story covers.
- Keep interface detail independent from expensive world effects.
- The user may provide a different UI reference later. Treat the visual system as replaceable: redesign it without rewriting catalog, project data, or editor logic.

The first milestone uses an original vector-based visual language because no user reference images or licensed art assets were supplied. This is a placeholder design direction, not a locked visual identity.

## Performance and device targets

- Low-end PCs are a first-class target.
- Mobile devices are also in scope.
- Godot 4 Compatibility renderer is the current broad-compatibility baseline and must be tested on actual target devices.
- Prefer 2D composition, lightweight vectors, controlled animation, texture atlases, sensible asset sizes, and lazy loading.
- Offer quality/effects controls, reduced motion, and eventually texture/map quality controls.
- Keep readability, navigation, and UI detailing stable as visual effects are reduced.

Do not promise a specific frame rate or universal performance without measuring on the user's actual PC and mobile devices.

## Cost constraints

The project should use free/open-source software, original assets, or correctly licensed free resources wherever possible. No paid subscriptions, required purchases, or paid hosting should be silently introduced. If a future feature cannot be delivered sustainably for free, explain the constraint and ask before adopting it.

## Workflow

The user provides ideas, preferences, and test feedback. The assistant develops through GitHub. The user pulls updates and tests them in Godot, then supplies screenshots or errors. Keep milestones usable and avoid asking the user to perform code edits manually when repository access can do the work.
