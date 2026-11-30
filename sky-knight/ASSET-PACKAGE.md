# ASSET PACKAGE (phase A only): MY SWORD WAS TOO BIG FOR THE CHEST (skyknight)

**Jake approved the script out loud on Mon 11-30, 11:54 AM. The voice is final (121.7 s): `skyknight-voice-final.mp3` in this folder. Never re-voice it.**

**This job is MODELS ONLY.** Jake wants to approve every model before any video is built.
1. Build the assets below.
2. Render the approval stills.
3. Write `REPORT.md`.
4. **STOP.**

Do not build shots, do not cut a film, do not render animation.

**The bar is high.** Jake (11-30): "The script is great, so the visuals and animations have to be top tier, or people leave." This is a new story-first style (Skeleton C in the project doc claude/HIT-TEMPLATE.md), and its first video, about 2 minutes long. Spend the effort on how things look.

## Where to work
- Work folder: `/tmp/claude-0/tv/skyknight/build/`, with `src/`, `models/` and `approve/`. Log as you go in `build/LOG.md`.
- **ONE Blender process at a time** (we had OOM kills from parallel Blenders). Kill only your own PIDs.
- **Disk is tight (about 1 GB free).** Render stills only, keep `.blend` files lean, delete your temp frames, and never fill the disk.
- Reuse the newest pipeline and look:
  - `/tmp/claude-0/tv/dudegg/build/src/` + its `LOG.md` (the newest build: cast import, faces, house look, lighting);
  - `/tmp/claude-0/tv/oath/build/src/` (stone giant / kneel work);
  - the backlot: `/tmp/claude-0/backlot/BACKLOT.md`, `source/backlot_api.py`, sets `town_square/` and `sky_isles/`, previews in `previews/`.
- Do not touch Jake's PC, Roblox Studio or any posting tool.

## Look: HOUSE LOOK (claude/STUDIO-BIBLE.md)
- Bright daylight and strong colour, with average brightness about 135-155 / 255.
- Our blocky Roblox-like characters with Cast v2/v3 faces.
- Clean, chunky, readable shapes at phone size. Every asset must read in one glance on a phone.

## The assets

**1. The golden chest** (in the middle of Town Square)
- A giant ornate treasure chest, taller than a grown man, set on a stone platform. It is gold with big gems and has a warm glow leaking from the seam under the lid. It must be the clear centre of the square.
- States: closed; lid open with a beam of light pouring up; a "shaking" pose (slightly tilted, lid rattling, dust).

**2. The weapons**, each sized for a 10-year-old's hands
- **Common: Pip's slingshot.** Plain wood with a leather band. It reads grey/plain.
- **Rare: Tara's wind bow.** Teal-green, elegant, with swirling wind ribbons around it.
- **Epic: Gus's stone fist.** A chunky rock gauntlet with purple crystal veins, oversized on his arm.
- **Mythic: Remy's handle.** A plain, worn sword hilt with NO blade. It is simple and a little sad-looking, with a faint warm glow in the grip.
- **The blade of light.** A blade of pure white-gold light coming out of that handle, with a soft bloom. Make two versions: normal sword length, and the GIANT version that shoots past the clouds, longer than the whole town (huge scale contrast with the small kid).

**3. Two stone giants** (on the highest Sky Isle, one each side of the orb)
- Carved stone knights as tall as the town's bell tower. They are blocky and chiselled, with mossy grey stone blocks, a carved helmet and stone sword or shield. Their eye slits glow warm gold when awake.
- Blocky shapes, so they should look GREAT.
- Poses:
  - asleep/standing guard (eyes dark);
  - awake (eyes lit, dust falling);
  - stomping forward;
  - one with an open stone hand pressing down (it pins Gus flat; Gus is unhurt and grumpy);
  - **KNEELING**: one knee down, head bowed, a dust burst at the knee, stone grinding.

**4. The orb**
- A glowing sky-blue and gold orb floating above a carved stone pedestal on the highest Sky Isle.
- States: calm glow; bursting into a thousand sparks.

**5. Armor and wings of light** (on Remy)
- Sparks swirl around Remy and become glowing armor of light: simple plate shapes, gold-white glow.
- Two HUGE wings of light (feathered, glowing, wider than the giants' shoulders) unfold from his back.
- Show him rising off the ground with the giant light blade.

**6. The cast** (Cast v2/v3; don't invent new people)

| Who | Cast | Notes |
|---|---|---|
| **Remy** (narrator "I"), 10 | Cast v2 Hero kid | Small, determined. |
| **Tara** | Cast v2 Girl hero | Carries the wind bow. |
| **Gus** | Cast v2 Big kid | Wears the stone fist; cocky but friendly. |
| **Pip** | a small Cast v2/v3 kid | Carries the slingshot. |
| **Town crowd** | Cast v3 crowd | Laughing, then looking up. |

## Approval stills to render
- Render at **1080x1920**, house look, no captions or titles.
- Put them in `build/approve/`:
  1. `01-chest.png`: the golden chest in sunny Town Square with the crowd around it (closed), plus `01b-chest-open.png` (lid open, beam of light).
  2. `02-weapons.png`: all four weapons plus the normal-length light blade, lined up on a clean bright backdrop. Add the tier tags with `python3 /tmp/claude-0/tv/tags/tag.py <common|gold|rainbow> "<TEXT>" out.png 600`: COMMON (common style) slingshot, RARE bow, EPIC fist, MYTHIC handle (rainbow).
  3. `03-giants.png`: both stone giants standing guard on the highest Sky Isle with the orb on its pedestal between them, and Remy small in front for scale.
  4. `04-kneel.png` (**frame 0 candidate**): both giants KNEELING to small Remy, who holds the GIANT blade of light up past the clouds, in bright daylight with clouds split by sunlight. This is the scroll-stopper. Make it stunning.
  5. `05-orb.png`: the orb close up, plus `05b-orb-burst.png` (sparks bursting).
  6. `06-wings.png`: Remy in armor of light with huge wings of light, rising, giants kneeling below.
  7. `07-cast.png`: Remy (handle), Tara (bow), Gus (stone fist) and Pip (slingshot) side by side, faces readable.
  8. `08-pinned.png`: a giant's stone hand pinning Gus flat (funny, unhurt), Tara tumbling into bushes.
  9. `sheet.jpg`: a contact sheet of all of the above (small, under 1 MB).

## Kid-safety
- Nobody gets hurt. Gus is pinned but fine (grumpy face), and Tara lands in soft bushes.
- The giants are majestic, not scary-gory.

## Report
Write `build/REPORT.md` with:
- each still's path and one line about it;
- anything you're unsure of;
- the time spent.

Then STOP. Claude sends the stills to Jake, and the film is built only after his yes.

## The script (final)
See `skyknight-script.txt` and `skyknight-lines.srt` (final timings) in this folder.
