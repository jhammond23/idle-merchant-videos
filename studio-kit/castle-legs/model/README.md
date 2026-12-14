# Castle-legs model kit: WalkingCastle, ChalkLegs, ChalkLion

Claude model builder, 12-13/14, for the film "I Drew Legs on the Castle". Three ModuleScripts:

| Module | What it is |
| --- | --- |
| `ChalkLegs` | Chalk-line renderer, the four-legged chalk walker, footfall FX (dust ring, pond footprint), `ChalkLegs.attach(building)` for any building. Required by the other two. |
| `WalkingCastle` | The hero: a storybook stone castle, ripped out of its hill, that stands up and walks on four chalk-drawn legs. |
| `ChalkLion` | A wagon-sized lion drawn in thick gold chalk strokes with a scribble mane. |

Everything is built from code plus the asset ids below (no unions, no meshes, no uploads). Every pose is a pure function of its controls, so shots can scrub, rewind and jump. All parts are anchored and moved with `workspace:BulkMoveTo`. Rigs rebuild themselves from the instances (`getRig`), so a model built on the server can be posed on the client, and clones work.

## Install

1. Fetch the three files from `claude-posting-media:studio-kit/castle-legs/model/` at the commit you were given (`ChalkLegs.luau`, `WalkingCastle.luau`, `ChalkLion.luau`) and make them ModuleScripts **side by side** in `ReplicatedStorage` (the castle and lion `require(script.Parent.ChalkLegs)`). In Edit with HttpService on:
   ```lua
   local HS = game:GetService("HttpService")
   for _, n in ipairs({"ChalkLegs", "WalkingCastle", "ChalkLion"}) do
     local s = HS:GetAsync("https://raw.githubusercontent.com/jhammond23/idle-merchant-videos/" .. SHA .. "/studio-kit/castle-legs/model/" .. n .. ".luau", true)
     local old = game.ReplicatedStorage:FindFirstChild(n); if old then old:Destroy() end
     local m = Instance.new("ModuleScript"); m.Name = n; m.Source = s; m.Parent = game.ReplicatedStorage
   end
   ```
   (HTTP install does not work in Play: stop, install in Edit, Play.)
2. `build()` calls `ChalkLegs.ensureVariants()`, which creates or updates the two MaterialVariants in `MaterialService` (`CL_Stone`, `CL_ChalkV`). Nothing else is needed in the film place.
3. Build on the server (stage) and pose on the client every frame, or build and pose in one place; both work.

## WalkingCastle

```lua
local WC = require(game.ReplicatedStorage.WalkingCastle)
local m = WC.build(1)                                  -- unparented Model; Root = ground centre, faces local -Z, right = +X
m:PivotTo(CFrame.new(x, groundY, z) * CFrame.Angles(0, yaw, 0)); m.Parent = workspace
WC.pose(m, {awake = 0, draw = 0, stand = 0})           -- an ordinary castle on the ground
WC.pose(m, {draw = u})                                 -- four short chalk lines appear on the tower bases
WC.pose(m, {stand = u, awake = u2, t = t})             -- it rises; wakes up
WC.pose(m, {walk = d, t = t})  ;  WC.fx(m, walkFn, t)  -- walks; footfall dust rings, flakes and pond prints
```

`pose(m, params)` updates only the controls you pass; the rest keep their last values (stored as model attributes `P_*`).

