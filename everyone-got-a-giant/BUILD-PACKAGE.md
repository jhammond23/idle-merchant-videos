# BUILD PACKAGE: EVERYONE GOT A GIANT. I GOT A HAND. (Part 1)

**Builder:** a NEW Codex chat on Jake's PC, **GPT Astra 6.2, Extra High**. Jake picked Astra for this one because he thinks it has the most potential. Give it full attention.

**Jake has approved:**
- the script and the voice: `voice-final.mp3`, 169.7 s, one ElevenLabs take. Never re-voice it or change its timing.
- a full start-to-finish build: no waiting for approvals. Claude reviews your stills and proofs, and you fold in any notes Claude sends.

**One builder:** you build this film start to finish, including every fix.

## Files in this folder (scripts-inbox `everyone-got-a-giant/`)
- `voice-final.mp3`: the final narration.
- `word-timings.json`: every word, in seconds of the final mp3.
- `lines.srt`: one cue per sentence.
- `script.txt`: the script.

## Style: CINEMA SAGA, full animation, at the Sky Knight quality bar
- Style guide: `../styles/cinema-saga/STYLE.md`. Your Sky Knight and Giant Knelt projects are the quality reference.
- About one shot per second. **Every shot shows exactly what the voice is saying at that moment, so a 3rd grader understands it with the sound off.**
- Light: cinematic rim light, haze, god rays, bloom and dust motes; deep, saturated colour; one strong light source with real shadows.
  - Day shots: mean brightness 110-135, never murky.
  - Night shots: warm candle and window light against blue snow, with faces always readable.
  - Banned: pastel, flat daylight, washed-out colour.
- Creative cameras: crash zooms, whip-pans, follow-cams, low hero angles, and HUGE scale shots for the giants. Never repeat flat medium shots.
- Giants are fast, heavy and epic: dust, snow and stones fall off them when they move. Never slow and calm.
- Lived-in world: crowds, banners, props and things in the foreground.

## CAST (required: Studio Bible rules)
- **People come ONLY from the house cast.** Rounded heads; no square-headed or new people. If you need someone who isn't listed here, ask Claude.
- **Jake wants the NEW WARDROBE OUTFITS:** append from `../cast-v2/cast-v2-wardrobe.blend`. Collections are named `Cast v2 | <Name> | <Outfit>` (see `../cast-v2/WARDROBE.md`). For anyone from Cast v3, use `../cast-v3/cast-v3.blend`.
- **Hats and crowns are already fitted.** To resize a character, scale its root, never the hat.
- **Expressions:** use the face expression sets so every face fits its moment.
- Mouths move only on the spoken quotes.

| Story role | House character | Outfit |
|---|---|---|
| **Pim** (hero, short; ages 12-15, same model) | Cast v2 Hero kid | Adventurer. He is the lead: give him a light on his face and make sure nobody near him wears the same outfit. |
| **Baby Pim** (8-19 s only) | A blanket bundle prop with the Hero kid's head, scaled down | none |
| **Nell** (the kind friend) | Cast v2 Girl hero | Adventurer |
| **Otto** (best friend, taller and braver; he betrays Pim at the end) | Cast v2 Big kid | Adventurer (red flannel) |
| **Dad** (makes boots for giants) | Cast v3 The Master Smith | his own outfit, leather apron |
| **Queen Maren** | Cast v2 Queen | Royal (red velvet, ermine cape, crown) |
| **The other kids** on knocking day | Cast v2 Newbie, Bacon kid, Rich kid, Little sister, Slender teen, plus Cast v3 Crowd Gasper | a mix of Basic and Adventurer; no two neighbours dressed alike |
| **Crowds** (parade, town) | Cast v3 Crowd Six (Pointer, Belly-laugher, Whisperer, Gasper, Cheerer, Bread-dropper), plus the Cast v2 Goofy guard and Knight as guards | a mix |

Push `proofs/everyone-got-a-giant/cast-check.png` (the cast side by side, in their outfits) first, then keep building.

