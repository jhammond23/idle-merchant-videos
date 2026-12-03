# BUILD PACKAGE: "I COPY ANY SKILL WITH ONE HANDSHAKE." (handshake-v2, a full rebuild in the Sky Knight style)

**Builder:** a NEW Codex chat on Jake's PC, **GPT-6.2 Astra, Extra High**. One builder for this film, start to finish. Start only after Reflection S2E2 is finished.

**Jake (Wed 12-02, 22:21):** "Build the new handshake video with the same exact rules as Sky Knight. I didn't like the animations on the current handshake, but I really love the animations and character style and everything else about Sky Knight, and the level of detail."

**What the numbers say:**
- The current Handshake has an **18% skip rate** (great: the hook works) but only a **3% like rate**. People watch, but don't love it.
- So keep the story and voice as they are, and make the film **look like Sky Knight**: rich detail, full animation and big satisfying power moments that make people tap like. See "LIKE MOMENTS" below.
- **Best quality, no rush.** Jake is asleep, and Claude reviews everything.

## Voice (final, approved 11-25; never re-voice or re-time it)
- Use `../handshake/` on scripts-inbox: `handshake-voice-final.mp3` (54.9 s), `handshake-lines.srt`, `handshake-word-timings.json`, `handshake-script.txt`.
- **The last word is cut off on purpose** ("shaken my h-") so the video loops. End the picture on that exact frame.

## THE STYLE = SKY KNIGHT, exactly
1. **Watch** `ready/sky-knight/sky-knight-clean.mp4` and `ready/sky-knight-2/clean.mp4` on main. Match their look, character style, detail, light and animation.
2. **Read**, on scripts-inbox:
   - `../sky-knight/BUILD-PACKAGE.md` (the FULL ANIMATION rules: walk cycles, breathing, weight shifts, anticipation, reactions, faces changing on stressed words, mouths only on quotes, a living world, crowds reacting);
   - `../sky-knight/SHOT-IDEAS.md` (the camera language);
   - `../styles/cinema-saga/STYLE.md` (the style spec).
3. **Reuse the Sky Knight code and look:**
   - `../sky-knight/src/` (`sk_scene.py`, `sk_lib.py`, `sk_costumes.py`, `stills.py`, `grade_still.py`);
   - `../sky-knight/models/`;
   - Cast v2/v3 with the Anime Shine faces (`../cast-v2/`, `../cast-v3/`);
   - `../backlot/` (`town_square`, `castle_courtyard`, `throne_hall`).
4. **Cinema Saga:**
   - fully animated, about 1 shot per second;
   - detailed anime-style faces on our blocky bodies;
   - rim light, haze, god rays, bloom, particles, shallow depth of field;
   - big white centred captions with red key words;
   - daytime brightness about 110-135.
5. **Also follow the Studio Bible rules.** Stagger the animation (characters never start and stop moving together), no frozen frames, weighted motion, believable varied faces, true scale.

## CAST (Sky Knight-style Cast v2/v3, all new costumes; never invent people beyond these)
- **The farm kid (narrator):** about 10-12, straw-coloured messy hair, patched farm shirt and suspenders, bare feet or boots, a cocky grin. Later he wears a red "LITTLE CHAMPION" sash.
- **Blacksmith:** big arms, leather apron, hammer.
- **Archer:** green hood, longbow, quiver.
- **Knight:** shining plate armor, cape.
- **The laughing fighters (5, all different):** a bearded axeman, a rapier duelist with a feathered hat, a spearman, a scarred mercenary, a helmeted knight. Give them varied faces and body shapes.
- **The king:** crown and fur-trimmed red robe, smug. Reuse a house king model if one fits.
- **THE IRON CHAMPION:**
  - twice as tall as a man, dark iron armor with gold trim and a horned helm;
  - a huge sword;
  - a round shield painted **"1,000 DUELS"** in bold readable letters;
  - an intimidating stance, but kid-safe (no gore).
- **Crowds:** townsfolk in the square, a packed arena crowd.

## SETS
- **Town square:** the backlot `town_square` (bright day).
- **The town gate**, with the king's poster.
- **THE ARENA** (new): a round stone arena with tiered stands, banners, sand floor, a bell on a post, and a packed crowd. Build it from `castle_courtyard` pieces or new, with Sky Knight-level detail.

## THE POWER LOOK (the key visual)
- Every handshake makes **golden light** flow from the other person's hand into the kid's hand, up his arm and into his eyes (a gold glint).
- On the twist ("I was taking them"), show what that means:
  - the other person's hand goes **grey and dull and starts shaking**;
  - their colour drains out like a candle going out.
