# MY FISTS TURNED THE KING'S WALL TO DUST: model kit brief (Claude's model builder)

Build the big and important 3D models for this film first, so the video builder never spends its time modelling.
- Work fully in this cloud container.
- Don't touch Jake's PC, Metricool, social accounts, git or any paid generation service. Use procedural geometry and shaders only; the CC0 textures in /tmp/claude-0/backlot/textures_1k are fine.

## The story (final script): /tmp/claude-0/tv/wall/final.txt
In this town every kid steps on the king's scale at ten. High numbers become knights; under three, you haul stone for the king's wall. The narrator's number broke the scale, and his fists turn to stone when he squeezes them. His twin sister got a two.

The king locks the low-number kids in the gate yard and lets out his war boar, as tall as a house, in iron armor with iron spear tusks and smoke from its nose. The kid punches its snout, its armor cracks like ice, and it skids onto its back. The king locks the gate, so the kid punches the wall the kids built; it crumbles into dust and opens a road out. He flings the boar into the rubble, where it snores. In the rubble is a hidden stone tablet with the king's own number from age ten: ONE.

Kid-safe: nobody is hurt.

## Look and units
- **Style:** Jake picked Torchlit Blocktale (/home/claude/styles/gneef-style/STYLE.md: palette, textures, chunky blocky shapes), in DAYLIGHT. Chunky, Roblox-like blocky shapes, soft bevels, readable silhouettes, textured (not flat) materials.
- **Units:** 1 m = 3.3 BU.
  - Front of every asset = -Y, up = +Z.
  - All scales 1, rotations 0, origin at the base centre unless stated.
- **Cast for scale:** Cast v2 (/tmp/claude-0/cast2/pkg/cast-v2.blend): Hero kid 4.16 BU, Little sister 3.37 (scaled up to about 4 BU as his twin).
- **Blender:**
  - bpy 5.3 (`python3 -I script.py`). Cycles only.
  - Export a .glb per collection.
  - Keep everything procedural or packed, with no Python drivers.
- **Format reference:** the Lightning kit /tmp/claude-0/tv/lightning/models/ (MODELS.md, src/ with helpers, glb/, poses.json). Same structure, prefix `WD_`.
- **Shared machine:** 2 cores and 8 GB, shared with another video build.
  - One Blender process at a time, under `nice -n 19`, under ~1.5 GB.
  - Check `free -m` before each render and wait if available memory is under 2.5 GB.
  - Never kill another process.
  - Keep your folder under ~400 MB and delete your own scratch renders.

## Models (in priority order)
1. **`WD_WarBoar` (Huge).** A blocky war boar about 18-20 BU at the shoulder ("as tall as a house").
   - Iron armor plates with rivets, and two long iron spear tusks.
   - Smoke puff meshes at the nostrils, switchable.
   - Kid-safe: fierce brows and small dark or amber eyes, never red; no blood.
   - An `armor_crack` 0..1 property shows cracks spreading across the armor "like ice".
   - Rigged, with poses as Actions on muted NLA tracks: STAND, HEAD_DOWN (aiming at the kids), CHARGE, ON_BACK (skidding, legs up), GETTING_UP, FLUNG (mid-air), ASLEEP_IN_RUBBLE (lying, eyes closed, with a snore-puff object).
2. **`WD_KingsWall` (Huge).** A long, tall wall of hauled stone blocks (about 15-18 BU high, 60+ BU long) for one side of the castle courtyard (check /tmp/claude-0/backlot/castle_courtyard/ for size and placement).
   - Built so it can crumble. It needs a `crumble` 0..1 property or states INTACT / CRACKED / COLLAPSING / RUBBLE: a cracked version, blocks falling (separate objects), a rubble pile with a gap or road through it, and a big dust-cloud mesh.
   - The hidden stone tablet sits inside it (see 5).
3. **`WD_IronGate` (Big).** A massive iron gate in a stone gatehouse arch, with big hinges and bars. Two doors with an `open` 0..1 property, and a dark interior behind.
4. **`WD_StoneFists` (Hero prop).** Blocky grey stone fist shells that fit the Hero kid's hands and forearms (measure them in the cast file).
   - A `stone` 0..1 property for the change from skin to stone.
   - A crack-glow-free rocky look, plus a small dust-burst object for punches.
5. **`WD_StoneTablet` (Hero prop).** A carved stone tablet, about 1.5 BU tall, with the king's crest and a big carved number **1**. It must be readable in a close-up and never mirrored. Add a glint (a small star sprite) for "something glittered".
6. **`WD_KingsScale` (Big).** The town's big brass-and-stone weighing scale that every ten-year-old steps on, with a platform and a big dial with a needle. Include a BROKEN version: a snapped needle and a cracked dial, from the first video.

## Deliver
- **/tmp/claude-0/tv/wall/models/:**
  - `wall-models.blend` (compressed, packed)
  - `glb/`
  - `poses.json`
  - `src/` (rebuildable, with helpers like the Lightning kit's `la_helpers.py`)
  - `MODELS.md`
- **Preview renders:**
  - `lineup.png`: everything next to the Hero kid for scale
  - `boar-poses.png`
  - `wall-crumble.png`: the stages
  - `gate.png`
  - `fists.png`: on the Hero kid, stone 0 / 0.5 / 1
  - `tablet.png`: a close-up
  - `scale.png`: whole and broken
- **Check yourself before finishing:**
  - scale is true against the cast
  - nothing floating or intersecting
  - no mirrored text
  - glb files open
  - MODELS.md matches the file
- Write `STATUS.md` lines as stages land ("STAGE 1 READY <time>: boar + wall + fists").
- **Final message:** what you built, the file paths, and anything you could not do.
