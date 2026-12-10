# THE LAST CASTLE DAY 3. Shot plan (12-10) "THE BONE GIANT KNELT TO A SNAIL"

Script: writers/day3.txt (approved 09:50, line 18 = "Then the old tower, the one whose door opened by itself, cracked open like an egg."). Notes: writers/NOTES.md.
**ESTIMATED timing: 3.4 words/s, about 273 words with typical fills + beat pauses = about 86.5 s.** The real voice comes tonight: retime by editing only `t0, t1` in `mk(key, t0, t1, ...)`; every shot function runs on LOCAL seconds, so nothing else changes. Cut each shot one frame early (the last frame of every cut is bad).
Same world as Day 2: wall ring r 42.3, gate gap at angle 0 (+Z), Bone Giant (Meshy, 30x, 57 studs, chin bar removed, SurfaceAppearance (255,236,205)), Pebble now = Astra's PebbleCannon rig (replaces the old Pebble creature).
Geometry: Pebble's post on the wall top at angle 30; the giant stands on the same radial at r 60 (knee Right aligned to Pebble's line); wall top = 2 + 1.18 x ceil(stones/76) (default 1500 stones, top y 25.3; set `ReplicatedStorage:SetAttribute("E3_WALLN", 836 + SHARES)` before staging). Bakery at angle 47, r 29. Old tower on the west side (door at CX-22.9, -16.3).
Light: DAWN = Day 2 "sunset" preset (verify it reads pink-gold, clouds light); NIGHT = "storm" with Clouds 0 (shots 8-10 only).

Line times (estimated): L0 0-4.5 | L1 4.5-8.6 | L2 8.6-13.5 | L3-4 13.5-21 | COMMENT BUILD 21-31 | L5 31-37 | L6 37-40 | L7 40-42 | L8 42-47 | L9 47-50 | L10 50-51 | L11 51-57 | L12 57-62 | L13 62-67 | L14-15 67-75 | L16 75-80 | L17 80-84 | L18 84-86.5

