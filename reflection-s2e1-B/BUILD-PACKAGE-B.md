# VERSION B: new opening for "MY REFLECTION CAUGHT AN AVALANCHE." (A/B test)

**Jake (Wed 12-02, 13:40):** Version A is finished. For an A/B test he wants a second version that opens like Season 1 ("in this town, when you turn ten, your reflection climbs out of the lake"), because that is what grabbed people. In A, the giant doesn't appear until 32 s. In B he appears at about 2 s and is revealed in full by 10 s.

## What changes (and what doesn't)
- **Only 0.000-40.645 s is new.** From 40.645 s to the end (137.2 s), B is FRAME-IDENTICAL to your delivered A (main 7a3d930, `ready/reflection-s2e1/`). Reuse A's picture and effects from frame 1219 onward unchanged. The narration from 40.645 is the same A take at the same times.
- New voice: `voice-final-B.mp3` (136.2 s, -14 LUFS, the same Adam voice). It contains the new opener 0-40.40, a 0.245 s pause, then A's narration from A-time 40.645. Use `word-timings-B.json` and `lines-B.srt`. Never re-time it.
- Cut the join on a shot boundary at or just after 40.645 s ("He walked into the mirror, and it had to stretch." starts at 40.771). The jump into the mirror is a natural cut.
- Same title band rule: keep 9-20% clear for the first 3 s. Claude adds the title and handle again.
- Same standard as A: every shot instantly easy to understand, cinematic light, wides first, everything whole for scale, no cropped heads, Season 1 cast continuity.

## NEW OPENER, line by line (B times)
| B time | Line | Picture |
|---|---|---|
| 0.00-4.55 | In this town, when you turn ten, your reflection climbs out of the lake to protect you. | **KLING hook-B (frame 0):** the Season 1 LAKE at sunrise, the town and CLOCK TOWER behind. The water bulges and our giant crowned reflection RISES out of the lake, taller than the clock tower, with the kid tiny on the shore looking up (0.0-2.2). Then cut to a WIDE of the shore: a ten-year-old kid on his birthday, and his watery-blue reflection climbs out of the water like out of a pool and stands beside him, one hand on his shoulder ("to protect you"). |
| 4.77-6.86 | The number over its head is how rare it is. | Medium-wide on that kid and his reflection. The Season 1 rarity tag pops above the reflection's head ("1 IN 2"), and the camera eases up to it. |
| 7.16-9.77 | Most kids get one their own size. One in two. | WIDE along the shore: a row of kids, each with a same-size reflection, each with "1 IN 2" over its head. Pop the tags one after another on the beat of "One in two." |
| 9.98-11.82 | Mine was taller than the clock tower. | The big reveal, in full (use the later part of the Kling hook-B clip if it holds up, otherwise your own render): our kid on the shore, the giant crowned reflection standing up out of the lake, taller than the clock tower beside him. The other kids and their reflections lean back. Tilt all the way up. Hero light. |
| 12.02-13.23 | And it wore a crown. | Close on the gold crown glinting in the sunrise (sets up the crown gag). |
| 13.48-14.96 | One in ten million. | The Season 1 "1 IN 10,000,000" tag lands over his head. Every small reflection on the shore takes a step back. |
| 15.20-17.82 | But last night, the king took my mom's reflection. | NIGHT, a moonlit street outside Mom's cottage. The king (red robe, crown, staff) leads Mom's watery reflection away by the wrist, and Mom reaches after it from the doorway. Readable and sad, not scary. No new characters (king, Mom, her reflection only). |
| 18.03-20.05 | He locked it inside a mirror full of snow. | Reuse A's hook shot (Kling hook, A 0.0-1.5): Mom's reflection pressing her hands on the inside of the snowy glass. Or A 1.7-4.0. |
| 20.28-22.18 | Without your reflection, you fade. | Mom at her kitchen table, alone, turning slightly see-through (better than a stranger here: it's her). Or reuse A's fading villager (A 6.85-8.5). |
| 22.38-23.25 | Fingers first. | Reuse A's glass-fingers close-up (A 8.8-9.65). |
| 23.45-25.58 | This morning, Mom could only see seven. | Reuse A's kitchen shot (A 9.9-11.9): Mom holding up both hands, 7 solid and 3 see-through. |
| 25.83-29.69 | The king has a whole room of these mirrors, and nobody has ever come back out. | Reuse A's mirror-room crane reveal (A 18.0-20.1), then A's footprints-into-the-glass shot (A 24.5-26.2). |
| 29.95-32.50 | He pointed at the glass. "Go on. Go get her." | Reuse A (A 26.5-29.25). |
| 32.75-35.39 | He didn't even call his guards. That should have worried me. | Reuse A (A 29.5-32.1). |
| 35.66-38.20 | My reflection put his hand on the floor, like a step. | Reuse A (A 36.3-38.3). |
| 38.44-40.29 | You'd climb on, right? So did I. | Reuse A (A 38.6-40.5). |
| 40.645 → end | (unchanged) | A's frames, unchanged. |

## Kling (Claude makes the clip)
1. Render ONE clean 1080x1920 source frame, `hook-B-src.png`: no text, brightness 120-135. The Season 1 lake at sunrise, still water, the town and clock tower behind, the kid tiny on the shore, and the giant's crowned head and shoulders JUST breaking the surface (water streaming off the crown).
2. Push it to `proofs/reflection-s2e1-B/kling/` on main and say so in the Codex chat. Claude puts the clip in `reflection-s2e1-B/kling/` on scripts-inbox.

## Deliver to `ready/reflection-s2e1-B/` on main
- `notext.mp4` and `clean.mp4` (full 137.2 s, Cinema Saga captions on clean), `cover.png`, `notes.json`. No music.
- **Halfway check:** push `proofs/reflection-s2e1-B/progress-B.mp4` (the new 0-41 s only) and say so in the chat. Don't wait for Claude.
- Don't touch `ready/reflection-s2e1/` (A is final).
