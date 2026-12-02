# BUILD PACKAGE V2: EVERYONE GOT A GIANT. I GOT A HAND. (Part 1), the full redo

**Builder:** the same Codex chat ("Build In This Town giant film"), **GPT-6.2 Astra, Extra High**. One builder per film.

**Jake (Tue 12-01, 11 PM):**
- V1 "looks really awful, has the old people, it's really visually confusing."
- The **giant models are OK: keep them.** Redo everything else.
- Build it **exactly the way Sky Knight was built** ("that turned out phenomenal"). Its package is `../sky-knight/BUILD-PACKAGE.md`; follow the same process.
- **Best quality, no rush.**

**Unchanged:** the voice (`voice-final.mp3`, 169.7 s), `word-timings.json`, `lines.srt` and `script.txt`. Never re-voice or re-time them.

## WHAT WENT WRONG IN V1 (never again)
1. **The camera was far too close.** Most shots were a chest or a face filling the frame, with heads cut off and giants shown as fragments, so viewers never knew where they were or how big anything was.
2. **The cuts were too fast and too random.** There were 169 setups in 170 s, with no wide shots and no continuity.
3. **Nobody acted.** People stood stiff, facing the camera.
4. **Shots didn't show the line.** The baby was a blue ball; "Then came mine" showed a random giant.
5. **The light was flat grey daylight**, nothing like the concept paintings.
6. **The people were the old blocky wardrobe cast.** Jake wants the SKY KNIGHT people.

## Read first
1. `SHOT-IDEAS.md` (this folder): the storytelling camera for every beat. You may improve on it, but never go back to frame-filling chest or face shots.
2. `../sky-knight/BUILD-PACKAGE.md` and `../styles/cinema-saga/STYLE.md`: THE STYLE and the process.
   - Fully animated, with cinematic light: rim light, haze, god rays, bloom and particles.
   - Detailed anime-style faces on our blocky bodies.
   - Big white centred captions with red key words.
3. `proofs/everyone-got-a-giant/giant-concepts/` on main: Jake loved these paintings. **The film must LOOK like them:** warm golden sun or deep dusk, rich saturated colour, giants shown huge and whole next to a small kid.
4. Your own v1 production (giant models, boot house, glove, sets): reuse the giant models and props, and rebuild the people, blocking, cameras and light.

## CAST: the SKY KNIGHT people (Jake's pick)
Use exactly the Sky Knight cast setup: `../sky-knight/src/sk_costumes.py` on Cast v2 (`../cast-v2/cast_v2.py`) with its faces, plus the coloured Sky Knight crowd. Never use the wardrobe outfits or the Cast v3 crowd look.

| Role | Look |
|---|---|
| **Pim** (hero, small) | The Sky Knight hero kid, Remy's setup: Hero kid with the Storybook face. Light on his face. |
| **Nell** (the kind friend) | Tara's setup: Girl hero with the Anime Shine face. |
| **Otto** (best friend, taller and braver, the betrayer) | Gus's setup: Big kid with the Sunny face and the purple shirt. He carries a ROPE coil with a special knot on the end (planted at 56 s and 105 s, paid off at 160 s). |
| **Other knocking-day kids** | Pip's setup (Bacon kid, small) plus coloured Sky Knight-style kids. |
| **Dad** | The Cast v3 Master Smith body (leather apron) with a Sky Knight-style storybook face. |
| **Queen Maren** | The Cast v2 Queen (red and gold, crown) with the Anime Shine face. Proud and cold. |
| **Crowds** | The coloured Sky Knight townsfolk. **No grey placeholders.** |

**Acting:**
- People walk, turn, point, laugh, gasp and react, and they face each other when they talk.
- Mouths move ONLY on the spoken quotes.
- Faces change expression on the stressed words.
- Nobody stands stiff facing the camera, except Pim's deadpan look at 4.6-6.6.

## CAMERA AND CUT RULES
- **About 75-90 shots** (average about 2 s, like Sky Knight). Split long lines into 2-3 shots, and give short lines 1 shot. No shot under 1 s except the whip-pan montage.
- **Every new place opens on a WIDE shot.**
- **Giants:** whole, or with a person in frame for scale, every time.
- **Close-ups only for emotion** (at most about 10 in the film), and never crop the top of a head.
- Follow `SHOT-IDEAS.md`: kinetic cameras on fast beats, slow push-ins on quiet beats.

## LIGHT (match the concept paintings)
- Day: warm golden sun with long shadows and rim light. Brightness 110-135; saturation clearly higher than v1.
- Night: deep blue snow against warm orange windows and lanterns, with faces always readable.
- The harbor parade is at dusk, with lanterns.
- Haze, god rays, snow particles, splashes and dust everywhere they fit.

## KLING (3 hero moments, the same as Sky Knight)
1. **Early on**, render three CLEAN 1080x1920 source frames: no text, bright, sharp and readable.
   - `hook-src.png`: frame 0. Low and wide at golden hour on the mountain pass: kids with HUGE giants behind (Nell's moss giant, Otto's stone giant, Old Tor far off), and small Pim in front next to just a stone hand rising out of the snow.
   - `sea-src.png`: the harbor at dusk with lanterns as the Wreck Giant rises out of the sea, TALLER than the lighthouse, water pouring off, and parade-goers small in the foreground.
   - `hobb-src.png`: super wide. Mount Hobb sits up with avalanches pouring off and the kids tiny on the slope, his LEFT ARM raised and OBVIOUSLY ending at the wrist (same stone and moss as Lefty).
2. Push them to `proofs/everyone-got-a-giant-v2/kling/` on main and say so in this chat. Claude turns each into a 5 s Kling clip and puts it in `everyone-got-a-giant/kling/` on scripts-inbox.
3. Keep building everything else meanwhile.
4. Cut the clips in at 0.0-2.9 (hook), 127.9-132.4 (the sea stood up) and 166.3-169.7 (the mountain sat up). Never use frames where a face or body warps.

## SOUND (real recordings only, same as Sky Knight)
- Use `../sfx-bank/` plus your CC0 Freesound downloads, with a real sound on EVERY action: knocks, cracks, pats, splat, drums, the sea rising, the rope snapping, avalanches, the snore.
- Ambience beds: wind on the pass, a fire crackle in the boot, a harbor crowd, the cliff wind.
- Voice on top and clear, -14 LUFS, peaks under -1 dB, **no music** (Claude adds it).

## DELIVER to `ready/everyone-got-a-giant-v2/` on main
- `notext.mp4`: picture only, with the full sound mix (1080x1920, 30 fps, 169.7 s plus a 1 s hold).
- `clean.mp4`: the same with Cinema Saga captions.
- `cover.png`: a frame-0 still with no text.
- `notes.json`: the shot list with times, and where the Kling clips go.
- **Halfway**, push `proofs/everyone-got-a-giant-v2/progress-30s.mp4` (the first ~30 s) and say so here. Don't stop and wait; Claude sends notes if needed.
- Keep the 9-20% title band clear for the first 3 s, because Claude adds the title.

## Rules
- Kid-safe: nobody is hurt or falls, and the net never drops.
- Don't touch Roblox or Jake's other apps.
- No paid services: Claude handles Kling.
- Keep the PC's disk healthy.
- Run your own checks before delivering:
  - brightness;
  - about 75-90 shots, and no frame-filling torsos;
  - no heads cut off;
  - every line shown;
  - no frozen, blank or broken shots;
  - captions readable on a phone.
