# Build style 6: POWER SURGE (Jake 12-06, 5:54 PM)

Learned from one TikTok Jake loved: blackbunnystudioss, "SYSTEM ERROR / REINCARNATION". It runs 2:59, and Jake recorded the first 43 s on his phone. At the time it had 555K likes, 2,020 comments, 27.4K reposts, 73.6K shares and 72.3K saves.

This is method only: never its story, lines, characters, names or footage. The measuring frames were deleted after this spec was written.

It is a CINEMATIC ANIME-VFX power saga. Blocky Roblox-style people sit in movie-grade light and effects: storms, lava cracks, a glowing core, magic circles, energy pillars. A "system" HUD talks to the viewer in glitchy bracket boxes.

## How it was most likely made (our read, from the frames)
This is a judgement call, not a certainty. The signs point to **AI images animated with an AI image-to-video model** (Kling, Hailuo, Veo or Seedance class), edited in a phone editor.

- **Real-looking fluids and fire:** a giant wave arching over a town, an energy pillar punching into the ocean with a crown of splash, a mushroom ring of cloud. This is far beyond normal Roblox or hobby-Blender simulation, and it is typical of video models.
- **Anime faces painted onto block heads in close-ups:** big detailed eyes, and a goldfish in front of a face. This is the classic result of prompting an image model with "Roblox character, anime style".
- **Clip lengths:** the held shots run about 4-10 s with one continuous camera drift and slowly evolving effects, which is the clip length video models produce. The fast montage shots are 0.4-1.1 s, cut from longer clips.
- **Hair:** layered, catalog-style messy hair that moves like real hair in the wind.
- **Editor work:** word-by-word captions (auto-caption style) and glitch "system" boxes (editor templates).
- **Some plain sets** (a bedroom by candlelight, a town square) may be Roblox Studio renders that were then animated.

## The look, measured
- **Cut rhythm:** it moves in three gears.
  1. A fast world montage: 8 cuts in the first 8 s, shots 0.4-1.1 s.
  2. A dark "I" beat: 3.4 s of near-black with only two glowing eyes.
  3. Long transformation holds of 4-10 s, where effects build inside one shot.
  - The climax goes back to 1-1.5 s shots. Average across the excerpt is about 2.4 s.
- **Colour, one palette per beat:**
  - golden day town (warm);
  - electric-blue storm;
  - candle-lit room (amber);
  - black void with glowing eyes;
  - cold underwater blue;
  - LAVA RED;
  - grey and fully desaturated (the "purge");
  - navy with a gold core;
  - cyan and gold climax;
  - an orange sunset ending.
  - Saturated, high contrast, strong bloom on every light source.
- **Light:** strong backlight and rim on every character, volumetric haze, lightning flashes, emissive light from the character's own body.
- **Camera:**
  - slow push-ins on every hold;
  - extreme close-ups on eyes and half-faces;
  - the transformed character centred, symmetrical and floating, arms out;
  - huge wides for the climax (the pillar into the sea, a ring explosion);
  - a calm wide sunset to end.
- **Characters:** blocky bodies with LAYERED, messy anime hair (ours: the designed-lock hair, cast v2 12-06) and layered clothes. Simple faces in wides, detailed anime eyes in close-ups (our Anime Shine face set). Hair blows upward when power rises.
- **Captions:**
  - one word at a time, about 0.3-0.4 s each;
  - heavy rounded sans (Poppins ExtraBold), white with a thick black outline;
  - centred, baseline at about 60% of the height.
