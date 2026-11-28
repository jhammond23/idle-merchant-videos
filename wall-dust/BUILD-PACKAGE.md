# BUILD PACKAGE: MY FISTS TURNED THE KING'S WALL TO DUST (wall-dust)

**Jake approved the script in the app (Sat 11-28, 9:58 AM), and the voice is final.**
- It is Jake's first **Next part**: it follows our post "My Number Broke the King's Scale".
- It must stand alone. It mentions the first video once, in line 3.

**Who builds it (Jake's picks):** a Claude video builder (you, in the cloud) and Claude's model builder for the big models. The models land in `models/`.

**Edition: Flashloop sponsor.** You deliver the **clean** film. Claude makes the Instagram sponsor edition (v3 ending) and adds the music, so add neither. Keep `work/picture.mp4` (master picture, no audio) and `work/mix.wav` (voice + SFX).

## Format: still-frame film with Jake's style mix
**The cloud pipeline.** Every shot is a still render with 2D post-moves, faces that change expression on the stressed word, and mouths that move on spoken quotes.
- Reuse the Fake Power still-frame pipeline (`/tmp/claude-0/tv/fakepower/build/src/`, notes in its LOG.md) and the Lightning build (`/tmp/claude-0/tv/lightning/build/src/`, the newest copy of it).
- Work in `/tmp/claude-0/tv/wall/build/`.

**Jake's build style mix (picking it is his yes to these overrides, this film only):**
- **Base look, captions and sound: Torchlit Blocktale** (`/home/claude/styles/gneef-style/`, STYLE.md + pack/).
  - Captions: Torchlit (one white word at a time, Poppins Bold, thin outline, baseline y = 1330, 2-frame pop-in on the spoken onset).
  - **Light: this story is in DAYLIGHT** (Jake picked the Castle Courtyard by day). Use the style's palette and textures, but its day rig, not lantern dusk.
- **Cutting speed: Toybox Fable** (`/home/claude/styles/craftee-style/`, STYLE.md §5).
  - A hard cut about every 1.2 s, one picture per phrase, which is about 85 shots for 102 s.
  - Use `cut_plan(word_timings,'standard')` from its pack.
- **Camera moves: Bright Snap Cut** (`/home/claude/styles/bright-cut/`, pack README and STYLE.md catalogue).
  - Every shot gets one move: push or pull (about 18% a second, cut mid-move) or a sideways drift. The size changes at every cut.
  - Use a crash push on shock beats and a snap zoom on the transformations. Do them as 2D post-moves on oversized stills.
- **Transitions and effects: Bright Snap Cut** (`post_bright_cut.py`). Use them on actions, never at random:
  - one whip-blur frame into shot 1;
  - a white hit flash on each punch (lines 15, 21 and 24);
  - an impact shake on the boar hitting its back (16) and on the wall crumbling (22);
  - a power tint as the fists turn to stone (3 and 14).
- **Face styles (Jake picked 8):** Storybook, Sunny Block Folk, Inkface, Toybox, Classic Block, Anime Shine, Bold Comic Ink, Grown-up.
  - Use one face style per person for the whole film, with no two people side by side sharing a style.
  - Suggested: narrator Storybook; twin sister Anime Shine; the king Grown-up; the prince Bold Comic Ink; the low kids Toybox, Sunny, Inkface and Classic Block.
  - Faces are in `/tmp/claude-0/tv/fakepower/build/faces/` and `/tmp/claude-0/tv/lightning/build/faces/`.

## Files in this folder
- `wall-voice-final.mp3`: the final narration (Adam), already at final speed. **102.1 s**, -14.0 LUFS, md5 starts `94c82bd6`. Never re-voice or re-time it.
- `wall-lines.srt` and `wall-word-timings.json`: caption and word timings.
- `wall-script.txt`: the script, one caption line per line.
- `models/` (from Claude's model builder): `wall-models.blend`, `glb/`, `MODELS.md`, previews. Start with the shots that don't need them; swap them in as they land.

## Place (Jake's pick): the Castle Courtyard by DAY, from Claude's backlot
- The set: `/tmp/claude-0/backlot/castle_courtyard/castle_courtyard.blend`. Read BACKLOT.md and `source/backlot_api.py`.
  - Append the collection and use the DAY preset, the named cameras and the marks.
  - Call `use_texture_proxies()` after appending.
  - Dim any staff orbs.
- **The gate yard** = the courtyard. The model pack adds:
  - the king's wall (the yard's far side, built of hauled stone; it crumbles on line 22);
  - the iron gate the boar comes out of;
  - the king's tower balcony (use the courtyard's keep or tower for the king and the prince to look down from).
