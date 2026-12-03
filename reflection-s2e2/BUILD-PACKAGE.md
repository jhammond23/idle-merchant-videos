# BUILD PACKAGE: "THE SAND GIANT KNELT TO ME." (Reflection Season 2, Episode 2: the desert mirror)

**Builder:** a NEW Codex chat on Jake's PC, **GPT-6.2 Astra, Extra High**. One builder per film. The process is the same as Sky Knight and Episode 1.

**Approvals (Jake, Wed 12-02):**
- The script is approved.
- The voice is final: `voice-final.mp3`, 134.2 s. Never re-voice or re-time it.

**Jake's bar:** "Take an additional 50% extra time to work on it to make it look as good as possible."
- Use that time on more polish passes: acting, light, composition and effects.
- Re-render any shot that isn't great, and check every shot at phone size before delivery.
- Episode 1 is live on the main page and people are waiting for this one. Every shot must be instantly easy to understand, and cinematic.

## Read first
1. `SHOT-IDEAS.md` (this folder): the storytelling camera for every line, with times. You may improve on it, but never fall back to flat medium shots or frame-filling chests.
2. **Episode 1, your own build.** Watch the posted cut, `ready/reflection-s2e1-B/` on main at commit df18f03 (Kling lake opener; this is the version that went out on the main page). Your local production files for reflection-s2e1 have every cast member, the mirror room, the desert, forest and sea mirrors, the lake and the clock tower. Episode 2 must look like the SAME world and characters.
3. **Style:** Cinema Saga, as in Sky Knight and Episode 1.
   - About 2 s per shot, about 65-80 shots.
   - Rim light, haze, god rays, bloom and particles, with deep, warm desert colour.
   - Big white centred captions with red key words.
   - Wide shots first; characters whole for scale; no cropped heads and no arms running off the frame (Jake noticed this in Episode 1).
4. The voice files: `voice-final.mp3`, `word-timings.json`, `lines.srt`, `script.txt`.

## REUSE from Episode 1 (saves time; same words)
- **0.00-6.19** ("In this town, when you turn ten... Mine was taller than the clock tower.") uses the same words as Episode 1 Version B 0.00-6.86. Reuse the E1-B lake opening: the Kling rise (hook-B 0-2.6) and the lake reveal shots, re-timed to these lines.
- **6.45-9.28** ("Yesterday, the king broke him into a thousand pieces.") Reuse E1's shove/crack/shatter shots (the Kling shatter, then your shard burst).
- **12.37-17.13** Reuse E1's mirror room and the desert mirror with the TIANNA plaque. Push into the desert mirror, then through the glass.

