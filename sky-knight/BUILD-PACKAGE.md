# BUILD PACKAGE: MY SWORD WAS TOO BIG FOR THE CHEST (sky-knight)

**Builder:** a NEW Codex chat on Jake's PC, model **GPT-6.2 Astra, Extra High effort** (Jake's choice).

**Approvals (Mon 11-30):**
- Jake approved the script (11:54 AM). The voice is final at 121.7 s; never re-voice or re-time it.
- Jake approved every model (3:40 PM): the gold chest, the weapons, the stone giants, the orb, the armor and wings of light, and the cast.
- The style is **CINEMA SAGA with FULL ANIMATION** (Jake switched to it at 3:55 PM, from Bright Snap Cut). Spec: `../styles/cinema-saga/STYLE.md`.
- **Build the whole film**: Jake said no test clip first. **Best quality, no rush.**

**Jake's bar:** "The script is great, so the visuals and animations have to be top tier." The film is about 2 minutes long, so it must hold attention all the way through.

## Read first (all in this folder unless a path is given)
1. `SHOT-IDEAS.md`: the storytelling camera for every beat. Jake asked for unique, creative angles, perspectives and actions, so the camera supports the fast story. Fast beats get kinetic cameras (whip-pans, crash zooms, follow-cams, impact shakes); quiet beats get slow push-ins. You may improve on the ideas, but never fall back to flat repeated medium shots.
2. `approve/*.jpg`: the 12 stills Jake approved. The models, cast, colours and light in the film must MATCH these.
3. `ASSET-PACKAGE.md`: what each model is (chest states, weapons, giant poses, orb states, armor and wings).
4. **`../styles/cinema-saga/STYLE.md` (THE STYLE, read it closely).**
   - Fully animated, about 1 shot per second.
   - DETAILED ANIME-STYLE FACES (Anime Shine set) on our blocky bodies.
   - Cinematic light: rim light, haze, god rays, bloom, particles, shallow depth of field.
   - Big white centred captions with red key words.
   - Brightness: day scenes about 110-135; magic moments may dip to about 80-100.
   - `../styles/bright-cut/` is NOT the style any more. You may still reuse its code helpers (cut_plan, camera functions).
5. Code that builds the approved models and sets (Blender 5.x, bpy):
   - `models/src/sk_models.py` (all procedural; `filigree.py` + `models/tex/` give the chest scrollwork);
   - `src/sk_scene.py`, `src/sk_lib.py`, `src/sk_costumes.py` (the cast on Cast v2 `../cast-v2/cast_v2.py` with its faces), `src/stills.py` (how each approved still was staged), `src/grade_still.py`;
   - `models/skyknight-models.blend` is a quick-look copy.
   - The sets are `../backlot/town_square/` and `../backlot/sky_isles/` (read `../backlot/BACKLOT.md` and `source/backlot_api.py`). The highest isle (the "Crown Isle") is a copy of the big Sky Isle, lifted higher and given a round plaza (see `sk_scene.py`).
6. `skyknight-voice-final.mp3`, `skyknight-lines.srt`, `skyknight-word-timings.json`, `skyknight-script.txt`.

## FULL ANIMATION (the big change)
Nothing should be a frozen pose. Everything that's alive moves.

**Characters:**
- walk cycles, idle breathing, weight shifts, gestures, reactions and anticipation before actions;
- mouths move ONLY on spoken quotes;
- faces change expression on the stressed words (Cast v2 face sets);
- body language that sells each beat: Gus's cocky laugh and his stir-the-soup mime, Tara's draw-and-release, Remy's shaking hands and then his planted feet.

**Creatures and props:**
- Stone giants: eyes ignite; dust and pebbles fall as they wake; heavy stomps with camera shake; one presses a hand down to pin Gus (Gus is unhurt and grumpy); a slow, heavy KNEEL with stone grinding and a dust burst.
- Chest: shakes and rattles, then the lid bursts open with a light beam.
- The handle: glows, then the blade of light shoots out to beyond the clouds.
- Orb: pulses, then bursts into sparks; the sparks swirl and form armor of light plate by plate; the wings of light unfold and give one big flap.

