# SHADOW REIGN — Production Plan

## Current assessment

The current branch contains a functional mechanics proof-of-concept. Its main scene builds the arena and HUD procedurally; the player and enemy are primitive capsule meshes; combat is based on a simple distance check; progression, menus, authored levels, animation, audio and save systems are not implemented. This is not a shippable game.

## Production gates

### Gate 0 — Foundation audit (in progress)
- [x] Confirm project isolation on `shadow-reign-prototype`.
- [x] Confirm current Android debug export pipeline can produce an artifact.
- [x] Document the gap between prototype and production quality.
- [ ] Establish a clean modular scene/system layout.
- [ ] Add project import and runtime smoke tests to CI.
- [ ] Lock a consistent art bible and asset-license register.

### Gate 1 — Character and combat vertical slice
- Replace capsule player with an authored, rigged humanoid character.
- Integrate locomotion, jump, dodge, attack chain, hit reaction and death animations.
- Implement explicit player states and data-driven combat timings.
- Implement hitbox/hurtbox combat with attack telegraphs and recovery windows.
- Deliver two visually and behaviourally distinct enemy archetypes.
- Acceptance: a complete encounter is readable, responsive and repeatable on touch controls.

### Gate 2 — Forgotten Village environment
- Build a modular village kit with a consistent texel/material scale.
- Compose foreground, playable plane and background layers.
- Add lighting, fog/atmosphere, decals, environmental storytelling and collision.
- Add camera bounds, traversal route, encounter triggers and checkpoint.
- Acceptance: a continuous playable route with no placeholder geometry in the player-facing path.

### Gate 3 — UX, audio and progression
- Main menu, pause, settings, HUD, checkpoint and chapter completion.
- Touch layout, safe-area handling, simultaneous input and customization.
- Audio buses, ambient sound, combat mix and accessibility options.
- Versioned local save and basic progression.
- Acceptance: a new player can launch, play, pause, resume, die, restart and complete the slice without developer intervention.

### Gate 4 — Android quality
- Import, runtime, export and artifact verification in CI.
- Physical-device test on the target Oppo device and at least one lower-tier Android device.
- Measure frame time, memory, loading and thermal behaviour.
- Resolve crashes, input conflicts, UI clipping and suspend/resume issues.
- Acceptance: recorded QA checklist passes; no unverified performance claims.

### Gate 5 — Content production
- Expand the validated environment/combat pipeline to the remaining four chapters.
- Add bosses, abilities, weapons, secrets, narrative scenes and localization.
- Preserve the first-chapter quality bar across all content.

## Asset policy

- Prefer original commissioned/generated-and-reviewed assets or clearly licensed CC0/CC-BY assets.
- Record asset name, creator, source URL, license and required attribution.
- Do not import ripped assets, copyrighted game characters, music or textures.
- Temporary primitives are permitted only for greyboxing and must be visibly tracked as placeholders.

## Engineering workflow

1. Work only on `shadow-reign-prototype`.
2. Make small, reviewable commits with a clear purpose.
3. Run Godot headless import and runtime smoke tests before Android export.
4. Verify the APK exists, has a valid package identity and installs before sharing it.
5. Never label a prototype or debug artifact as a finished game.
6. Preserve the existing NEON-RUSH-3D project and its main branch.

## Immediate next implementation task

Refactor the monolithic procedural scene into separate level, player, enemy, combat and UI scenes. Do not add more content until this separation is stable and tested.
