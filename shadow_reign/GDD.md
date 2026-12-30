# SHADOW REIGN — Game Design Document (GDD) v1.0

## High concept
A single-player 2.5D dark-fantasy action adventure for Android. The player controls Kael, a swordsman drawn into the ruined kingdom of Irador after an ancient ritual awakens the Heart of Shadow.

## Pillars
1. Responsive side-on melee combat.
2. Readable enemy telegraphs and meaningful dodge timing.
3. A moody 3D world presented through a 2.5D camera.
4. Offline-first play and scalable Android performance.

## Player
- Light melee attack and combo foundation
- Jump and directional movement
- Short dodge with a brief invulnerability window
- Health and future shadow-energy resource

## Enemies
- Shadow soldier: baseline melee opponent
- Future archetypes: shield knight, ranged caster, beast, chapter boss
- Prototype AI: approach, stop within melee range, deal timed contact-range damage

## World and chapters
1. The Forgotten Village — movement and combat tutorial
2. The Cursed Forest — first shadow ability
3. Fortress of the Dead — elite enemies
4. Kingdom of Ash — enemy commanders
5. The Black Throne — final encounter

## Progression
Future full-game systems: XP, weapon upgrades, skill tree, health/energy upgrades, collectibles, checkpoints and chapter unlocks.

## Controls
- Move: A/D or left/right touch buttons
- Jump: Space or JUMP
- Attack: J or ATTACK
- Dodge: K/Shift or DODGE
- Restart after end: R

## Visual direction
Dark steel and stone, cyan energy accents, muted crimson enemy palette, restrained bloom/emission, silhouette-first character readability. Prototype uses procedural primitive meshes as temporary placeholders; these are not final character or environment assets.

## Technical plan
- Engine: Godot 4.3
- Language: GDScript
- Rendering: GL Compatibility for broad Android support
- Gameplay: CharacterBody3D, physics collision, script-driven enemy state logic
- Camera: orthographic side-on perspective
- Save system: planned local versioned save data
- Audio: planned original/licensed effects and music

## Performance targets
- 30 FPS baseline on supported lower-tier devices
- 60 FPS target on capable mid/high-tier devices
- Avoid expensive real-time effects; use baked/static lighting where practical
- Validate memory, thermals, resolution scaling and touch layout on real devices

## Production milestones
1. Prototype: movement, camera, arena, melee, one enemy, HUD and touch controls
2. Gameplay: combat feedback, enemy archetypes, boss state machines and progression
3. World: chapter environments, checkpoints and level transitions
4. Presentation: animation, VFX, audio and menus
5. Android QA: device matrix, performance and input testing
6. Release: signed APK/AAB and store assets

## Current acceptance criteria
Prototype milestone is not accepted until Godot import, headless runtime smoke test and Android device testing pass. The current GitHub workflow performs the first two checks; no APK is claimed at this stage.