- **System HUD (the signature):**
  - monospace caps (gold #FFD27A or ice-blue #9FE7FF) inside four bracket corners;
  - placed where the caption sits, and it REPLACES the caption for 1-2 s;
  - types in with glitch characters that settle (SYST> -> SYSTE* ERRO$ -> SYSTEM ERROR);
  - the status lines escalate from one box to the next, for example SYSTEM ERROR -> PURGE COMPLETE -> UNIDENTIFIABLE ... -> ACTIVATING.
- **Sound:** a narrator under word captions, an emotional or epic score, risers into the reveals and deep booms on the eruption. Mean level -16 dB, peaks at 0 dB.
- **Story shape:**
  1. a world-rule montage;
  2. a humble origin;
  3. the hero is judged "nothing", and the system tries to delete them;
  4. the system cannot read them;
  5. the power erupts on a world scale;
  6. a quiet, warm ending.
  This is the "System error / the anomaly" power fantasy, and it fits our underdog-reveal algorithm (claude/UNDERDOG-REVEAL-ALGORITHM.md).

## Techniques (with our recipe)
1. **Emissive crack body:** Voronoi distance-to-edge, warped with noise (0.55), a 0.012-0.03 line ramp driving gold emission at 9-14 on dark charcoal. Red version (#E2401C) for the "lava / danger" beat. (vfx_test.py `crack_mat`)
2. **Chest core:** a small emissive sphere (strength about 60) plus a warm point light low in front of the chest (about 260 W), so the face still reads.
3. **Magic circle:** 2-3 thin emissive torus rings plus spokes behind the hero, ice-blue at strength about 5. Rotate slowly (6-10° per second); spin fast on activation.
4. **Purge (grey):** desaturate the whole frame to 0-5% saturation for the "deleted" beat, keep only the core glowing, then snap colour back on the reveal.
5. **Floating hero:** centred and symmetrical, arms out 60°, feet off the ground, a slow 0.5 Blender unit bob, hair lifted (hair-object shape key or wind on hair locks).
6. **Rising sparks:** 40-80 tiny emissive icospheres drifting up at 0.3-0.8 units per second, plus a few large out-of-focus ones in front of the lens.
7. **Bloom:** a bright pass above 170, blurred 6 px and 18 px and added back, in finishing.
8. **Vignette and grade:** a dark navy vignette (#040812), contrast 1.08, one palette per beat (the list above).
9. **Eyes in the dark:** a near-black frame (luma under 15) with two emissive anime eyes, held 2-3 s on the "I" line.
10. **Extreme close-up behind a foreground object:** the face half out of frame, with a foreground prop in focus (our version: our own prop, never their fish).
11. **Storm:** a lightning bolt as an emissive curve with branching, a 2-frame white flash, rain streaks with motion blur.
12. **World montage:** 0.4-1.1 s shots, each one a new world rule, each with its own palette.
13. **System HUD box:** bracket corners, monospace caps, glitch-type in over 8-12 frames (random characters settling left to right), held 1-2 s, a 2-frame flicker out.
14. **Sphere scan:** a translucent glass sphere around the floating hero, with a HUD line (UNIDENTIFIED ...).
15. **Energy pillar:** a tall emissive cylinder with a noise-scrolled texture, gold core, cyan rim, slow push from far away.
16. **Splash crown:** in Blender, an emissive particle burst plus stylised spikes (cones) in cyan. In the AI route, an image-to-video clip.
17. **Ring explosion:** an expanding torus of glowing cloud (volume, or an emissive smoke card) plus a white flash and a shockwave ring on the water.
18. **Calm sunset ending:** an orange sky, the sun in frame, a silhouette at the edge of frame, slow drift, the last caption line.
19. **Word captions:** one word, centred, 0.3-0.4 s, with a 3-frame pop at 108%.
20. **Crash zoom plus flash** on the eruption word, followed by 3-4 shots of 1 s each.

## Two ways to build it
- **A. Blender (free, now):** our cast (new hair and layered clothes) plus recipes 1-20, built by Astra or a Claude builder. The HUD, captions and bloom are added in finishing (caps6 tools plus the HUD module). Water, fire and explosions come out stylised (anime VFX), not photoreal.
- **B. Hybrid (closest to the reference):** Blender for every character shot, so the cast stays consistent. Image-to-video only for 3-5 big VFX shots (wave, pillar, explosion), made from our own Blender stills. Kling is OFF until about Dec 17. Flashloop's video models work now, but they spend sponsor credits, so they need Jake's yes.

## Style test (build first, 10-15 s)
1. Hero floating in the navy void.
2. Body cracks light up gold.
3. The HUD types "POWER LEVEL: ERR%R".
4. The magic circle spins up.
5. Crash zoom on the core plus a white flash.
6. Hold on "AWAKE."

Our still: power-surge-test.jpg (vfx_test.py, Cycles 24 samples plus PIL bloom).

## What changes vs our house style
- **Brightness:** dark beats allowed (void, night, storm), down to luma about 15 for the "eyes in the dark" beat (one per film).
- **Saturation:** high and neon on power beats; a full grey "purge" beat is allowed.
- **Captions:** single words instead of phrases, with HUD boxes as a second text layer.
- **Shot length:** holds of 4-10 s are allowed during transformations (the house rule is cut every 1-2 s).
- **Music:** a score is required (risers plus booms), not optional.