## CAST (never invent people; the new ones below are authorised by Claude)
| Role | Source | Look / notes |
|---|---|---|
| **The kid (narrator)** | E1 kid | Burnt-orange tee, dark pants, `hero_crop` hair, `face_bright`. One finger on his left hand is see-through glass (he is fading: "Nine."). Show it in close-ups at 17-21 s and 84-86 s, never narrated. |
| **His reflection: THE HEAD** | E1 TWIN head + gold crown | ONLY the head, as big as a house, watery blue with a glassy shimmer, the gold crown, and E1's face and personality. It rolls like a huge ball. The crown sits CROOKED when it forms (gag). Expressive: smiles, a wink is fine, and it bites the fist. |
| **The headless body** | E1 TWIN body | In the FOREST mirror only (cliffhanger): the giant's full body with no head, bumping into trees, one hand reaching up to fix a crown that isn't there, the other hand held by the king. Funny-sad, not scary. |
| **The king** | E1 KING | Red robe, crown and long staff. In the forest mirror at the end, he walks the body like a dog: "This way. Good boy." Smug. |
| **The girl's reflection (Tianna)** | NEW, built like the E1 water crowd | A water-blue girl's reflection, kid size, glassy look. Chest NAME BADGE exactly `Tianna` (gold-framed cream plate like E1's badges; text at least 6% of frame height in the close-up). She carries a big round bronze SHIELD (she surfs on it). She is confident and leads the way. |
| **The sand giant** | NEW creature | Made of sand, AS TALL AS THE CLOCK TOWER, with sand always trickling off him. A grumpy, readable face (big brow, glowing amber eyes): funny-mean, not scary. On his head is a CROWN made of glittering glass pieces of the kid's reflection (clearly the same watery-blue glass as the giant). When he kneels, sand pours off his knees. |
| **The cactus** | NEW prop-character | A tall cartoon cactus with two arms. In the sandstorm it shuffles round to hide BEHIND the kid and Tianna (the gag). A tiny face is OK. |

## SETS
- **The desert mirror world:** match E1's desert mirror interior (orange mesas, cacti, sun, golden dunes). Build it big: endless dunes, heat shimmer, a huge sun.
  - **Mirages:** sparkles on the sand that pop like soap bubbles when touched.
  - **Real pieces:** glow a warmer blue.
  - **Walking dune:** a dune that rolls forward like a wave.
  - **Sandstorm:** an orange wall of sand.
- **The mirror room** (E1): opening push-in, plus the return (rolling out of the desert mirror).
- **The forest mirror** (E1): seen from the mirror room for the cliffhanger. Then go INSIDE the glass for clear wides of the headless body and the king among tall trees.

## PHASE A: models first, then approval stills (Sky Knight process: Claude shows these to Jake before any animation)
Make 1080x1920 JPGs, no captions, cinematic light. Push them to `proofs/reflection-s2e2/approve/` on main with a `sheet.jpg`:
1. `01-cast-check.jpg`: the kid, the HEAD (crown crooked), Tianna's reflection (badge readable, shield), the sand giant (shard crown), the headless body and the king, side by side for scale.
2. `02-desert-wide.jpg`: the desert mirror world, with the kid tiny and mirage sparkles.
3. `03-tianna-badge.jpg`: Tianna's reflection on a dune, badge readable at phone size.
4. `04-dune-surf.jpg`: the kid and Tianna surfing the walking dune on her shield.
5. `05-sand-giant.jpg`: the sand giant rising with the shard crown and the kid tiny below.
6. `06-head-crown-fix.jpg`: the head formed, with the kid on top fixing the crooked crown.
7. `07-kneel.jpg`: the sand giant kneeling to the kid, with the head beside him.
8. `08-forest-cliffhanger.jpg`: inside the forest mirror, the headless body reaching for a crown, the king holding its other hand.
**Then STOP and wait for Claude's go.** Phase B starts only after Jake approves the stills.

## KLING (3 hero moments; Claude makes the clips)
1. Early in Phase B, render three CLEAN 1080x1920 source frames: no text, brightness about 120-135, readable faces, every character whole and in frame.
   - `giant-src.png`: the sand giant half-risen from the dune, the shard crown glinting, the kid tiny in the foreground.
   - `head-src.png`: glittering pieces swirling in a ring around the kid on the sand giant's head, like a snow globe.
   - `body-src.png`: the forest, the headless body mid-step between trees, the king beside it holding its hand.
2. Push them to `proofs/reflection-s2e2/kling/` on main and say so in this chat. Claude puts the clips in `reflection-s2e2/kling/` on scripts-inbox.
3. Cut them in at 64.66-68.13 (the giant rises), 86.99-91.02 (the snow globe) and 117.79-124.0 (the body), mixed with your own shots.
4. Never use frames where a face or body warps, or where an arm runs off the frame.

## SOUND (real recordings only)
- Use `../sfx-bank/` plus your CC0 downloads, with a real sound on EVERY action: bubble pops, a sand whoosh for the dune wave, a surfboard hiss, the sandstorm roar, the cactus shuffle, the rumble as the giant rises, glass chimes for the snow globe, a crown clink, a squeaky nose hug, the fist chomp, the kneel thud, the rolling head and forest footsteps.
- Ambience beds: desert wind, the castle hall, the forest.
- Voice on top, -14 LUFS, peaks under -1 dB, **no music** (Claude adds it).

## DELIVER to `ready/reflection-s2e2/` on main
- `notext.mp4` (1080x1920, 30 fps, 134.2 s plus a 1 s hold).
- `clean.mp4` with Cinema Saga captions.
- `cover.png`.
- `notes.json`.
- **Halfway check:** push `proofs/reflection-s2e2/progress-30s.mp4` and say so in this chat. Don't wait; Claude sends notes if needed.
- Keep the 9-20% title band clear in the first 3 s. Claude adds the title "THE SAND GIANT KNELT TO ME." and the handle.

## Rules
- Kid-safe: nobody dies or bleeds. The sand giant is grumpy, not scary. The headless body is funny-sad (bumping into trees), not creepy.
- Never invent people beyond the list above.
- Don't touch Roblox or Jake's other apps.
- No paid services (Claude handles Kling).
- Keep the PC's disk healthy.
- Before delivering, run your own checks:
  - brightness;
  - about 65-80 shots;
  - no cropped heads and no arms off the frame;
  - every line shown;
  - the badge reads `Tianna` exactly;
  - the cast matches Episode 1.