- Lines 1-5 (exposition) may cut to quick picture inserts: the king's scale, kids hauling stone, the sister with her stone.

## Cast (keep the first video's people, from Cast v2/v3; don't invent people)
| Who | Cast | Notes |
|---|---|---|
| **Narrator ("I")**, the small kid whose number broke the scale | Cast v2 Hero kid | Stone fists from the model pack on lines 14-24. Small, but the strongest. |
| **His twin sister** (she got a two) | Cast v2 Little sister | Same skin and hair as the narrator (they are twins). She hauls a stone; on line 23 she leads the kids out. |
| **The king** | Cast v2 King if the cast has one; otherwise the Lightning build's King or Fake Power's duke recipe (Villain body + crown + robe), with no new invented body | On his tower. Smug, then pale. Hauls stone at the end (line 31): give him a stone in his arms, a funny comeuppance. |
| **The prince** (scored nine hundred) | Cast v2 Rich kid in princely clothes, or Cast v3 `Rival Heir` | Laughs from the tower; mouth moves on line 8. |
| **The low kids** | Cast v3 Crowd Six + other Cast v2 kids | Pressed against the wall, carrying stones, then walking free. |
| **The war boar** | Model pack | |

## Scale (1 m = 3.3 BU)
- Hero kid 4.16 BU, sister about 4 BU (the twins are the same height; scale the Little sister up to match).
- **War boar: "as tall as a house"**, about 18-20 BU at the shoulder. The kids reach its knee.
- The king's wall is about 15-18 BU high.

## Frame 0 and the cover
- **The picture:** bright day in the castle courtyard. The small kid has both fists turned to gray stone, mid-punch, and the wall behind him is exploding into dust and flying blocks. The huge iron-armored boar is flipped in the rubble to one side. His twin sister and the low kids look on. The king's tiny shocked face is up on the tower. Low angle.
- **Title:** **MY FISTS TURNED THE KING'S WALL TO DUST**. White caps, black outline, "TO DUST" in the accent colour, in the 9-20% band. Handle `@idlemerchantrng` top left.
- **Timing:** frame 0 opens with the whip-blur and holds about 1.5 s under the title while line 1 starts.