| Control | Range | Meaning |
| --- | --- | --- |
| `awake` | 0..1 (default 1) | 0 = ordinary castle: plain dark round windows, no pupils, brows tucked flush into the wall, gate shut. Eyes, brows, grin and bridge scale with it. |
| `draw` | 0..1 | Four short thin chalk lines appear on the corner-tower bases, one after another: front-left, front-right, back-right, back-left (each takes a quarter). |
| `stand` | 0..1 | The rise. The line swells into a leg, the leg grows from under the tower, the drawn line slides down into the leg. Cues in `WC.STAND_CUES` (fractions of the stand): `crack` .01 (ground shake starts), `liftOff` .06, `riseStart` .16, `top` .86, `settleThump` .905 (second shake), `done` 1. Built-in camera-free shake is on the body; add your own camera shake at those cues. |
| `walk` | studs | Distance walked along local -Z. Slow heavy lateral-sequence gait (one foot up at a time), stride 60 studs per full cycle (4 footfalls), lift 20. Feet never slide. Body bobs on every footfall, sags toward the lifted leg, tongue flaps. Suggested pace: 12 to 18 studs per second of story time. |
| `stop` | 0..1 | After a walk: each foot takes one small step back under its hip. Use before `sit`. |
| `sit` | 0..1 | Dog sit: front feet step in under the front edge, the rear sinks onto the torn earth, nose up 22 deg, back legs fold flat alongside as haunches, front legs straight (lengths cheat), plop at the end. |
| `tip` | 0..1 | Play-bow for the king's slide: front low, back high, front feet stretched forward. With `bridge = 1` the drawbridge rests on the ground as a short ramp. |
| `wobble` | 0..1 | Unsteady sway (uses `t`). |
| `wet` | `{a,b,c,d}` 0..1 per leg | Lower half thins and turns wet grey, drips run off the underside, drops fall, a milky puddle spreads; that corner sags. `WC.wetLeg(m, i, amount)` is the same thing. |
| `redraw` | `{a,b,c,d}` 0..1 per leg | The little sister's line: a bold core plus 8 messier, wider strokes drawn from the top down (about twice the leg's width). `WC.redrawLeg(m, i, amount)`. |
| `eyes` | 0..1 | Window glow (also scaled by `awake`). |
| `blink` | 0..1 | 1 = shut. `WC.autoBlink(t, seed)` gives a natural track. |
| `lookX`, `lookY` | -1..1 | Pupil aim; or `look = Vector3` (world point; `false` clears). |
| `mood` | string | `happy`, `worried`, `proud`, `surprised`, `sleepy`, `puppy`; or set `brow` (-1..1 lift) and `browTilt` (-1..1; + = inner ends up). |
| `bridge` | 0..1 | Drawbridge opens and hangs like a tongue (red carpet), never through the ground. `WC.flop(u)` gives an overshoot-and-settle curve. `bridgeAngle` (deg from closed) overrides. |
| `grin` | 0..1 | Gate arch widening; defaults to the bridge amount. |
| `wag` | 0..1 | Flag (tail) wag strength. The flag always ripples with `t`. `flagYaw` (deg, default 40) = resting angle so it reads from the front. |
| `water` | 0..1 | Water trickles under the torn earth (defaults to following the rise). |
| `dust` | 0..1 | Constant chalk dust fall (ParticleEmitters). Set their `TimeScale = 1/Slow` for slow capture: `WC.emitters(m)`. |
| `t` | seconds | Story time (flag, breathing, wobble, drips, water). |
| `heading` | deg | Turns the walk line about the Root. |

Helpers: `WC.footfalls(m, d0, d1)` returns `{leg, d, cf, name}` for every touchdown between walk distances d0 and d1 (`cf` = world ground frame at the heel, toes to -Z). `WC.fx(m, walkFn, t, opts)` (call after `pose` for the same t) manages a dust ring, 12 chalk flakes and a pond footprint per footfall; `walkFn(time) -> distance` must be monotonic; opts `t0`, `ringDur` 1.6, `fillDelay` .35, `fillDur` 2.6, `flakeDur` 1.3, `rings`/`prints`/`flakes` booleans, `folder` (default `m.FX`; clear it and `WC.getRig(m).fxObjs = {}` at shot init). `WC.dustRing(m)`, `WC.footprint(m, parent, cf)` for hand-placed ones (`:set(u)` / `:set(fill)`).

### Attachments (find with `m:FindFirstChild(name, true)`, read `WorldCFrame` after posing)

