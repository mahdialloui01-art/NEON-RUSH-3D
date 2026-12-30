# Universal Animation Library — Integrated source pack

This folder currently contains the two uploaded Quaternius Universal Animation Library GLB packs:

- `UAL1_Standard.glb` — 43 animation clips, 65-joint Armature.
- `UAL1_Standard_RM.glb` — same 43 clips and 65-joint Armature; RM denotes the root-motion variant.

## Verified compatibility

The GLB skin joint names and order were inspected against both character models:
- `assets/characters/Elf_Male.glb`: exact 65-joint match.
- `assets/characters/Orc_Male.glb`: exact 65-joint match.

This is an exact skeleton joint-name/order match at the GLB data level. It is a strong compatibility result, but in-engine visual testing and retarget/import validation are still required before shipping.

## Useful clips found

- Locomotion: `Idle_Loop`, `Walk_Loop`, `Jog_Fwd_Loop`, `Sprint_Loop`, `Crouch_Idle_Loop`, `Crouch_Fwd_Loop`.
- Jump/movement: `Jump_Start`, `Jump_Loop`, `Jump_Land`, `Roll`.
- Combat: `Sword_Idle`, `Sword_Attack`, `Punch_Jab`, `Punch_Cross`.
- Reactions/death: `Hit_Chest`, `Hit_Head`, `Death01`.

Other clips in the pack include interaction, spell, swimming, sitting, and utility animations.

## Integration policy

- Treat `UAL1_Standard.glb` as the initial in-place animation source for code-driven character movement.
- Keep `UAL1_Standard_RM.glb` as the alternative for a later root-motion evaluation; do not run root motion and script-driven movement simultaneously without explicit root-motion handling.
- Both files are source packs containing multiple named clips. Do not split or rename them at this stage.
- The same animation skeleton is compatible by joint naming/order with both supplied character models, but validate scale, facing direction, bind pose, and playback in Godot 4.3 before connecting gameplay states.
- Preserve the original license documentation with the pack.
