# BUILD PACKAGE: MY REFLECTION CAUGHT AN AVALANCHE. (Reflection Season 2, Episode 1: the snow mirror)

**Builder:** a NEW Codex chat on Jake's PC, **GPT-6.2 Astra, Extra High**. One builder per film.

**Approvals (Jake, Wed 12-02):**
- The script is approved, and he said to "go through the same process that you did with the Sky Knight".
- The voice is final: `voice-final.mp3`, 136.2 s. Never re-voice or re-time it.

**Jake's bar:** "Make sure that each of the scenes are really easy to understand what's happening. And I want them to be cinematic. A lot of people are really looking forward to this, so I really want to make this a high quality piece." It is the sequel to our biggest hit ever, "My Reflection Knelt to Me" (900K views). Best quality, no rush.

## Read first
1. `SHOT-IDEAS.md` (this folder): the storytelling camera for every line, with times. You may improve on it, but never fall back to flat medium shots or frame-filling chests.
2. **Season 1 for continuity:** the film is on `main` at `next-stories-1114/my-reflection-knelt-to-me-part1.mp4`. Watch it. The kid, his giant watery reflection with the crown, the king and the rarity number must look like the SAME characters, upgraded to Sky Knight quality.
3. **The Season 1 cast source** is on scripts-inbox at `locked-cast/reflection-source/` (read `CAST-MANIFEST.md`). The same files are on the PC in `C:\Users\jake2\Downloads\roblox\story-videos\shared-assets\locked-cast\`.
4. **The style and the process:** `../sky-knight/BUILD-PACKAGE.md` and `../styles/cinema-saga/STYLE.md`.
   - Fully animated, at about the Sky Knight shot length (about 65-80 shots, about 2 s each).
   - Cinematic light (rim light, haze, god rays, bloom, particles), deep saturated colour.
   - Detailed faces, and big white centred captions with red key words.
5. Your giant-film lessons (`../everyone-got-a-giant/BUILD-PACKAGE-V2.md`, the "what went wrong" section): wide shots first, everything shown whole for scale, people who act, and no cropped heads.
6. The voice files: `voice-final.mp3`, `word-timings.json`, `lines.srt`, `script.txt`.

## CAST (Season 1 continuity; never invent people)
| Role | Source | Look |
|---|---|---|
| **The kid (hero, narrator)** | Season 1 `kid` | Burnt-orange tee (206,76,48), dark pants, `hero_crop` hair, `face_bright` face, scale 0.8. He's "dressed for summer" in the snow, so he shivers. |
| **His reflection (THE GIANT)** | Season 1 `TWIN` | The watery-blue twin of the kid (skin and clothes in water blues (150,214,255), with a glassy shimmer and a soft glow), TALLER THAN THE CLOCK TOWER, with a gold CROWN. Rarity tag "1 IN 10,000,000" (the Season 1 graphic). He's calm, loyal and unstoppable, with personality in his gestures (the crown-fixing gag). |
| **The king** | Season 1 `KING` | Red robe (150,22,34), beard, `face_bold`, plus a gold crown and a long STAFF. Cold and smug. |
| **Mom (new, authorised by Claude)** | Built with the Season 1 `person()` | `person('mom', shirt=(70,140,110) green dress, pants=(60,70,60), hair='hero_low_bun', face='face_sweet', skin=(238,196,156), beard=None)`, adult scale 1.0, with a warm cream apron. While fading, her fingertips are see-through glass (7 solid fingers, 3 faded); after the rescue her hands are solid. |
| **Mom's reflection** | Like `TWIN` | Water-blue version of Mom, the same glassy look. |
| **The 5 trapped reflections** | Season 1 water crowd (`wtw0`..`wtw4`) | Five different hairs and faces, water blues. Each wears a big gold-framed NAME BADGE on its chest: shrihanorojas, exotic, Ben Dodson, Aarush, LJ. |
| **Townsfolk** | Season 1 crowd (`cw*`) | Each walks with their own water reflection beside them. The 6.8-8.5 s villager has none and is fading. |
| **The frost guard (new creature)** | New model | An ice knight AS BIG AS A HOUSE: armour of packed snow and blue ice, glowing blue eyes, an icicle beard and a big ice shield. Funny when sulking on the mountain. |

## THE NAME TAGS (Jake's fans; names must be READABLE on a phone)
- Five chest badges, spelled EXACTLY like this (case included), one per trapped reflection:
  1. `shrihanorojas`
  2. `exotic`
  3. `Ben Dodson`
  4. `Aarush`
  5. `LJ`
- **6th name: `Tianna`.** Put it on the gold NAME PLAQUE under the DESERT mirror in the mirror room. The king labels what he steals, so every mirror has a plaque with the name of the reflection trapped inside. The desert one reads TIANNA, the next rescue. Make it readable:
  - in the 20.4-24.3 s desert push-in;
  - in one mirror-room wide;
  - in the shatter shot as a shard flies into it.
- Badge design: a gold-framed plaque on the chest, cream plate, big dark bold text (at least 6% of frame height in the close shots), centred.
- Mirror plaques use the same style.
- **The names are never spoken.**
- Badge shots: 78.5-84.2 s on the frozen lake (one clean badge per shot, or a slow pan with each badge large) and 97.5-100.4 s as they run out.

## SETS
- **The king's mirror room (new):** a huge throne hall (start from `../backlot/throne_hall/`) lined with giant gold-framed mirrors.
  - Each mirror glows with a different world: snow, desert (Ember Wastes mesas), forest (`forest_edge`), sea (`harbor` water).
  - Inside each one, a faint figure is trapped.
  - The throne is at one end, and there's a tall window overlooking the town lake.
- **The town:** Season 1's town square and lake (on `main` for Season 1, and `../backlot/town_square/`).
- **Mom's kitchen:** a small cosy cottage interior (`a1_*` cottage pieces).
- **The snow world:** `../backlot/mountain_pass/` plus `../backlot/snowy_village/` peaks, frost pines and a HUGE FROZEN LAKE (new) with clear ice and the six frozen inside.
- Light:
  - Mirror room: torchlight plus cool mirror glow.
  - Snow world: bright blue-white with gold sun breaking through.
  - The ending: cold.

## PHASE A: models, then approval stills (the Sky Knight process: Claude shows these to Jake)
Make 1080x1920 JPGs, no captions, cinematic light, and push them to `proofs/reflection-s2e1/approve/` on main with a `sheet.jpg`:
1. **cast-check:** kid, giant reflection (with crown and rarity tag), king with staff, Mom (fading hands), Mom's reflection, and the five reflections with badges.
2. **The mirror room:** a wide with the snow mirror and Mom's reflection behind the glass.
3. **The frost guard:** whole, next to the giant for scale.
4. **The avalanche catch:** the giant, one hand up, holding the avalanche; the kid tiny below.
5. **The frozen lake:** six reflections under clear ice, seen from above.
6. **The name-badge close shot** (readable).
7. **The shatter moment:** shards streaming into the desert, forest and sea mirrors.

**Then STOP and wait for Claude's go.** Jake is shown these first. Phase B starts only after the stills are approved.

## KLING (3 hero moments, same as Sky Knight; Claude makes the clips)
1. Early in Phase B, render three CLEAN 1080x1920 source frames: no text, brightness about 120-135, readable faces.
   - `hook-src.png`: the mirror-room frame 0 (Mom's reflection's hands on the inside of the frosty glass, the kid small in front, the giant behind him).
   - `avalanche-src.png`: the giant with one hand raised as the avalanche arrives, the kid tiny below.
   - `shatter-src.png`: the kneeling giant tipping into the snow mirror as the king's staff hits the glass.
2. Push them to `proofs/reflection-s2e1/kling/` on main and say so in this chat. Claude puts the clips in `reflection-s2e1/kling/` on scripts-inbox.
3. Cut them in:
   - hook at 0.0-1.5;
   - avalanche at 64.3-67.7;
   - shatter at 120.3-129.1 (mixed with your own shard shots).
4. Never use frames where a face or body warps.

## SOUND (real recordings only)
- `../sfx-bank/` plus your CC0 downloads, with a real sound on EVERY action: glass stretch, crown clunk, stomps, wind, the blizzard whoosh, avalanche rumble, ice cracking, chip-bag rip, the hug, shove, CRACK, the shatter, shards whooshing.
- Ambience beds: castle hall, blizzard wind, town.
- Voice on top, -14 LUFS, peaks under -1 dB, **no music** (Claude adds it).

## DELIVER to `ready/reflection-s2e1/` on main
- `notext.mp4` (1080x1920, 30 fps, 136.2 s plus a 1 s hold).
- `clean.mp4` with Cinema Saga captions.
- `cover.png`.
- `notes.json`.
- **Halfway**, push `proofs/reflection-s2e1/progress-30s.mp4` and say so in this chat. Don't wait; Claude sends notes if needed.
- Keep the 9-20% title band clear in the first 3 s. Claude adds the title "MY REFLECTION CAUGHT AN AVALANCHE." and the handle.

## Rules
- Kid-safe: nobody dies or bleeds. The fading is spooky, not scary-gory, and the shatter is magical glass, not violence to a person.
- Never invent people beyond the list above.
- Don't touch Roblox or Jake's other apps.
- No paid services (Claude handles Kling).
- Keep the PC's disk healthy.
- Before delivering, run your own checks:
  - brightness;
  - about 65-80 shots;
  - no frame-filling torsos and no cropped heads;
  - every line shown;
  - badges readable;
  - no frozen, blank or broken shots.
