# BUILD PACKAGE: "THE HEADLESS GIANT KNELT TO ME." (Reflection Season 2, Episode 3 of 6: the forest mirror)

**Builder:** a NEW Codex chat on Jake's PC, **GPT-6.2 Astra Extra High**. Same process as Sky Knight and Episodes 1-2.

**Approvals (Jake, Thu 12-03):**
- The script is approved.
- The voice is final: `voice-final.mp3`, 110.0 s. Never re-voice or re-time it.

**Jake's bar:** take as much time as you need. It must look as good as Episode 2's final cut, with every shot instantly readable at phone size and cinematic.
- Run extra polish passes: acting, light, composition and effects.
- Re-render any weak shot.

## Read first
1. `SHOT-IDEAS.md` (this folder): the storytelling camera for every line, with times. Improve on it freely, but never fall back to flat medium shots.
2. **Episode 2, your own build.** Watch the final cut `ready/reflection-s2e2/` on main (commit 1a909fb, the lake crash-zoom version). Your local production files have every cast member: the kid, the crowned HEAD, Tianna (badge + shield), the headless body, the king, the mirror room and the forest mirror. Episode 3 must look like the SAME world and characters.
3. **Style:** Cinema Saga, as in Sky Knight and Episodes 1-2.
   - About 2 s per shot, about 55-65 shots.
   - Rim light, haze, god rays, bloom and particles, with deep green forest light turning to golden sunset by the end.
   - Big white centred captions with red key words.
   - Wide shots first; characters whole for scale; no cropped heads and no arms off the frame.
4. The voice files: `voice-final.mp3`, `word-timings.json`, `lines.srt`, `script.txt`.

## NEW STUDIO RULES (Jake, 12-03)
- **Opening = CRASH ZOOM:** frame 0 is a SUPER-WIDE shot (the town lake far away/high up), then a fast push-in (0.4-0.6 s, strong ease-in, heavy motion blur) landing on the opening framing. Add no SFX; Claude adds the intro ding and whoosh.
- **No watermark or handle anywhere.**
- **Title band:** keep 9-20% from the top clear for the first 3 s. Claude adds the title "THE HEADLESS GIANT KNELT TO ME." and an "EPISODE 3" badge.
- **Share moment:** the body choosing the kid's hand (72.84-77.40) and the giant standing up taller than the forest (82.39-90.93) are the share moments. Make them the most beautiful shots in the film.

## CAST (never invent people; the new ones below are authorised by Claude)
| Role | Source | Look / notes |
|---|---|---|
| **The kid (narrator)** | E1/E2 kid | Same as E2. |
| **His reflection: THE HEAD** | E2 head + gold crown | Watery blue, as big as a house, gold crown, E2 face and personality. Rolls like a giant bowling ball. The kid sits IN the crown and steers by pulling the ears (sled). Headbutts a tree (the tree says "Ow"). |
| **The headless body** | E2 forest body | Same as the E2 cliffhanger: blue, whole body, no head, clumsy (it can't see). Holds the king's hand like a lost kid. Raises a fist on the king's order; the fist STOPS one inch from the head's nose (it knows him). Chooses the kid's hand, KNEELS, and the head clicks onto the neck like a lid on a jar. |
| **The whole giant** | E1 giant | After the click, he stands up TALLER THAN THE FOREST, stretches (trees fall like dominoes), his crown touches the clouds and the CLOUDS RIPPLE LIKE WATER (a season seed, important), then he fixes his crown (running gag). |
| **Tianna** | E2 Tianna | Badge exactly `Tianna`, bronze shield. Rides on the head's nose. A branch grabs her (40-49 s). At the end the king carries her under his arm into the sea mirror (gentle and comic, not scary; she kicks her legs). |
| **The king** | E1/E2 king | Red robe, crown, staff; smug. "He doesn't need a head. He has me." "Get them." Holds out his hand to the body and loses. Jumps out of the forest mirror with Tianna under his arm and runs into the sea mirror. |
| **Forest trees with faces** | NEW | Giant forest trees with grumpy carved-bark faces; branches grab like arms. Funny-grumpy, not scary. One says "Ow" (cartoon dizzy face). |
| **Frogs** | NEW props | Small cartoon frogs sitting in the pond-sized footprints. |
| **THE KING'S REFLECTION** (cliffhanger) | NEW, built from OUR giant (Jake's design) | Same giant build and crown shape as our reflection, but EVIL: black and dark-red glassy body, GLOWING RED EYES, a dark crown with red gems. BIGGER than our giant: it fills the sea mirror and hunches to fit. Menacing but kid-safe (no gore, no horror face). It knocks on the glass from inside. |

