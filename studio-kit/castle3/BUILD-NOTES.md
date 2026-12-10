# THE LAST CASTLE DAY 3: BUILD NOTES (12-10, offline build; NO Studio, NO computer-use touched)

## What is ready
- SHOT-PLAN.md: 33 shots (keys 301-333), about 86.5 s estimated (275 words at 3.4 w/s + beats). HUD and icon marks per shot. [COMMENT BUILD] = keys 311-313, 21-31 s.
- studio/CastleStage3.luau (ServerStorage): wall of E3_WALLN stones (default 1500, true height), torches, stairs, own Bakery3 with a liftable BakeryRoof (world Bakery parked to ServerStorage.E3_Parked), giant prep (chin bar off, SurfaceAppearance 255,236,205), BoneDragon stand-in (about 230 parts: ivory vertebrae/ribs, cyan eyes and core, tattered dark wing membranes, cold blue mist), ghost roof, all props. Uses a Meshy workspace.BoneDragon automatically if one exists.
- studio/E3Common.luau (ReplicatedStorage): Bone Giant bone poses (STAND, SLAM, REACH, KNEEL, COLLAPSE), chin/knee/hand solvers, proxy skull, 56 falling bone chunks (closed-form ballistics), dragon pose, tower egg-crack, PebbleCannon getter.
- studio/ShotLib_E1.luau (301-318) and ShotLib_E2.luau (319-333). All animation is a pure function of local seconds (seek-safe, retime by t0/t1 only).
- pebble/PebbleCannon.luau (Astra, unchanged): the shots only use new/aim/fire/seek, Impact is not needed (impact is derived from shot.impactTime).
- giant/GiantPatch3.luau: optional one-time edit-mode patch (stage also does it).
- Nothing was run: no Luau runtime here, only a block/paren balance check. Expect small typos on first load.

## Kit install (when Studio is free; Client datamodel for stage/run)
1. Park the lev4 libs: rename every `Lev4*` / lev4 ShotLib and stage module with a `Lev4_` prefix (do not delete).
2. Install the castle kit (CastleStage, CastleHelp, ...) and studio-kit/castle2 (CastleStage2, ShotLib_D1/D2: CastleStage3 requires CastleStage2).
3. Install studio-kit/castle3: CastleStage3 -> ServerStorage; E3Common, ShotLib_E1, ShotLib_E2, PebbleCannon -> ReplicatedStorage (module names exactly these).
4. SeqCtl: StageModule "CastleStage3", libs ShotLib_E1 and ShotLib_E2. Run GiantPatch3 once (optional).
5. Set RS attributes: `E3_WALLN` = 836 + real shares; later `E3_COMMENT`, `E3_LIKES`, `E3_NAME`.
6. Client: Terrain.Decoration=false, QualityLevel Level21, Clouds 0 for 308-310; capture 3 shots or fewer at a time; drop the last frame of every cut.

## Risks, test in this order
1. **Giant bone axes (biggest).** KNEEL/SLAM/REACH/COLLAPSE angles in E3Common are signed guesses (spine forward = -X, thighs/arms forward = +X, shin fold = -X). Stage 319 at u=1 and flip signs per bone in the tables until it kneels. Check KNEEL_DROP (12) puts knees on the ground, and that the chin solver lands the chin on the wall top (needs the real wall height; at 2,000+ stones use the goal-met swap).
2. **Skull split.** The Meshy mesh is one skinned MeshPart: the real head is dropped into the chest (hideHead, 14 studs, auto-calibrated) and a PARTS skull flies off. It may not match the mesh; if it looks wrong, build a better proxy or hide the join with the dust burst (flash at the hit already covers about 3 frames). Chin offset (eye -9.5 down, 3 forward) is from the 30x rest pose.
3. **Hand snaps** (frame 0 slam, roof lift): snapTo moves the whole giant up to 16-18 studs to put RightHand on the target; confirm it does not clip the wall.
4. **Pebble scale** K.PEBS 1.6 and the knee line: the knee Pebble shoots (KNEE_SIDE "Right") must be on his side; the kneecap prop is a ball 3.6 studs in front of the knee bone.
5. **Light presets**: DAWN uses "sunset" (needs to read pink-gold, bright); NIGHT uses "storm".
6. Tower: egg-crack moves every BasePart of OldTower; verify the door name TowerDoor and that the parts restore (towerReset). The dragon spawns at the tower's bounding-box top.
7. Dragon stand-in wing joints (rigid inner/outer), membrane triangles are WedgeParts; a Meshy dragon replaces the whole group (pose by PivotTo only; wing flap then needs bones).
8. Perf: wall of 1500 stones + about 230 dragon parts + 56 chunks; capture at most 3 shots.
9. 322 fuse and muzzle positions are estimated from the barrel's bounding box.