## PLACES: reuse our existing sets
- **Backlot sets:** on scripts-inbox under `../backlot/`. Read `BACKLOT.md` for each set's cameras, marks and light presets, and load them through `source/backlot_api.py`. The sets used here:
  - `mountain_pass/`: knocking day, the snoring mountain, the climb, the cliff top.
  - `snowy_village/`: the boot house, and the night on the roof.
  - `town_square/`: the friends scene.
  - `harbor/`: the Giants' Parade.
  - `castle_courtyard/`: the queen and Old Tor; the castle with the mountain behind it.
  - `forest_edge/`: the wagon in the footprint.
- **House world models on Jake's PC** (`C:\Users\jake2\Downloads\roblox\buildDefend\assets\`):
  - `last-caravan-environment\area1-20261030-r003-textured\a1_*.glb`: town buildings, lamps and market stalls.
  - `frostpeak-20261030-r001\fp_*.glb`: snow peaks and frost pines.
  - The covered wagon: `last-caravan-art-overhaul\20261030-textured-all\caravans\exports\V11-textured.glb`.
  - Trees and rocks: `pine_a`, `oak_b`, `rock_low`, `talus_cluster` and others (search for `<name>.glb`).
- **New props** (build these):
  - The **boot house**: a giant's leather boot turned into a cosy home, with round windows, a chimney and a door in the heel.
  - **The giant glove**: a giant's left leather glove about the size of a wagon cover. It hangs on a wall hook with an EMPTY hook beside it.
  - A **giant's footprint dent** in the forest road.
  - A **pie**, a **fishing net** and a **rope**.