**World:**
- clouds drift; banners, grass and bushes sway in the wind;
- water sparkles; pigeons and birds move;
- the crowd reacts (laughs, points, gasps, looks up);
- dust, motes and sun shafts.

## Cut and camera
- About one shot per second (split long lines into 2-3 shots), each showing exactly what the voice says at that moment.
- Use the camera ideas in `SHOT-IDEAS.md`.

## KLING (3 hero moments, Jake approved the credits)
1. Early on, render three CLEAN 1080x1920 source frames: no text, bright and sharp, faces readable.
   - `kneel-src.png`: frame 0. Both giants kneel behind or around Remy, who holds the giant blade up through split clouds (like approved still 04).
   - `blade-src.png`: the handle as the blade of light starts shooting out.
   - `wings-src.png`: Remy in armor of light with the wings half open.
2. Push them to `proofs/sky-knight/kling/` on main and say so in the chat. Claude turns each into a 5 s Kling clip and puts them in this folder under `kling/`.
3. Keep building every other shot meanwhile.
4. Cut the clips in:
   - the kneel clip as the first ~2.5 s of the film, and again at the line "And they knelt. To me.";
   - the blade clip at "A blade of light shot out.";
   - the wings clip at "Then two huge wings of light unfolded on my back."
   Never use frames where a face or body warps.

## Sound (real recordings only)
- Use our CC0 bank `../sfx-bank/` (README has a beat map; `fs_*` are Freesound recordings, `sk_*` SoundKit, `kn_*` Kenney). The same Freesound files are also on this PC in `C:\Users\jake2\Downloads\roblox\3d-models\cc0-sfx\`.
- Put a real sound on EVERY action.
- Hit the narration's sound words exactly on the word: "Rrrumble", "Fwoosh", "BOOM", "Thud. Thud."
- Ambience beds: town-square loop in the square, cliff-wind loop on the isles.
- Keep the voice on top and clear, mixed to -14 LUFS with peaks under -1 dB.
- No music bed; Claude adds music to the versions that need it.

## Frame 0, title and finishing (Claude does these afterwards)
- Frame 0 is the kneel clip. Do NOT burn in a title, rarity roll or tags; Claude adds the title band, THE ROLL rarity reveal, tags, bounce captions and the sponsor ending.
- Burn in the Cinema Saga captions (big, white, centred, red key words) on the captioned edition only.

## DELIVER to `ready/sky-knight/` on main
- `sky-knight-notext.mp4`: picture only, no captions or text, with the full sound mix. 1080x1920, 30 fps, about 122.7 s (the voice plus 1 s held on the last shot).
- `sky-knight-clean.mp4`: the same with the Cinema Saga captions.
- `sky-knight-cover.png`: a frame-0 still with no text.
- `notes.json`: the shot list with times, what the Kling clips replaced, and anything Jake should know.
- Halfway, push a progress proof of the first ~30 s to `proofs/sky-knight/progress-30s.mp4` and say so in the chat. Don't stop and wait for an answer.

## Rules
- Kid-safe: nobody gets hurt.
- Cast v2/v3 only: Remy = Hero kid (Storybook face), Tara = Girl hero, Gus = Big kid (purple shirt), Pip = Bacon kid (small).
- Match the approved stills' look.
- Don't touch Roblox or Jake's other apps.
- No paid services (Claude handles Kling).
- Keep the PC's disk healthy.
- Run your own checks before delivering:
  - brightness as in the Cinema Saga spec;
  - average shot length about 1.0 s;
  - no blank, broken or frozen shots;
  - no faces cut off;
  - captions readable on a phone;
  - the sound words hit on time.