- Make this read instantly, every time.

## LIKE MOMENTS (why people will tap like; make these spectacular)
1. **0-11 s, the skill montage:**
   - he swings a glowing hammer so fast that sparks fill the forge;
   - he fires an arrow that splits the last arrow in the bullseye;
   - he fights ten men at once in a whirl.
   Pure power-fantasy wish shots.
2. **18.8-23.9 s, "better than men who'd trained their whole lives" / "Little Champion":** the kid wins a cheering crowd in the square and gets the sash. A proud hero shot.
3. **38.6-41.8 s, "he dropped his sword. I yield":** the giant sword CRASHES into the sand and the dust explodes. A huge, satisfying beat.
4. **49.6-51.9 s, "I wasn't copying skills. I was taking them":** the kid's eyes and hand blaze gold while the champion's armor turns grey. Chills.
5. **52.1-54.8 s, the payoff:** rapid cuts of each laughing fighter from 16 s, each now staring at his own grey, shaking hand, then the kid's slow, smug smile and his glowing hand. A "stick it to them" ending. Hard cut on "h-".

## Shot plan
- `SHOT-IDEAS.md` (this folder) gives the storytelling camera for every line, with times.
- Use Sky Knight's kinetic camera language: whip-pans, crash zooms, follow-cams and impact shakes on fast beats; slow push-ins on quiet ones. Never flat repeated mediums.

## PHASE A (models and stills first, as with Sky Knight)
- Build the cast, the Iron Champion, the arena and the golden-light/grey-drain effect.
- Render 1080x1920 stills to `proofs/handshake-v2/approve/` on main:
  1. cast lineup;
  2. Iron Champion hero shot (shield readable);
  3. the arena wide;
  4. the golden handshake transfer;
  5. the yield and sword crash;
  6. the grey shaking hands.
- Add a `sheet.jpg`, say so in the chat, and STOP until Claude says go. Overnight, Claude reviews and approves for Jake.

## KLING (3 hero moments; Claude makes the clips)
1. Early in Phase B, render three CLEAN 1080x1920 source frames: no text, brightness 120-135, faces readable, everyone whole and in frame.
   - `hook-src.png` (frame 0): in the arena, the kid's small hand shaking the Iron Champion's giant gauntlet, golden light just starting to flow into the kid's hand, the crowd behind.
   - `yield-src.png`: the Iron Champion mid-drop, sword falling toward the sand.
   - `gold-src.png`: the kid's face and raised hand blazing gold, the champion's greyed armor behind.
2. Push them to `proofs/handshake-v2/kling/` on main and say so in the chat. Claude puts the clips in `handshake-v2/kling/` on scripts-inbox.

## SOUND (real recordings, `../sfx-bank/` + CC0)
- A handshake "whoosh-chime" on every golden transfer.
- Hammer on anvil, arrow thunks, sword swishes, crowd laughs and cheers, the poster hammered.
- The giant sword clanging into the sand.
- Total silence on "The whole arena went silent".
- A low hum under the grey drain.
- Voice on top, -14 LUFS, no music (Claude adds it).

## SPONSORED POST (Jake, 22:23: "make the copy handshake video a sponsored post")
- Also deliver a **sponsor edition**, `sponsor.mp4`, following `../sponsor-ending/SPONSOR-ENDING-V3.md` on scripts-inbox (Flashloop's own rules).
- The full clean film, with no corner logo, plus a **3-4 s ending**:
  - line 2 of the approved sponsor voice only ("If you want to make videos like this, go to Flashloop dot AI.", from `sponsor-ending-voice.mp3` 5.25-8.32 s);
  - over the phone screen showing the "Video ready" preview of THIS film;
  - then the end card (FLASHLOOP.AI / FACELESS STUDIO / CODE: RNG, "MAKE VIDEOS LIKE THIS"), holding about 0.7 s past the last word.
- The sponsor edition starts its ending right after "h-". It does not loop, and that's fine.
- `clean.mp4` and `notext.mp4` stay sponsor-free: they are for TikTok, YouTube and Facebook.

## DELIVER to `ready/handshake-v2/` on main
- `notext.mp4` and `clean.mp4` (1080x1920, 30 fps, 54.9 s, ending exactly on "h-" for the loop), `sponsor.mp4` (the sponsor edition above), `cover.png` and `notes.json`.
- **Halfway check:** push `proofs/handshake-v2/progress-20s.mp4` and say so.
- Keep the 9-20% title band clear for the first 3 s. Claude adds the title "I COPY ANY SKILL WITH ONE [HANDSHAKE.]" and the handle.
- Never touch `ready/handshake/` (the old version).
