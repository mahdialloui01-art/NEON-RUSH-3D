# Licensed character assets — SHADOW REIGN

This folder is the destination for the **GLB (Godot-Unreal)** exports from
Quaternius' *Characters - Fantasy Races Kit [Standard]*.

Copy these files into this directory (keep the exact filenames):

- `Elf_Male.glb` — Kael / player
- `Orc_Male.glb` — Hollow Guard / first enemy
- `Elf_Female.glb` — reserved for a later NPC
- `Orc_Female.glb` — reserved for an elite enemy

The player and enemy scripts detect the first two files automatically. If a GLB
is absent, the greybox capsule remains visible so CI and clean checkouts still run.

## Import and animation status

The supplied GLBs contain skinned meshes and skeletons, but inspection of all
four files found **zero embedded animations**. They therefore provide character
geometry/rigs only; they do not yet provide walk, run, attack, hit, dodge, or
death clips. Do not label animation integration complete until compatible
animation clips have been sourced/created, retargeted, and tested in Godot.

Use Godot 4.3's GLB importer. Keep the model files and their imported resources
inside this folder. Confirm model scale, forward axis, skeleton naming, material
appearance, and Android performance in an actual runtime test before release.

## License

The uploaded Standard kit includes `License_Standard.txt`. Its accompanying
Quaternius Asset License permits personal and commercial use and modification
of assets in products, without attribution, but prohibits redistributing the
assets as standalone assets or asset packs. The assets remain Quaternius'
intellectual property. Keep the license with the project and do not sell or
publish the raw GLBs separately from the completed game.

Source: https://quaternius.com
