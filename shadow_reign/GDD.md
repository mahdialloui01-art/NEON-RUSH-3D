# SHADOW REIGN — Game Design Document
## Production specification v2.0

**Product:** SHADOW REIGN — عرش الظلال  
**Genre:** Single-player dark-fantasy action adventure  
**Target:** Android first; offline single-player  
**Presentation:** 2.5D gameplay using authored 3D characters and environments  
**Engine:** Godot 4.3, GDScript, GL Compatibility renderer  
**Orientation:** Landscape  
**Status:** Production rebuild specification. The existing capsule-and-box prototype is a disposable mechanics test, not the visual or gameplay target.

---

## 1. Product vision

Deliver a premium-feeling, controller-like action experience on Android: deliberate movement, readable combat, strong animation timing, coherent world art direction, responsive touch controls, and a memorable first chapter.

The game must not rely on primitive capsules as final characters, random procedural pillars as final environments, placeholder labels as a final HUD, or unlicensed marketplace assets.

## 2. Creative direction

### World
The fallen kingdom of Irador is built from black basalt, weathered limestone, tarnished iron, burned timber, and restrained cyan shadow-energy. Crimson is reserved for hostile magic and enemy threat cues.

### Visual rules
- Strong foreground/midground/background separation for side-on readability.
- Consistent scale, silhouette, material response, and lighting across every asset.
- Cinematic composition without obscuring attack telegraphs or hazards.
- Character proportions and equipment remain consistent between gameplay, portraits, and story scenes.
- Avoid excessive bloom, noisy particles, and indiscriminate emissive materials.

### Camera
- Side-on orthographic camera with authored framing per encounter.
- Smooth player follow with dead-zone and bounded camera volumes.
- Camera shake is brief, intensity-scaled, and disabled/reduced in accessibility settings.
- Depth is used for visual richness, not to make combat-plane positioning ambiguous.

## 3. Narrative premise

Kingdom of Irador fell after its ruler attempted to command the ancient Heart of Shadow. Kael, a surviving swordsman bound to the relic, descends through the ruined kingdom to reach the Black Throne and discover what the king awakened.

### Chapter sequence
1. The Forgotten Village — traversal, basic combat, first elite encounter.
2. The Cursed Forest — environmental hazards and first shadow ability.
3. Fortress of the Dead — shielded enemies and parry lessons.
4. Kingdom of Ash — enemy commanders and multi-wave encounters.
5. The Black Throne — final boss and narrative resolution.

## 4. First production vertical slice

**Scope:** The Forgotten Village, a polished 8–12 minute playable chapter segment. This is the quality gate for the rest of production.

It must contain:
- A title/menu entry into the chapter and a short in-engine opening.
- A traversable village route with landmarks, foreground depth, lighting and atmosphere.
- A complete player controller: acceleration/deceleration, jump, dodge, recovery, attack chains, hit reactions and death.
- At least two distinct enemy behaviours, not recoloured copies.
- One authored encounter arena and one mini-boss/elite encounter.
- Checkpoint, health/resource UI, pause/settings and restart flow.
- Sound effects, ambient layer, music mix and combat feedback.
- Touch controls with safe-area-aware layout and adjustable opacity/size.
- Clear start, progression, checkpoint, encounter completion and chapter-end states.

## 5. Combat design

### Player verbs
- Move and turn with responsive acceleration.
- Jump with controlled airtime and landing recovery.
- Dodge with a readable travel distance and explicitly bounded invulnerability frames.
- Light attack chain with authored combo windows and cancel rules.
- Heavy attack with commitment, impact and recovery.
- Block/parry with timing window and feedback.
- Shadow ability unlocked through chapter progression.

### Combat requirements
- Attacks use authored hitboxes and active frames; no distance-only damage shortcuts.
- Damage, hit stun, knockback, invulnerability and cooldown values live in data resources.
- Enemy attacks have anticipation, active and recovery phases.
- Hit pause, camera response, VFX and audio are synchronized to impact frames.
- Combat plane, facing, range and vertical separation are validated before a hit registers.
- Every action has clear animation, audio and UI feedback.

## 6. Enemy roster

- **Hollow Guard:** basic melee enemy; approach, telegraph, strike, recover.
- **Ash Hound:** fast flanker; pounce, retreat and reposition.
- **Veil Acolyte:** ranged pressure; projectile warning and relocation.
- **Grave Knight:** elite defensive enemy; guard, punish unsafe attacks, vulnerable after parry.
- **Village Warden:** vertical-slice mini-boss with a small readable move set and phase change.

Enemies must use explicit state machines, configurable stats and authored attack definitions.

## 7. Progression and rewards

- Checkpoint-based chapter persistence.
- XP and upgrade currency awarded for encounters and exploration.
- Weapon and skill progression introduced gradually.
- Collectibles provide lore and optional rewards.
- Save format is versioned and resilient to missing/older fields.
- No pay-to-win or online dependency in the initial release.

## 8. UX and accessibility

- Landscape-first UI designed for phone aspect ratios and safe areas.
- Touch controls support simultaneous movement and combat input.
- Button states, cooldowns and disabled states are visually legible.
- Adjustable UI scale, opacity, camera shake and audio levels.
- Pause must stop gameplay simulation and release held touch actions.
- Menus must support touch, keyboard and gamepad navigation.

## 9. Technical architecture

### Scene ownership
- Main: boot, menu flow and scene transitions.
- Level: environment, spawn points, camera bounds, checkpoints and encounter triggers.
- Player: movement, combat, health, animation and input adapter.
- Enemy: reusable state machine, health, perception and attack execution.
- Combat: hitbox/hurtbox, damage payload, hit stop and combat event routing.
- UI: HUD, menus, pause, settings and touch controls.
- Systems: save, audio, settings, localization and scene loading.

### Engineering rules
- Separate data from behaviour using typed Resources where appropriate.
- Prefer signals/events over hard-coded scene lookups.
- Avoid one monolithic script that creates the entire world and UI.
- Keep gameplay simulation independent from UI presentation.
- Use deterministic state transitions and explicit ownership/lifecycle.
- Avoid runtime-created final art; use authored/imported assets.
- All external assets require documented source, license and attribution obligations.

## 10. Android performance and quality

- GL Compatibility renderer for broad device support.
- 30 FPS minimum target during representative combat on supported devices; 60 FPS target on capable devices.
- Profile on actual hardware; editor performance is not acceptance evidence.
- Use LOD/mesh simplification, texture budgets, baked/static lighting where appropriate, pooled transient effects and bounded particle counts.
- Test thermal behaviour, memory, loading, touch latency, aspect ratios and suspend/resume.
- No claim of device compatibility until tested on a physical device.

## 11. Definition of done

A feature is not complete because it compiles. It is complete only when:
1. Its behaviour is implemented and reviewed.
2. It has clear visual/audio feedback.
3. It works with touch input and keyboard/gamepad where applicable.
4. It survives restart, pause/resume and scene transitions.
5. It passes headless import/runtime checks.
6. It is profiled in a release-like Android build.
7. Its acceptance criteria are recorded and verified.

## 12. Release discipline

The current debug APK is an engineering smoke-test artifact only. It is not a release candidate. A release candidate requires a release export, app icon and metadata, signed package, device QA, crash-free test sessions, and a complete first-chapter experience.