## Shot list with final times (split each line into shots; these are the pictures to cover)
| # | Time (s) | Line | On screen |
|---|---|---|---|
| 1 | 0.00-4.57 | In this town, every kid steps on the king's scale at ten, and the number decides your whole life. | Frame 0. Then: the king's big scale (model) in the courtyard, a ten-year-old stepping on, the dial needle. |
| 2 | 4.80-8.42 | High numbers become knights. Under three, you haul stone for the king's wall. | A kid in shiny armor (high number). Cut: small kids hauling big stones toward a tall wall. |
| 3 | 8.66-12.38 | Ever since my number broke the scale, my fists turn to stone whenever I squeeze them. | Insert: the broken scale (snapped dial). Cut: the kid squeezes, and his fists turn to gray stone (power tint + snap zoom). |
| 4 | 12.60-15.28 | But my twin sister got a two, so she still hauls stone. | The sister carrying a big stone, a "2" on a tag. Sad face. |
| 5 | 15.46-18.99 | And nobody has ever seen the king's own number. He says it's too big to carve. | The king on his tower, smug, a blank plaque where his number should be. |
| 6 | 19.34-23.44 | This morning, the king locked every low-number kid in the gate yard, behind the wall they built. | Guards herding kids in; the iron gate and the wall around the yard. |
| 7 | 23.64-26.16 | "Let my war boar teach them their place," he said. | The king, **mouth moving**, cruel smile. |
| 8 | 26.40-31.03 | The prince, who scored nine hundred, laughed from the tower. "Stone haulers squeal the loudest." | The prince on the tower, a "900" sash or badge, **mouth moving**, laughing. |
| 9 | 31.27-34.13 | So I climbed the wall and dropped into the yard beside my sister. | The kid dropping down beside his sister. Determined face. |
| 10 | 34.37-36.40 | Then the iron gate groaned open. | Low angle: the iron gate swinging open, dark inside. |
| 11 | 36.62-39.44 | A war boar as tall as a house stomped out in iron armor. | Huge reveal, low angle: the boar stepping out, the kids tiny. Crash push. |
| 12 | 39.65-42.89 | Its tusks were iron spears, and smoke poured from its nose. | Close: iron spear tusks; smoke puffing from its nose. |
| 13 | 43.12-45.45 | It lowered its head at the low kids pressed against the wall. | The boar's head down, the kids pressed to the wall, scared faces. |
| 14 | 45.66-48.15 | I squeezed my fists until they turned to gray stone. | Close on the fists turning to stone (snap zoom + power tint). |
| 15 | 48.39-50.68 | When the boar charged, I punched its iron snout. | The charge. Then the punch on the snout (hit flash). |
| 16 | 50.86-53.82 | Its armor cracked like ice, and the boar skidded onto its back. | Cracks across the armor. The boar on its back, sliding (impact shake). |
| 17 | 54.03-55.36 | The whole yard went silent. | Wide: every kid frozen, mouths open. |
| 18 | 55.56-59.45 | But the king only smiled from his tower. "Lock the gate. Nobody leaves." | The king, **mouth moving**, smiling. The gate slamming shut. |
| 19 | 59.68-62.40 | Behind me, the boar was already rolling back onto its feet. | Over the kid's shoulder: the boar getting up. |
| 20 | 62.59-64.39 | So I turned to the wall the low kids had built. | The kid facing the huge wall. |
| 21 | 64.58-66.67 | I pulled back both stone fists and hit it. | Wind-up, then the double punch (hit flash). |
| 22 | 66.83-69.78 | The wall shook, cracked, and crumbled into a cloud of dust. | Cracks spreading; the wall collapsing in a dust cloud (impact shake). **Big moment.** |
| 23 | 69.99-73.25 | A road opened straight out of the gate yard, and my sister led the kids through. | The dust clearing: a road out; the sister leading the kids. |
| 24 | 73.49-75.82 | When the boar charged again, I flung it into the rubble. | The kid flinging the boar (hit flash); it lands in the rubble. |
| 25 | 75.98-78.30 | It stayed down, snoring like a thunderstorm. | The boar asleep in the rubble, snore puffs. Funny. |
| 26 | 78.56-80.21 | Then something glittered in the rubble. | A glint in the stones. |
| 27 | 80.40-83.94 | It was a stone tablet, hidden inside the king's wall all these years. | Hands pulling out the carved stone tablet (model). |
| 28 | 84.15-87.31 | Carved on it was the king's own number from age ten: one. | Close on the tablet: a big carved **1** and the king's crest. Crash push. |
| 29 | 87.55-89.29 | Lower than every kid he locked in. | The king on the tower, pale, shocked. |
| 30 | 89.51-92.03 | The low kids lifted it high, so the whole town could see. | The kids holding the tablet up; the town looking on. |
| 31 | 92.21-96.24 | So by his own rule, the king now hauls stone, and the low kids walk free. | The king carrying a stone, grumpy (funny). The kids walking out free. |
| 32 | 96.53-100.55 | Should the king haul stone forever? A, yes. B, one week is enough. | End screen. |
| 33 | 100.72-102.08 | Comment A or B. | End screen. |

## End screen (signature, over the final shot)
- **Printed question:** SHOULD THE KING HAUL STONE FOREVER?
- **Chips:** A: YES / B: ONE WEEK
- **Follow line:** FOLLOW FOR MORE "IN THIS TOWN"
- No Part 2 promise.

## Models (Claude's model builder, NOT you)
Brief: `models/MODELS-BRIEF.md`. They land in `/tmp/claude-0/tv/wall/models/`:
- the armored war boar (rigged, poses)
- the king's wall (crumble states)
- the iron gate
- stone fists
- the stone tablet with the number one
- the king's scale

Build the people, the set dressing and the effects yourself.

## Kid-safety picture rules
- Nobody is hurt. The boar is flipped and ends up snoring.
- The kids are scared but safe.
- The king hauling stone is a funny comeuppance.
- No blood, no fangs, no red eyes.

## Deliver
- **Files:** `/tmp/claude-0/tv/wall/build/out/wall-clean.mp4` (1080 x 1920, 30 fps, about -14 LUFS, under 25 MB), `wall-cover.png`, `wall-thumbnail.jpg`, `notes.json`. Keep `work/picture.mp4` and `work/mix.wav`.
- **Proofs first:** cast check to `proofs/cast-check.png` and frame 0 to `proofs/frame0.png`, then keep building.
- **Every-frame check before delivering:**
  - no pops
  - no edges showing from the post-moves
  - no frozen stretches longer than one shot
  - captions never empty while the voice runs
  - mouths closed when nobody talks
  - no mirrored text