## SETS
- **Opening:** the town lake + clock tower (E1/E2). The crowned head bobs in the lake next to the kid.
- **The mirror room** (E1/E2): forest mirror and sea mirror side by side. The sea mirror drips water at the end.
- **The forest mirror world:** huge deep forest (trees taller than the clock tower), god rays, mossy ground, footprints as big as ponds. The light shifts from green day (18 s) to golden sunset (92 s); show the sun dropping at 52.69 and 91.13.

## PHASE A: models first, then approval stills (Sky Knight process)
1080x1920 JPGs, no captions, cinematic light. Push to `proofs/reflection-s2e3/approve/` on main with a `sheet.jpg`:
1. `01-cast-check.jpg`: the kid, the HEAD with crown, Tianna (badge readable), the headless body, the king, a tree-face, and the KING'S REFLECTION (black/red, red eyes), side by side for scale.
2. `02-head-sled.jpg`: the kid in the crown pulling the ears, Tianna on the nose, rolling in the forest.
3. `03-bowling.jpg`: the head rolling and trees falling like pins.
4. `04-tree-faces.jpg`: grumpy trees grabbing, branch around Tianna.
5. `05-body-king.jpg`: the headless body holding the king's hand in a clearing at sunset.
6. `06-fist-stop.jpg`: the giant fist frozen one inch from the head's nose.
7. `07-hand-choice.jpg`: the king's hand and the kid's hand held out; the body's huge hand choosing the kid's.
8. `08-stand-up.jpg`: the whole giant taller than the forest, crown touching rippling clouds, golden sunset.
9. `09-kings-reflection.jpg`: the sea mirror in the mirror room with the evil king's reflection pressed against the glass from inside.
**Then STOP and wait for Claude's go.**

## KLING (3 hero moments; Claude makes the clips)
1. Early in Phase B, render three CLEAN 1080x1920 source frames (no text, brightness 120-135, readable faces, everyone whole):
   - `hook-src.png`: the town lake, the crowned head bobbing up out of the water next to the small kid on the shore (0.5-3.2 s, after the crash zoom).
   - `bowling-src.png`: the head mid-roll in the forest with the kid in the crown and Tianna on the nose, trees starting to tip (26.13-29.96).
   - `reflection-src.png`: inside the sea mirror, the king's evil reflection rising up behind the glass, red eyes lighting up (104.59-109.79).
2. Push them to `proofs/reflection-s2e3/kling/` on main and say so in this chat. Claude puts the clips in `reflection-s2e3/kling/` on scripts-inbox.
3. Never use frames where a face or body warps, or where an arm runs off the frame.

## SOUND (real recordings only)
- `../sfx-bank/` plus CC0: a lake splash, heavy rolling, tree crashes (like bowling pins), frog croaks, creaking angry trees, a thunk on the headbutt plus "ow" stars, footsteps, a fist whoosh that stops dead, a big glassy CLICK when the head goes on, the forest groaning as he stands, cloud whoosh, the mirror closing (glass slam), a water drip and deep knocking.
- Ambience beds: lake, forest birds turning to evening crickets, the castle hall.
- Voice on top, -14 LUFS, peaks under -1 dB, **no music** (Claude adds it).

## DELIVER to `ready/reflection-s2e3/` on main
- `notext.mp4` (1080x1920, 30 fps, 110.0 s plus a 1 s hold).
- `clean.mp4` with Cinema Saga captions.
- `cover.png`.
- `notes.json`.
- **Halfway check:** push `proofs/reflection-s2e3/progress-30s.mp4` and say so. Don't wait; Claude sends notes.

## Rules
- Kid-safe: nobody dies or bleeds. Trees and the king's reflection are grumpy or menacing, not horror.
- Never invent people beyond the list above.
- Don't touch Roblox or Jake's other apps. No paid services (Claude handles Kling). Keep the PC's disk healthy.
- Before delivering, check: brightness; about 55-65 shots; no cropped heads or arms off the frame; every line shown; the badge reads `Tianna` exactly; the cast matches Episode 2.
