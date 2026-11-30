# REPORT: skyknight phase A (models + approval stills)

Written by the coordinator from the builder's hand-back; the builder couldn't write .md files. Done 13:47 CT on 11-30, after about 1 h 50 min. Free disk was 1.1 GB, and the build folder is 30 MB.

## Stills
All in `approve/`, 1080x1920, with no captions:
- `01-chest`: closed chest in Town Square, with the cast around it.
- `01b-chest-open`: open chest with a light column.
- `02-weapons`: 5 loot cards with tags.
- `03-giants`: the giants on guard, with the orb and Remy.
- `04-kneel` (FRAME 0): Remy faces us holding the giant blade up through the split clouds; the giants kneel behind him.
- `05-orb` and `05b-orb-burst`.
- `06-wings`: Remy rising in armor and wings of light.
- `07-cast`: team photo.
- `08-pinned`: Gus pinned, with Tara's boots in a bush.
- `sheet.jpg`: all of the above on one sheet.

## Code
- Models: `models/src/sk_models.py` (procedural).
  - Chest: closed, open and shake.
  - Giants A and B: guard, awake, stomp, press and kneel, with eyes on or off.
  - Orb: calm, burst and gone.
  - Blade: normal or giant.
  - Armor and wings of light fit any Cast v2 person.
- Scenes and stills: `src/sk_scene.py` and `src/stills.py` (`python3 -I stills.py <id> [pv|mid]`).
- Renders: `src/finals.sh` runs them one Blender at a time, and `src/publish.py` grades them and makes the sheet.
- Cast: Remy = Hero kid (Storybook face), Tara = Girl hero (Anime Shine), Gus = Big kid (Sunny face, purple shirt), Pip = Bacon kid (Ink face, scaled 0.78).

## Builder unsure about
1. The giants are about 73 BU against a 95 BU bell tower. Fix: raise S_GIANT (now 7.0).
2. The press-pose arm is scaled 1.3x; hide that with a cut.
3. Frame 0 has Remy facing camera. An over-the-shoulder version is possible.
4. In 08, Gus is seen by head and arms only, and Tara by her boots only.
5. Saturation is 0.20-0.37 (grey stone) after a x1.45 grade; brightness is on target.
6. The wings are warm gold-white; any brighter and they blow out.

## Coordinator notes
- The chest is royal blue with gold trim, but the script says "golden chest". Asked Jake.
- The 06 wings read a little like peach scales; may need a cleaner light-feather look.