## THE GIANTS: all new models (Jake OK'd new giants)
| Giant | Look |
|---|---|
| **Lefty** | A grey stone LEFT HAND, as tall as a house, with moss and little ferns on the wrist. It walks on its fingertips like a crab and waves. It has no face, so all its emotion comes from finger poses: shivering, curling around Pim, pointing, patting too hard. Cute and loyal. |
| **Mount Hobb** | A whole snowy mountain behind the castle that is secretly a sleeping giant: a face in the rock (closed eyes, a nose cave, pine trees for a beard), shoulders and knees. Its LEFT ARM ENDS AT THE WRIST. It uses the SAME grey stone and moss as Lefty, so build the two together. At the end it SITS UP: snow avalanches off, pines tilt and the castle shakes. |
| **The Wreck Giant** | A giant built out of shipwrecks: ship masts for fingers, hull planks and barnacles, torn sails hanging off his shoulders like a cape, and a ship's lantern glowing in each eye. Taller than the lighthouse, with seawater pouring off him. Scary-awesome, not gory. |
| **Old Tor** (the queen's giant) | A giant knight in gold armour with a crown on his helmet, twice as tall as the castle wall, with eagles nesting on his shoulders. He has huge bare feet ("Dad never made boots for him"). In the flashback, he is a goat-sized little giant standing next to a young queen. |
| **Nell's giant** | A round, friendly green giant made of moss, with birds living in it. |
| **Otto's giant** | A blocky stone giant with snow on his shoulders, like a walking cliff. |
| **The other kids' giants** (6) | Reskins of Cast v3 **The Boss Giant**: tall ones and short ones, each a different material. |

## PHASE A: models, then stills (1080x1920 JPG, no captions) to `proofs/everyone-got-a-giant/approve/` on main
- `cast-check.png`
- One still each:
  - Lefty: waving, walking on its fingers, and curled around Pim.
  - Mount Hobb: asleep, and sitting up.
  - The Wreck Giant.
  - Old Tor: present day, and the goat-sized flashback.
  - Nell's and Otto's giants.
  - The boot house, inside and outside.
  - The glove on its hook.
- `sheet.jpg` with all of the above.

Push the stills, then **keep going into PHASE B without waiting.** Claude reviews them and sends notes only if something must change.

## PHASE B: the film
1. **Full animation:**
   - Nothing frozen: crowds react, banners and snow move, giants move with weight.
   - Lefty is always doing something with its fingers.
2. **Sound:**
   - Real recorded CC0 sound only (the sfx-bank plus your own Sky Knight recordings), with layered location beds and hits on the big moments: the ground cracking, the knocks, the pats, the drums, the sea standing up, the rope going tight, the mountain sitting up.
   - Mix to -14 LUFS, peaks under -1.5 dB, and **NO music** (Claude adds the music).
3. **Captions:** big, white, centred, with red key words (the same as Sky Knight), in `clean.mp4` only.
4. **Deliver** to `ready/everyone-got-a-giant/` on main:
   - `clean.mp4` (with captions)
   - `notext.mp4` (no captions)
   - `cover.png`
   - `notes.json` (checksums)
5. **Keep the 9-20% title band clear in the first 3 s.** Claude adds the title, the handle and the finishing.
6. **Check every frame yourself** against the Quality Checklist before delivering.

## Kid-safe
- Nobody is hurt, and nobody falls.
- The net never drops; the kids just dangle in it.
- The Wreck Giant scoops people up and threatens; he never harms anyone.
- The pats are cartoon-funny: Pim pops back up fine.
- The queen is proud and cold, not monstrous.
- Otto's betrayal is shown by a rope and a smile only.

## Shot list (final voice times, in seconds)
| Time | Line | Picture |
|---|---|---|
| 0.0-2.9 | "In my kingdom, every kid gets a whole giant." | Frame 0 is the hook picture: Pim on the mountain pass, a sea of giants towering behind other kids. Fast cuts of giants standing up beside kids. |
| 3.1-6.6 | "But I got 5 fingers… Just fingers." | Crash zoom to Pim: a giant stone hand rises beside him and waves. Hold on Pim's flat face. |
| 6.9-8.0 | "So let me start from the beginning." | Whip-pan or rewind into the past. |
| 8.3-14.2 | wagon in a footprint; "a glove and me" | Forest road: the covered wagon tipped in a giant footprint dent. Dad finds a giant glove and a baby bundle. |
| 14.4-15.6 | "He picked the glove up first." | Dad hauls up the glove, delighted; the baby sits forgotten (comedy beat). |
| 15.9-18.9 | cradle / "Me?" / thumb | A normal baby in a cradle, then baby Pim asleep inside the glove's thumb. |
| 19.1-22.0 | "They named me Pim… so am I." | Little Pim next to huge Dad; a measuring mark on a door shows Pim tiny. |
| 22.2-24.4 | boots for giants, lived in one | The boot house in the snowy village; a pan up the giant boot with smoke from its chimney. |
| 24.7-28.0 | Dad oils the glove; "It had no pair." | Night, lantern light: Dad oils the glove on its hook. Push in on the EMPTY hook beside it. |
| 28.3-30.2 | stared at the mountain | Dad at the window; through it, the castle and the big snowy mountain behind it. Hold. |
| 30.5-33.8 | the queen and Old Tor | Castle courtyard: Queen Maren and towering Old Tor, eagles on his shoulders. Low hero angle. |
| 34.1-36.0 | "started out goat-sized" | Storybook-style flashback: a goat-sized Old Tor next to a young queen. |
| 36.2-38.8 | "I wanted to be just like her" | Little Pim gazing up, Old Tor reflected in his eyes. |
| 39.1-40.5 | "Dad never made boots for him." | Old Tor's huge BARE feet stomp by; Dad turns away. |
| 40.7-46.2 | turn 12; knock, and a giant stands up | Mountain pass, knocking day: crowds, banners. A kid knocks three times and a giant bursts out of the ground. |
| 46.4-50.5 | tall one guards the queen / short one reaches shelves | A tall giant salutes the queen. Then a short giant fetches a jar off a high shelf (comedy). |
| 50.7-52.7 | 9 of us turned 12 | A line of 9 kids, Pim last and smallest. |
| 53.0-56.3 | Nell's moss giant; she waits for me | Nell's moss giant rises, birds fly out. Nell turns and waits for Pim with a smile. |
| 56.5-59.3 | Otto's snowy stone giant | Otto's giant bursts up in a spray of snow; Otto flexes. |
| 59.5-62.5 | "Eight knocks, eight giants. Then came mine." | A quick montage of 8 giants rising, then everyone turns to Pim. He knocks. |
| 62.7-67.0 | ground cracks; five stone fingers | The ground splits under Pim. FIVE stone fingers rise, tall as trees: low angle, huge scale, dust. |
| 67.3-71.7 | nothing else; nobody clapped; the hand waved | A wide shot: only the hand. A silent crowd. The hand waves. Pim's face drops. |
| 71.9-75.1 | "My dream… It ended at the wrist." | Old Tor far away, then a cut to the wrist stump at ground level. |
| 75.4-79.2 | alone in the boot; cried | Night in the boot house: Pim alone, then the candle goes out. |
| 79.4-80.7 | "Then, something knocked." | Darkness. KNOCK, KNOCK, KNOCK on the roof. |
| 80.9-85.8 | the hand, shivering on the roof | Pim opens the roof hatch: Lefty is on the snowy roof, shivering, with fingertip tracks in the snow behind it. |
| 86.0-88.0 | "curled around me like I was its giant" | Lefty curls gently around Pim; warm light. |
| 88.2-91.4 | the pat, into the snow | Pim pats a finger; Lefty pats back and Pim goes into the snow up to his chin (comedy). |
| 91.7-92.7 | "I named him Lefty." | Pim pops out of the snow and grins; Lefty waves. |
| 93.0-96.9 | sunrise; "Whoa, he waves!" | Town square at sunrise: Nell gasps happily as Lefty waves. |
| 97.2-103.5 | Otto: "cheer up… eagles nest on him" | Otto's arm round Pim; a cutaway to Old Tor with eagles. |
| 103.8-108.3 | Otto taller and braver; pulled me out; "I'm right behind you." | Otto pulls Pim out of a snowdrift and says the line (plant his rope and knot: Otto coils a rope on his shoulder). |
| 108.6-112.4 | the pie | Otto hands over a pie; Lefty pats it flat; pie everywhere. |
| 112.7-118.3 | age 14: pointing; climbed; snoring | Lefty points at the mountain behind the castle. The kids climb it, hear deep snoring, and warm wind blows out of a nose-shaped cave. They back away. |
| 118.5-122.2 | age 15, the Giants' Parade at the harbor | Harbor festival: drums, banners, giants marching, boats. The kids are a little older. |
| 122.4-127.7 | the job; bowing; patted flat | Pim bows to Lefty to practise; Lefty pats him flat as a pancake (comedy). |
| 127.9-132.4 | "the sea stood up. A giant made of shipwrecks." | The harbor water rises into the Wreck Giant, taller than the lighthouse, sails flapping. HUGE shot. |
| 132.6-136.8 | scooped up everyone; Nell; climbed Mount Hobb | His mast-fingers scoop people into a fishing net, Nell among them. He climbs the mountain behind the castle. |
| 137.1-141.9 | Otto grabs my sleeve; we ran; Lefty galloped | Otto grabs Pim's sleeve; they run uphill. Lefty gallops on its fingers with the kids riding it. |
| 141.9-145.9 | queen and Old Tor wrestling; "Nell, hold on!" | Cliff top: Old Tor wrestles the Wreck Giant; the queen commands. Pim shouts. |
| 146.2-152.0 | the net over the cliff; let go | The net dangles over the cliff from a mast finger, the kids inside. He shakes it, threatening. |
| 152.2-156.7 | I climbed out along Lefty's finger; reached for the net | Lefty stretches out over the edge; Pim crawls along a finger and reaches for the net, inches away. |
| 156.9-160.1 | a rope goes tight; Lefty slides backwards | A rope snaps tight around Lefty's wrist and drags it back; Pim holds on. |
| 160.3-163.3 | tied; I knew that knot; I looked back | A close-up on the knot (the same knot as Otto's rope). Pim turns. |
| 163.5-166.1 | "My best friend held the rope, smiling at the queen." | Otto holds the rope and smiles at the queen; the queen nods back, cold. |
| 166.3-169.7 | "the mountain sat up, missing a hand." | FINAL: the ground heaves. A huge wide shot: Mount Hobb SITS UP under them, avalanches pouring off. Its stone face opens its eyes, and its LEFT ARM ENDS AT THE WRIST. Hard cut at 169.7. |
