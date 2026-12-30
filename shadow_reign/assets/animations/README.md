# SHADOW REIGN — Animation Assets

ضع ملفات الأنيميشن هنا، مع الفصل حسب الشخصية ونوع الاستخدام.

## Structure

- `player/`: حركات Kael (Elf Male).
- `enemies/`: حركات الأعداء، ومنها Hollow Guard (Orc Male).
- `bosses/`: حركات الزعماء.

## Import notes

- Preferred format: `.glb` (Godot 4.3).
- Keep each downloaded pack's original license/readme alongside the source files.
- Do not rename skeleton bones or overwrite the character models in `../characters/`.
- Before runtime integration, verify skeleton compatibility and retarget animations where required.
- A folder may contain one GLB with multiple animation clips; do not split it unless the import workflow requires it.

See each subfolder README for the expected animation groups.