HUD (post, full.py hud_panel, left stack; never over faces or name plates): counters are NOT on the whole video. All three show 0-1.5 s on frame 0, then each pops on only for its line and pops off about 2 s later.
Icons (post, icons.py, burst from the right edge at the height of Instagram's buttons, landing on the thing they become): SHARE x4, SAVE x3, FOLLOW x3, COMMENT x1. Nothing on screen over the power shots: 31-37 (bakery), 37-42 (knee), 47-51 (face to face), 62-67 (dragon), 84-86.5.
Title band on frame 0: DAY 3 / THE BONE GIANT KNELT TO A SNAIL (0-1.5 s). Caption (share moment): "The wall never reached its chin. So Pebble brought the chin to the wall." at 42-47.
Music: tense from 0; playful under the comment build; heavy on the bakery; hit on the knee; SILENCE at face to face (47-50); big hit on the shot; cheer 55.5-57; hush and low rise from 57; dragon sting at 62; near silence at 84.

| # | Key | Time (est) | Line | Picture | Camera | HUD / icons | Studio notes |
|---|---|---|---|---|---|---|---|
| 1 | 301 | 0.0-2.6 | A giant skeleton just reached the last castle, | FRAME 0. Over Pebble's shell: the bronze cannon aimed up, fuse sparking, the Bone Giant's skull bending down over the wall, one huge hand slamming the battlements (stones jump, dust). Warm pink-gold sky | Over-the-shell, low, slow push; shake on the slam | Title band; WALL, BREAD, SURVIVORS up for 1.5 s then pop off | giant SLAM pose + snapTo RightHand to the wall; rig.aim(74) |
| 2 | 302 | 2.6-4.5 | and our only cannon is on a snail. | Snap cut: Pebble's tiny face, rearing back, looking up, a gulp | Extreme close, low front | none | rig tilted 24 deg back, ScaleTo pulse for the gulp |
| 3 | 303 | 4.5-5.8 | Every follow is a survivor, | A survivor runs in the gate, +1; the giant's legs in the back | Low inside the gate, slight push | FOLLOW icon from the right, lands on the survivor; SURVIVORS pops on | H.gate, M.walk |
| 4 | 304 | 5.8-7.1 | every share is a stone, | A glowing stone slams onto the wall top, dust, +1 STONE; giant's leg behind | Low, snap in | SHARE icon lands on the stone; WALL pops on | |
| 5 | 305 | 7.1-8.6 | and every save is bread. | A loaf drops into a crate; giant's legs far behind | Low close, push | SAVE icon lands on the loaf; BREAD pops on | |
| 6 | 306 | 8.6-11.0 | Yesterday, you sent [SHARES] shares, so the wall climbed from the giant's knees toward its chin. | Stones fly up the wall, past the kneecap; a glowing line climbs the giant's leg to the real height | Low outside beside the leg, along the wall | SHARE icon; WALL counter races 836 -> total, pops off by 12 | wall height = REAL total |
| 7 | 307 | 11.0-13.5 | (same line) | Tilt up from the wall top, up the whole giant to the chin far above | Ground level inside the castle, tilt up | none (counter gone) | |
| 8 | 308 | 13.5-15.5 | You saved [SAVES] loaves. That bread kept [FOLLOWS] new survivors awake | NIGHT. A chain of survivors on the wall stairs passes cannonballs hand to hand | Wide from the foot of the stairs | SAVE icon + BREAD counter | |
| 9 | 309 | 15.5-18.0 | all night, carrying cannonballs | Close: ball in hand, loaf in mouth, chewing | Low side-on push | FOLLOW icon + SURVIVORS counter | |
| 10 | 310 | 18.0-21.0 | to Pebble, our snail. | Pebble at the top with the cannon, a stack of balls beside him, eating a loaf himself | 3/4 front, low | counters off | |
| 11 | 311 | 21.0-24.5 | [COMMENT BUILD] Yesterday's most liked comment asked for [THE BUILD]. | The comment as a carved plaque with its like count | Push in | like count on plaque (in-world) | FILL TONIGHT: E3_COMMENT, E3_LIKES |
| 12 | 312 | 24.5-27.5 | So we built it, and [NAME], your name is on it. | The build revealed with the name plate rising; "BUILT FROM A COMMENT" | Slow orbit-in | Name plate in-world; COMMENT icon optional | FILL TONIGHT: E3_NAME |
| 13 | 313 | 27.5-31.0 | [what the build does and why it is not enough] | ONE shot of the build working on the giant. STUB until the build is chosen | TBD | none | RESERVED, about 3.5 s |
| 14 | 314 | 31.0-34.0 | But the wall was still too short, and the Bone Giant lifted the roof off our bakery | The giant's hand comes over the wall, two fingers under the bakery roof, lifts it like a lid; dust | Low inside, looking up at the hand | none | roof model lifts with a tilt |
| 15 | 315 | 34.0-36.4 | like a lid. | From inside the bakery looking straight up: the roof tilts away, open sky, loaves on the shelf | Inside, up | none | |
| 16 | 316 | 36.4-37.6 | (beat) | Pebble's eyes go wide: it is his bakery | Extreme close, 3/4 from above | none | |
| 17 | 317 | 37.6-40.0 | Pebble could not reach its chin, so he aimed at its knee. | Side profile on the wall top: the chin tiny and far, the barrel tilts down to the knee right in front of him | Profile, wide, slight push | none | rig.aim up -> knee |
| 18 | 318 | 40.0-42.0 | The kneecap popped off like a bottle cap. | Shot (slow-mo x0.5), ball lands, the kneecap spins away, the leg wobbles; POP tag | Low beside the knee | none (POP is the one big word) | Impact at about 0.55 s; shake |
| 19 | 319 | 42.0-45.0 | The giant dropped to its knees, and its chin landed on the wall you built. | Side-on wide: the giant falls forward onto its knees, the chin thuds on the wall top, the wall holds, every stone flashes gold | Side-on wide, slow drift | SHARE icons burst from the right INTO the stones on "the wall you built"; caption line (share moment) | the kneel solver lands the chin on the real wall top |
| 20 | 320 | 45.0-47.0 | (same line) | The chin resting on the stones above the wall top, gold wave running along the wall | Low from inside, looking up | none | |
| 21 | 321 | 47.0-50.0 | Now the giant was face to face with a snail. | Profile two-shot: huge skull left, tiny snail right, cannon between them. MUSIC STOPS. Hold | Locked profile, tiny push | none | |
| 22 | 322 | 50.0-51.0 | Pebble fired once. | Extreme close on the fuse, sliding down the barrel; the muzzle flash holds at the mid-fire pose | ECU along the barrel | none | seek(0.084) |
| 23 | 323 | 51.0-55.5 | The skull flew off, and the other bones fell like a dropped box of blocks. | ONE shot: the ball lands, the skull pops up and away, the bones collapse into a clattering pile outside the wall, dust | Wall top beside Pebble, tracks the skull up and away | none | skull = proxy parts, bones = 56 chunks |
| 24 | 324 | 55.5-57.0 | (1.5 s with no narration) | The crowd cheers; Pebble blows the smoke off the cannon | Inside, low, crowd in front | SURVIVORS counter pops (cheering) | |
| 25 | 325 | 57.0-59.5 | Then the old tower, the one whose door opened by itself, | The cheer cuts off. Cyan cracks run up the tower from the open door | Low, slow push, rising shake | none | |
| 26 | 326 | 59.5-62.0 | cracked open like an egg. | The shell falls away in pieces like eggshell, cyan light inside | Base looking up, tilt | none | tower parts fly off |
| 27 | 327 | 62.0-64.5 | A dragon made of bones climbed out, | The Bone Dragon claws over the rim, the head rises, mist | Low from the courtyard | none | BoneDragon slot |
| 28 | 328 | 64.5-67.0 | with wings wider than our castle. | The wings spread; the shadow slides over the whole castle | Wide from the wall top | none | |
| 29 | 329 | 67.0-71.0 | A wall cannot stop something that flies, so we need a stone roof. | Straight down: a ghost outline of a stone roof, stones dropping in, the dragon's shadow crossing | Top-down, slow turn | SHARE icon; WALL total / [SHARE GOAL] bar | |
| 30 | 330 | 71.0-75.0 | That takes [SHARE GOAL] shares and [BREAD GOAL] loaves. | Low dolly along the bread crates, ghost roof beams above, a shadow sweeping over the lens | Low dolly | SAVE icon; BREAD total / [BREAD GOAL] bar | |
| 31 | 331 | 75.0-80.0 | Follow to become a survivor, and you'll be under that roof before the dragon lands. | The gate opens for one more survivor running in under the dragon's shadow | Low at the gate | FOLLOW icon; +1 SURVIVOR | |
| 32 | 332 | 80.0-84.0 | Most liked comment gets built tomorrow, with your name on it. | A blank brass plate "YOUR NAME HERE" on a pile of new stones | Slow push, low | COMMENT icon from the right | |
| 33 | 333 | 84.0-86.5 | And the dragon is looking straight at Pebble. | The dragon's skull turns; its cyan eye fills the frame with Pebble reflected in it; he sinks into his shell. Cut to black | ECU on the eye, push | none | |

Every cut is a different place or angle; the two shots that share a place (301/302, 317/318) differ in side, height and lens.
**[COMMENT BUILD] block = 311-313, 21.0-31.0 s (about 10 s).** Fill: `RS:SetAttribute("E3_COMMENT", "...")`, `E3_LIKES`, `E3_NAME`, then replace 313's body with the real build.
**Goal-met swap (wall >= 2,000):** drop 314-318, keep 319-323 with the giant bending to look over the wall (no knee shot).
