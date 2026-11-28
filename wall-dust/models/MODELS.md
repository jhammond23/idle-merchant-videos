# MY FISTS TURNED THE KING'S WALL TO DUST: model kit

File: `wall-models.blend` (Blender 5.3, Cycles, nothing linked, no image textures, no Python drivers). Backups: `glb/<collection>.glb`.
Units: **1 m = 3.3 BU**. Front of every asset is **-Y**, up is +Z. All scales 1, rotations 0, origin at the base centre unless stated.
**Append:** by script with `src/wd_helpers.py` (`import wd_helpers as wd`; it reads `poses.json` from the folder above it, or pass `poses_json=`):
`c = wd.append(blend, 'WD_WarBoar')`, `wd.find(c, 'WD_WarBoar_Rig')`, `wd.place(c, (x, y, z), rz=degrees)` moves a whole kit.

| Collection | What | Size (BU) | Origin |
|---|---|---|---|
| `WD_WarBoar` | armoured war boar, rigged, 7 poses, `armor_crack`, smoke, snore | shoulder 19, hump 20.8, mane 23.4; body 15 wide, 18.8 across the spear tips; 61.5 long with the spears (body 41) | ground, under the belly |
| `WD_KingsWall` | the wall of hauled stone, crumbles on one dial | 66 long (X) x 4.4 deep x 16.8 tall (loose top blocks to 18.7) | ground, centre of the wall |
| `WD_HaulStones` | three loose stones to carry | A 1.5 x 1.05 x 1.0, B 2.1 x 1.4 x 1.3, C 1.15 cube | each on the ground |
| `WD_StoneFists` | stone fist + forearm shells for the Hero kid, `stone` 0..1 | fist 1.2 x 1.4 x 0.64, sleeve to the elbow | shoulder pivot (the cast's arm empty) |
| `WD_PunchDust` | punch burst, 3 sizes | A 3, B 4.6, C 8.4 across | its centre |
| `WD_IronGate` | iron double gate in a stone gatehouse arch, `open` 0..1, lock bar, pen | 34 wide x 37 tall x 9 deep (+ pen 30 deep); opening 21 wide, 17 to the spring, 27.5 at the crown | ground, centre of the opening |
| `WD_StoneTablet` | the king's carved stone: a building block from inside the wall, crown crest + a big carved 1, glint | 1.6 wide x 0.6 deep x 1.0 tall | ground, centre |
| `WD_KingsScale` | the weighing scale, needle `reading` 0..1 | 8 x 7 base, 16.8 tall; dial 6 across, centre at z 11.3 | ground, centre |
| `WD_KingsScale_Broken` | the same, broken: snapped needle, cracked dial, spring | same | same |

Previews (Cycles, Hero kid 4.16 BU for scale): `lineup.png`, `boar-poses.png`, `wall-crumble.png`, `gate.png`, `fists.png`, `tablet.png`, `scale.png` (single frames: `_pv_*.png`).
Kid-safe: the boar has no fangs (its "tusks" are iron spears strapped to its cheeks), small amber eyes, closed mouth, nothing red on it; it ends asleep with Z Z Z.

## WD_WarBoar
Dark brown blocky boar, pink snout disc, dark bristle mane, short curly tail, cloven hooves. Blue-grey iron plates with gold rims and steel rivets (snout plate, brow, forehead, collar, shoulders, three back plates, hips, rump, front greaves). Two straight iron spears with leaf blades.
- `WD_WarBoar_Rig` (armature; custom property **`armor_crack`** 0..1), `WD_WarBoar_Body` (rigid chunks, one bone each; follows `armor_crack`).
- **Bones:** `WD_Root` > `WD_Body` > `WD_Hips` > `WD_Tail`, `WD_RearUpperL/R` > `WD_RearLowerL/R` > `WD_RearHoofL/R`; `WD_Body` > `WD_Chest` > `WD_Neck` > `WD_Head`, `WD_FrontUpperL/R` > `WD_FrontLowerL/R` > `WD_FrontHoofL/R`. L = +X (its own left).
- **Poses:** one-frame Actions `WD_BOAR_<name>` on muted NLA tracks, also in `poses.json` > `boar.poses`. **`wd.boar_pose(coll, 'CHARGE', frame=None)`** sets the pose AND the matching eyes / smoke / snore (`dress=False` for the pose only; `wd.apply_pose(rig, name)` is the bare version). Absolute poses: key with constant interpolation.

| Pose | What it shows | Dressed with | Snout tip (x, y, z) |
|---|---|---|---|
| `STAND` | standing square | open eyes, smoke | (0, -28.2, 8.8) |
| `HEAD_DOWN` | head low, spears levelled at the kids, one front hoof pawing | open eyes, smoke | (0, -28.5, 3.9) |
| `CHARGE` | gallop, head down, all hooves off the ground | open eyes, smoke | (0, -26.5, 4.3) |
| `ON_BACK` | flipped belly-up, legs in the air (mane sunk 1.9 into the ground on purpose so the back plates lie flat) | shocked eyes | (-3.7, -27.6, 15.0) |
| `GETTING_UP` | haunches down, front legs propped, head tilted | open eyes | (-1.2, -24.8, 10.1) |
| `FLUNG` | mid-air tumble; lowest point 9 BU up, reaches 55; the rig origin stays on the ground | shocked eyes | (21.8, -13.4, 23.5) |
| `ASLEEP_IN_RUBBLE` | flat on its belly, legs sprawled, chin down | closed eyes, snore puffs, Z Z Z | (4.6, -27.1, 4.1) |

  Spear tips reach y -41 in STAND: stand the kid at y -42 or further, or between the spears at about y -31 for the punch on the snout.
- **`wd.boar_crack(coll, v, frame, chips=False)`**: cracks "like ice" spread over the IRON only, from the snout back: 0 none, 0.3 snout and face, 0.6 to the shoulders, 1 every plate. Thin ice-blue lines, slightly glowing; the hide never cracks. `chips=True` shows `WD_WarBoar_ArmorChips` (loose chips round the snout, built for the head position of STAND; use on the hit frame).
- Eyes: `wd.boar_eyes(coll, 'Open' | 'Closed' | 'Shocked')` (`WD_WarBoar_Eyes_*`, bone-parented).
- Smoke: `wd.boar_smoke(coll, on, variant='A' | 'B')`: `WD_WarBoar_Smoke` (5 soft see-through puffs per nostril, growing and fading as they drift up and back; shown by default) and `_Smoke_B` (6 puffs, snorting harder). They follow the head; `density` 0..1 on each fades it.
- Snore: `wd.boar_snore(coll, on, zzz=True, face=camera)`: `WD_WarBoar_Snore` (puffs at the nose) and `WD_WarBoar_SnoreZ` (three white Z, plain meshes; the helper puts them 9 BU over the snout and, with `face=`, turns them to the camera so they are never seen from behind).
- **Sockets** (empties on bones; per-pose positions in `poses.json` > `boar.sockets`): `WD_WarBoar_Socket_Snout` (the punch point), `_Eyes`, `_Back`, `_TuskTipL`, `_TuskTipR`.
- Materials: `WD_Mat_BoarHide`, `_BoarSnout`, `_BoarBelly`, `_BoarIron` and `_BoarIronRim` (both read Object attribute `armor_crack`), `_BoarSteel`, `_BoarHoof`, `_BoarBristle`, `_BoarLeather`, `_BoarEye` (amber, emission 1.6), `_BoarEyeWhite`, `_BoarDark`, `_BoarGlint`, `_BoarSmoke`, `_BoarSnore`, `_BoarSnoreZ`, `_BoarSnoreZEdge`, `_BoarChip`.

## WD_KingsWall, WD_HaulStones
Eight courses of big rough blocks (3.5-5.3 wide, 2.1 tall) in running bond, an unfinished ninth course on top. The yard side (where the kid punches) is -Y.
- `WD_KingsWall` (root: the two wings that always stay standing; properties `crack`, `crumble`), **51 loose blocks** `WD_KingsWall_Block_000..050` (separate objects, origin at their own centre; the middle 18 BU at the foot widening to 36 at the top), `WD_KingsWall_Rubble` (hidden: gravel heaps, broken chunks, a pale dusty road strip), `WD_KingsWall_Dust_Burst` / `_Dust_Big` / `_Dust_Low` (hidden; soft puff clouds, `density` 0..1 each).
- **One dial: `wd.set_crumble(coll, t, frame=None)`**, or by name **`wd.wall_state(coll, 'INTACT' | 'CRACKED' | 'COLLAPSING' | 'RUBBLE')`** (= 0, 0.3, 0.62, 1):
  - 0.05-0.30: dark cracks spread from the punch point and the middle blocks shake loose; the Burst puff shows from 0.28.
  - 0.35-0.95: the middle blocks tumble out (lower ones first) toward two heaps; the big cloud covers the gap; rubble shows from 0.7.
  - 1.0: two heaps (to 5.6 high) either side of a **clear road 13 BU wide** straight through; the wings stand with stepped broken ends; a little dust hangs (`_Dust_Low`).
  - It moves and turns the block objects (their rest and landing spots are stored on each block as `p0`, `p1`, `r1`, `delay`), so block rotations are only 0 while the wall is whole. With `frame=` everything is keyed.
  - `wd.wall_dust(coll, None | 'Burst' | 'Big' | 'Low', density)` overrides the dust after it (e.g. no dust for the clean road shot).
- Empties: `WD_KingsWall_Socket_Impact` (0, -2.2, 3.2), `WD_KingsWall_Mark_Kid` (0, -5.2, 0), `WD_KingsWall_Socket_Tablet` (8.6, -6.4, 1.15: the front of the right heap), `WD_KingsWall_Mark_BoarAsleep` (-17.5, -13, 0).
- The tablet: **`wd.tablet_in_rubble(tablet_coll, wall_coll)`** stands `WD_StoneTablet` half-buried at the tablet socket, leaning back, carved face to the yard.
- Fitting the courtyard (measured in `castle_courtyard.blend`): open yard about x -35..+30 (stable to kitchen house), y -31 (gatehouse) to 0 (keep stair). The wall is 66 long so its ends run into the buildings / curtain wall on purpose: across the yard as `wd.place(c, (-2.5, y, 0))`, or along a side with `rz=90` / `-90` (front then faces +X / -X). The curtain walls are 23 high, this wall 17.
- `WD_HaulStones`: `WD_HaulStone_A` (kid size), `_B` (big: the sister's, the king's), `_C` (cube). Origin at the base centre; parent one to a pair of hands.
- Materials: `WD_Mat_WallStone` (reads Object attribute `crack`), `_WallRubble`, `_WallRoadDust`, `_WallDust` (reads `density`), `_HaulStone`.

## WD_StoneFists, WD_PunchDust
- `WD_StoneFist_L` / `_R`: a big chiselled grey fist block (four knuckle blocks on the leading edge, finger grooves, a thumb block) and a two-ring forearm sleeve up to the elbow. Built on the measured Cast v2 **Hero kid** arm (0.80 x 0.80, shoulder pivot +0.16, hand -1.06 to -1.46); the fist is 1.2 across, so it wraps the hand with room. `_L` follows the Cast v2 name (`L` is the -X arm).
- **`wd.fists_on(fists_coll, hero_coll, stone=1.0, frame=None)`** parents both to `heroarmL/R` (they follow the arm empties; the cast arm stays visible above the elbow) and sets **`stone`**: 0 = bare skin (shell invisible), 0.5 = the fists are stone, 1 = fists and forearms. The stone creeps up from the knuckles with a wobbly edge. No glow anywhere. Call again with another value and frame to key it (lines 3 and 14: 0 > 1).
- Append once per character. For the scaled-up sister or other kids it fits any arm about 0.8 square.
- `WD_PunchDust` (root empty, `density` 0..1) with `_Shape_A/B/C` (soft puff ring) and `_Chips_A/B/C` (flying stone chips). **`wd.punch_dust(dust_coll, at, 'A' | 'B' | 'C', toward=None)`**: A for the snout, B medium, C for the wall. `wd.fist_point(fist)` gives the knuckle position. The ring lies in the XZ plane (punch along +Y); `toward=` turns it.
- Materials: `WD_Mat_FistStone` (reads `stone` and the mesh attribute `creep`), `_PunchDust`, `_PunchChip`.

## WD_IronGate
A square gatehouse of big blocks with a round arch, keystone, battlements; two dark iron doors (planks, three bands with rivets, barrel hinges, a barred window each, gold ring handles).
- `WD_IronGate` (root: the stone; property **`open`**), `WD_IronGate_Door_L` / `_R` (origin on their hinges at x -10.5 / +10.5, y -1.2; they follow `open`, so their Z rotation is not 0 once open), `WD_IronGate_Dark` (black sheet behind the doors), `WD_IronGate_Pen` (a plain stone shed about 31 wide x 30 deep x 30 tall behind, black inside), `WD_IronGate_LockBar` (hidden: iron bar across both doors + gold padlock).
- **`wd.gate_open(coll, v, frame=None, lock=None)`**: 0 shut, 1 = both doors swung 92 degrees out toward the yard, lying along the passage walls and sticking about 7 BU out of the front. `lock=True` shows the bar and padlock (only at 0): line 18.
- `wd.gate_pen(coll, False)` hides the pen when the gate stands against a wall or building.
- The boar fits: opening 21 wide (boar 18.8 across the spear tips), 24 clear at x 7.5. The boar is longer than the pen: keep it hidden until the doors open, then start it at about y -6 (see `gate.png`). `WD_IronGate_Mark_BoarOut` (0, -24, 0).
- Materials: `WD_Mat_GateStone`, `_GateStoneDark`, `_GateIron`, `_GateIronBand`, `_GateRivet`, `_GateBrass`, `_GateDark`.

## WD_StoneTablet
`WD_StoneTablet`: a rectangular building stone, the same warm stone family as the wall, as if pulled out of it (not a slab standing up: it lies like a wall block). Square corners with seven chips knocked off, pale dust on everything that faces up. Really carved into its -Y face (cut into the mesh, dark inside): the king's crown crest at the top and a big **1** (0.55 tall) under it. `WD_StoneTablet_Studs`: three gold dots on the crown points and a few crumbs of grit lying on top.
- The carving is on the -Y face only and reads correctly from the front. Never give it a negative scale and never show the back as the front.
- `WD_StoneTablet_Glint` (hidden): a small white-gold four-point star at the top right corner of the face. `wd.tablet_glint(coll, True, at=None)`. For line 26 show it alone over the rubble; it is emissive (strength 5).
- In the rubble: `wd.tablet_in_rubble(tablet_coll, wall_coll)` (part-buried at the wall's tablet socket, tipped back 22 degrees, face to the yard).
- Close-up: 50 mm about 4.5 BU away (see `tablet.png`). It is 1.6 wide: a kid holds it in both arms, or two kids lift it by the ends (line 30).
- Materials: `WD_Mat_TabletStone`, `_TabletCarved`, `_TabletGold`, `_TabletGlint`.

## WD_KingsScale, WD_KingsScale_Broken
Two stone steps, a brass weighing plate with two worn foot marks (top at z 1.59, centre (0, -0.7): stand the kid there), a stone pillar with brass bands, a big brass dial drum with a cream face, black ticks and the numbers **0 1 2 3 10 100 500 999** reading left to right over the top, a red needle, a small crown on top.
- `WD_KingsScale` (root; property **`reading`**) and `WD_KingsScale_Needle` (origin on the hub; follows `reading`, so its Y rotation is never 0). **`wd.scale_reading(coll, v)`**: marks sit at k/7, so "a two" = 2/7 = 0.286, 3 = 0.43, nine hundred is about 0.97.
- `WD_KingsScale_Broken`: the dial face cracked into shards with one missing (dark inside), a spring boinging out of the hole, the needle snapped to a stub (`_Needle`, pinned past the 999), the broken half and two cogs lying on the plate (`_Bits`). A separate collection: append the one you need.
- Materials: `WD_Mat_ScaleStone`, `_ScaleBrass`, `_ScaleBrassDark`, `_ScaleFace`, `_ScaleInk`, `_ScaleNeedle`, `_ScaleDark`, `_ScaleSteel`.

## Notes and limits
- No Python drivers: properties reach children through SUM drivers with generator modifiers; materials read them with Attribute nodes (Object). `wd.set_crumble`, `wd.boar_pose` and the other helpers are plain Python you run while building a shot.
- Dust, smoke and snore puffs are see-through shells: the helpers raise `cycles.transparent_max_bounces` to 24. Keep the camera outside the clouds.
- The .glb files carry every state at once (all eyes, both smokes, dust, rubble, lock bar) with everything shown: hide what you do not want. Cracks, the stone creep, dust opacity and the drivers are shader / driver work and are not in the .glb; the boar's 7 poses are (as NLA animations).
- Poppins Bold cut the 1, the dial numbers and the Z; they are plain meshes now, no font is in the file.
- Cracks (armour, wall) are procedural shader lines, not broken geometry; the wall also moves real blocks. `WD_WarBoar_ArmorChips` only fits the STAND head position.
- `ON_BACK` and `ASLEEP_IN_RUBBLE` are grounded on flat ground; in the rubble, sink or lift the rig to taste. The boar's spears pass through the ground a little in `ASLEEP_IN_RUBBLE` and `HEAD_DOWN`.
- 108,964 vertices in all. Rebuild: `python3 -I src/build.py`, then `python3 -I src/wd_export.py`, `python3 -I src/wd_check.py`; previews `SHOT=<boar|crack|wall|fists|gate|tablet|scale|lineup> python3 -I src/wd_previews.py`.