| Name | Where |
| --- | --- |
| `TowerTop` | Floor of the crenellated top of the tallest tower (the kid rides here; weld an unanchored root to it). |
| `KingWindow` | Balcony floor of the gold-trimmed window, facing out (-Z). |
| `BridgeTop`, `BridgeFoot` | Carpet side of the drawbridge at the hinge and at the rounded tip (the king's slide runs between them). |
| `Foot1`..`Foot4` | Ground under each heel (1 front-left, 2 front-right, 3 back-left, 4 back-right). |
| `EyeL`, `EyeR` | Centres of the glowing windows. |

### Sizes (scale 1)

Body 112 wide and 88 deep (towers); outer wall 62, corner towers 66 + blue cones to 88, inner keep 86, tallest tower platform 120, flag pole top 146, flag 82 long x 19. Legs 60 + 60, about 7 studs across (a thin core + 9 strokes + 3 flicks); standing hip height 113, so the castle floor is about 113 above the ground and the tower top about 233. Feet: scribbled oval 17.5 x 10.5 with three toe lines. Kid (house cast) = 5. Parts: about 2200 (half of it the leg strokes); pose about 4 ms.

## ChalkLegs.attach (any building)

```lua
local CL = require(game.ReplicatedStorage.ChalkLegs)
local rig = CL.attach(buildingModel, {legLength = 40})  -- opts below; returns the rig (also CL.get(building) later)
rig:pose({draw = 1, stand = u, walk = d, t = t})       -- same controls as the castle legs: draw, stand, walk, stop, sit, tip, wobble, wet, redraw, dust, heading, t
rig:footfalls(d0, d1)  ;  rig:detach()
```
Faces the building's pivot -Z unless `opts.facing` (a CFrame) is given. Hips sit just under the walls near each corner (found by raycast); the drawn line starts on the wall face. opts: `legLength` (default 1.3 x building height), `thickness`, `stride`, `seed`, `lite` (default true: 8 segments, 4 strokes, 1 flick), `strands` (stroke count; 0 = single line, cheapest), `flicks`, `dust` (rate per emitter, 0 = none), `glow` (false = no Highlight; Roblox shows at most 31 Highlights), `parent`. Every part of the building is anchored and moved with the body. Cost: GOLDEN LOAF timber house (130 parts) + default lite legs = about 510 parts, posing about 1.6 ms per building per frame.

**Whole-town wide shot (measured in Play, 30 GOLDEN LOAF copies standing + walking):** all default = 15.9k parts, 49 ms of posing per frame, about 8 fps real; 12 near ones default + 18 far ones in cheap mode `{strands = 0, flicks = 0, dust = 0, glow = false}` = 11.8k parts, 31 ms, about 10 fps. **Film it at Slow 6 with the far half in cheap mode** (10 fps x 6 = 60 story fps, every 30 fps frame unique). Keep Highlights under 31 in total (castle 1, lion 1, one per default `attach`).

## ChalkLion

```lua
local Lion = require(game.ReplicatedStorage.ChalkLion)
local m = Lion.build(1); m:PivotTo(cf); m.Parent = workspace
Lion.pose(m, {t = t, draw = 1, charge = d, lookUp = Lion.steps(u), cower = c, roar = r})
```
| Control | Meaning |
| --- | --- |
| `draw` 0..1 | The prince draws it: outline, legs, paws, face, mane, tail in order. |
| `charge` studs | Gallop along local -Z driven by distance (stride 9). |
| `lookUp` 0..1 | Rears up on its haunches, head tips back about 40 deg (the face stays readable from the front), pupils roll up, eye-whites widen. `Lion.steps(u)` maps one 0..1 ramp to "up, and up, and up" (three eased steps with holds). |
| `cower` 0..1 | Crouch low, head down and turned, ears flat, tail tucked, trembling, 14 % smaller (the scared kitten). |
| `roar` 0..1 | Mouth opens, mane puffs. |
| `t` | Breathing, mane shimmer, tail sway, trembling. |
| `face` | World Vector3 (or `false`): the drawn face turns toward it, up to 70 deg (aim it at the camera). |
| `fill` 0..1 | Optional faint gold body fill (default 0), `glow` 0..1 Highlight strength, `heading`. |

Look (v2, "a child's bold drawing"): one back line, one belly line, chest and rump curves, four stick legs with paw scribbles, a tail with a scribble tuft, a round face ring with a ring of 9 big mane loops around it, and the face drawn inside: pale chalk eye-whites with a dark dot (they stretch tall and round for the look-ups and the cower), brows, triangle nose, W mouth, all in dark gold-brown chalk. Attachments on `m.Anchors`: `Head`, `Mouth`, `Back`, `Paw1`..`Paw4`, `TailTip`. Size: about 19 long plus tail, shoulder 8.5, top of the mane about 16 (a wagon). About 620 parts, pose about 2 ms. Motion test shot: `CLLionShot.luau` (load its source into `ReplicatedStorage.CLTestShot` and film with the test director).

## Generated assets (Studio generators, saved to Jake's account)

| Name | Ids | Used for |
| --- | --- | --- |
| `generate_material` CL_CastleStone (4 variants) | colour maps 127358708565372, 132606784034176, 125609957220362, 81058572780408 | Not used (too grey). |
| `generate_material` CL_Chalk (4 variants) | colour maps 79582926693385, 88204639492428, 134469228089542, 82999210955866 | Not used (replaced by CL_ChalkStroke). |
| `generate_material` CL_CreamStone (4 variants) | colour maps 71261115334397, **131870488506314**, 96858249753550, 130205634065722 | Variant 2 = `CL_Stone` (Brick base, StudsPerTile 26): normal 109727550066654, roughness 126260652745161, metalness 75420647319361. |
| `generate_material` CL_ChalkStroke (4 variants) | colour maps 110758066464944, **81841023236482**, 91538337248534, 133104943355631 | Variant 2 = `CL_ChalkV` (Salt base, StudsPerTile 6): normal 100233018829649, roughness 83577655459634, metalness 133069338633179. |

Built-in content only otherwise (`rbxasset://textures/particles/smoke_main.dds` for dust and rings).

## Known limits

- Leg strokes are capsule chains: in extreme close-up (a few studs) faint seam rings show where stroke radius changes; at film distances they do not.
- `sit` and `tip` are tuned for standing poses; blending both at once is not designed. Use `stop = 1` before `sit` after a walk.
- `walk` is a straight line per Root placement (use `heading` or re-pivot between shots); no turning gait.
- Chalk dust and dirt crumbs are ParticleEmitters (real time): set `TimeScale` for slow capture. Rings, flakes, prints, drips and water are scrubbable parts.
- The torn-earth underside sits below the wall base: on flat ground at `stand = 0` it is hidden inside the ground part; on a hill set the castle so the earth is buried.
- Lit windows are Neon; they read as warm glows in daylight.
- Highlights: the castle uses 1, the lion 1, each `attach` 1 unless `glow = false`.

## Lab

`D:\InThisTown\story-videos\castle-legs\model\CL-ModelLab.rbxl` (a StudioBank-v2 copy): `workspace.CLLab` (meadow at x 40000, castle, lion, props), `ServerStorage.CLModelInstall(sha)` installer, motion-test director `StarterPlayerScripts.CLTestDirector` + `ReplicatedStorage.CLTestShot` (castle test; workspace attribute `CLTest`; in Play: `ReplicatedStorage.CLCtl:Invoke("stage", t0, t1, slow)` then `("run", t0, t1, slow)`, film with `video_capture`, cut with the aura cutter `cut_au.py` / `tools/cl_cut.py`). `ReplicatedStorage.CLLionShot` = the lion test (copy its Source into `CLTestShot` to film it). Reference clips: `m3-castle-motion-final-9x16.mp4` (castle, final legs, awake 0 to 1) and `m3b-lion-motion-9x16.mp4` (lion: peel up beside the prince, charge, three look-ups, cower behind him). Proofs in `/tmp/claude-0/tv/castlelegs/model/proofs/`.
