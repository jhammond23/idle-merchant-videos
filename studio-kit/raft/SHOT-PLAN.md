# FISH FOOD (The Raft): SHOT PLAN (builder, 12-11)

- **Voice:** `v1/pkg/ff/ff-voice-final.mp3`, 88.46 s (last word ends 88.52). Every cut sits on a word start from `ff-word-timings.json`.
- **56 shots, s601-s656 (s656 plays before s655), average 1.58 s.** `times.txt` = `n t0 t1` with 0.5 s head and tail (s601 starts at 0).
- **Peaks:** frame 0 (s601), the eye (s615-617, 18.6-23.0 s), the eruption (s635, 53.6 s), the sea standing up (s641, 63.7 s, share moment), the colossal (s652-655).
- **Beat of stillness:** s640 holds on the grown hero's face for the 0.8 s pause after "others." Then s641 hits.
- **Lip sync (lipgen):** the captain "You were the weakest!" (59.13-60.19), the hero "I was," (60.42-61.12) and "You should meet the others." (61.78-62.84).

## The world (all new, built in code; nothing reused from the opening reappears except the deliberate mirror kick)
| Set | Where (studs) | Look |
|---|---|---|
| Festival harbor "Saltmere": stone quay, long plank pier, fishing boats, terracotta town on the slope, the palace balcony | pier tip (64000, 0, -1850), quay z -2050, balcony (63790, 34, -2118) | `ff_gold` warm saturated afternoon, bunting and pennants everywhere |
| Open sea, day drift | anywhere south of the pier | `ff_gold` -> `ff_sunset` time-lapse |
| Night sea (deep hole for the underwater shots) | (61000, 0, -300), water to y -160 | `ff_night` cool blue, huge moon, glowing eye |
| Underwater | below the night raft | `ff_under` |
| The island: crescent beach, green peak, lagoon open to the north, driftwood village, raft fence | island (64000, 0, 1250), lagoon (64000, 0, 1060) | `ff_dawn` golden-pink, then `ff_sunset` for the training silhouette |
| Fog return | south of the harbor looking north | `ff_fog` grey-white |
| Armada day | the bay in front of the harbor | `ff_clear` bright clear day |
| The colossal rise | (64250, 0, 2900), behind the island seen from the harbor | `ff_storm` green sky only behind the rise |

## Cast
- **Hero (kid):** Cast.Hero, skinny, patched tunic and trousers, rope belt, barefoot look; HeroFaceKit faces (overlooked, hurt, shocked, determined).
- **Hero (5 years later):** same face (HeroFaceKit `determined` / `winning`), scaled taller; shell pauldron, rope belt, sea-blue sash with FISH FOOD painted on it, wind-swept hair.
- **Captain's son (boy):** smug kid in a captain's-blue tabard with gold trim; holds a big iron nail to carve. **Grown captain:** same face, captain's long blue coat, gold buttons, tricorn hat; ends with seaweed on his head.
- **The king:** Cast.King on the palace balcony (laughing s610, laughing again in s633, frozen mid-laugh s642).
- **Town:** 80+ townsfolk on the quay and pier (all Cast townsfolk/kids, varied outfits), animated by Motion.crowd (laugh, gasp).
- **Island riders:** kids of every age and grown-ups who were once the weakest kids, in island gear (shell necklaces, headbands, rope belts).
- **The first exile:** a tiny old man with a long white beard (OldSage) standing on the colossal's head.
- **Serpents:** textured sea serpents (generated meshes) in teal, coral, gold, deep green, pearl, plus the hero's sapphire serpent (biggest, gold crest, glowing aqua freckles, white lightning mark on the snout) and the colossal deep blue-black cyclops with ONE glowing eye. FISH FOOD war paint on every serpent's neck at the end.

## Shots
| # | In-out (s) | Words | On screen | Camera and why | Light | Sound |
|---|---|---|---|---|---|---|
| 601 | 0.00-0.92 | In this town, | FRAME 0: the grown hero stands on his sapphire serpent's head; behind him hundreds of serpents rise from a wall of sea under a blazing sky. Title THEY CALLED ME / FISH FOOD in the 9-20% band (post). | Low angle up past the serpent's snout: the payoff promised before the story starts. | ff_f0 | intro ding |
| 602 | 0.92-2.04 | the weakest kid gets | The festival harbor: bunting, flags, the whole town packed on the quay and pier. | High crane wide over the bunting, sinking: we feel the size of the town's party. | ff_gold | crowd murmur, gulls |
| 603 | 2.04-3.75 | pushed out to sea on a raft. | The long pier: the crowd on both sides, a tiny raft at the very end with the kid on it. | Low over the water toward the pier tip, push in: the raft is tiny against the crowd. | ff_gold | |
| 604 | 3.75-5.33 | This year, it was me. | The kid on the raft, hugging his knees, patched clothes, looking up (overlooked face). | Slow push to a close-up from slightly above: we look down on him like the town does. | ff_gold | music drops to a single note |
| 605 | 5.33-6.17 | The captain's son | The smug boy in the blue tabard, iron nail in hand, smirking. | Low angle up at him against the bunting: he is the big man here. | ff_gold | |
| 606 | 6.17-8.15 | carved two words into my raft. | Insert: the nail scrapes letters into the raft planks, wood curls fly. | Macro over the planks tracking the nail: we watch the insult being made. | ff_gold | scrape |
| 607 | 8.15-9.05 | Fish food. | Top-down: FISH FOOD carved big and rough across the raft, the kid's bare feet at the edge. | Straight down, words fill the frame: the signature reveal of the insult. | ff_gold | |
| 608 | 9.05-10.81 | Then he kicked my raft off the dock, | The boot shoves the raft; it slides off the pier end and splashes, drifting away. | Low angle from the water line at the pier tip: the boot looms. (Mirrored exactly in s632.) | ff_gold | thump, splash |
| 609 | 10.81-12.40 | and the whole town laughed. | A wall of laughing faces along the quay, fingers pointing. | Whip pan from the boot to a long lens along the crowd: pressure of a whole town. | ff_gold | big laugh |
| 610 | 12.40-13.50 | Even the king. | The king on the palace balcony, head thrown back laughing, crown, banners. | Snap zoom up to the balcony: the highest person laughs hardest. | ff_gold | king's laugh on top |
| 611 | 13.50-15.11 | For two days, I drifted. | Time-lapse: the raft a speck on an endless sea, sun arcs to sunset, gulls pass. | Huge top-down that rises: he is alone. | ff_gold -> ff_sunset | wind, waves |
| 612 | 15.11-16.10 | On the third night, | Night: glassy moonlit sea, a giant moon on the horizon, the raft a black silhouette in the moon path. | Wide at water level: calm before the shadow. | ff_night | silence, low drone |
| 613 | 16.10-17.65 | a shadow bigger than the harbor | Top-down: a colossal dark shape slides under the moonlit speck. | Top-down, the camera holds still while the shape crosses: scale and dread (awe). | ff_night | sub rumble |
| 614 | 17.65-18.58 | slid under me. | A dark ridge of fins breaks the glassy water beside the raft; the raft rocks. | Water-level close by the raft edge: it is RIGHT here. | ff_night | water swell |
| 615 | 18.58-20.69 | Then an eye opened under the water. | Underwater: the raft's silhouette against the moonlit surface; below it a golden eye the size of a house opens. | Underwater looking up: we are in the serpent's world now. FIRST JAW-DROP. | ff_under | deep tone, eye "open" swell |
| 616 | 20.69-21.32 | It was bigger | The kid's face lit gold from below, eyes wide. | Close-up from the water's edge looking up at him: the light tells us what he sees. | ff_night | |
| 617 | 21.32-22.98 | than my raft. | Top-down: the tiny raft sits on the glowing pupil, the iris spreads far beyond it. | Straight down: the line made visual (raft smaller than the eye). | ff_night | |
| 618 | 22.98-24.38 | The serpent didn't eat me. | The head breaks the surface with the raft balanced on its snout, water pouring off. | Low angle from the water: a kid on top of a monster. | ff_night | surge, cascade |
| 619 | 24.38-26.35 | It lifted me up, raft and all, | The serpent's neck rises 60 studs out of the sea, the tiny raft on top, framed by the giant moon. | Wide, the moon behind: an iconic silhouette. | ff_night | swell |
| 620 | 26.35-27.93 | and carried me to an island. | Speed past sea stacks, spray; dawn glow and the island ahead. | Chase cam alongside the neck: motion and hope. | ff_night -> ff_dawn | wind rush |
| 621 | 27.93-29.87 | On the beach were hundreds of kids. | Dawn reveal: the green peak, golden crescent beach crowded with kids, driftwood village. | Big crane down out of the pink sky to the beach: a new world. | ff_dawn | awe chord |
| 622 | 29.87-32.62 | Every weakest kid this town ever pushed out. | A line of faces of every age: little kids, teens, grown-ups who were once the weakest, all grinning. | Dolly along the line: the numbers grow with every face. | ff_dawn | |
| 623 | 32.62-34.63 | All of them riding sea serpents. | Dozens of serpents surface across the lagoon at once, each with a rider standing on its head. | Wide lagoon, heads rising in a wave toward camera. JAW-DROP 2. | ff_dawn | wave of splashes |
| 624 | 34.63-36.18 | And every raft on that beach | The raft fence: hundreds of old rafts stacked upright along the beach top, carved letters on each. | High wide along the fence: scale of the exiles. | ff_dawn | |
| 625 | 36.18-37.90 | said the same two words. | Macro: FISH FOOD carved in many different hands (marker, scratch, neat, childlike), old and new wood. | Slow tracking close-up, rack focus between rafts: each one a different kid. | ff_dawn | |
| 626 | 37.90-39.36 | They taught me everything. | A grown rider on a teal serpent shows the kid how to stand, arms out. | Medium two-shot on the serpent heads in the lagoon: the teacher and the student. | ff_dawn | |
| 627 | 39.36-41.09 | How to stand on a serpent's head, | The kid wobbles on his serpent's head, arms windmilling. | Low angle, Dutch tilt that wobbles with him: comic tension. | ff_dawn | |
| 628 | 41.09-42.00 | and how to fall off | He topples off: big comic SPLASH. | Wide, locked: the gag lands. | ff_dawn | splash gag |
| 629 | 42.00-43.45 | and climb back on. | He climbs back up, stands tall on the head at sunset, arms crossed: hero silhouette. | Low angle into the sunset: the first hero image of him. | ff_sunset | music lift |
| 630 | 43.45-44.50 | Five years later, | Fog: the grown hero on his huge serpent glides through grey-white fog. | Rear rider shot behind his shoulders: he is bigger now. | ff_fog | fog horn |
| 631 | 44.50-47.04 | I came home on the day they pick the weakest. | The home harbor emerges from the fog: the same bunting, the same crowd, the pier. | Over the serpent's head, push toward the harbor: the return. | ff_fog | festival music muffled |
| 632 | 47.04-49.57 | The captain's son was the captain now, and he was kicking | The grown captain (same smug face, captain's coat, tricorn) on the pier, boot swinging at a raft. | MIRROR of s608: the same low water-line angle. | ff_gold | |
| 633 | 49.57-51.86 | this year's weakest kid out to sea. | A scared little kid on a tiny raft slides out; the crowd laughs; the king laughs again on the balcony behind. | From the water side, the raft in foreground, town behind: the cycle repeating. | ff_gold | laugh |
| 634 | 51.86-53.63 | The kid's raft stopped dead. | The raft halts mid-water; a ripple ring spreads; faces freeze. | Medium on the raft, then the laugh cuts: silence. | ff_gold | laughter cut, silence |
| 635 | 53.63-56.16 | My serpent rose out of the harbor, right under it. | The sapphire serpent erupts out of the harbor, lifting the raft high on its snout, waterfalls off its sides; the grown hero stands on its head. Slow motion. | Extreme low angle from the dock boards: the biggest thing the town has ever seen. JAW-DROP 3. | ff_gold | eruption, music hit |
| 636 | 56.16-57.82 | I set the kid back on the dock. | The head lowers gently; the little kid steps off onto the boards. | Medium, warm: gentleness after power. | ff_gold | |
| 637 | 57.82-59.13 | The captain went white. | The captain stumbles back under the looming head, face drained. | Over the hero's shoulder down at the captain: power has flipped. | ff_gold | |
| 638 | 59.13-60.42 | "You were the weakest!" | Close-up, the captain pointing, mouth moving (lip sync). | Tight, slightly low: his panic. | ff_gold | |
| 639 | 60.42-61.78 | "I was," I said. | The grown hero on the serpent's head, calm (lip sync). | Low angle hero shot against the sky. | ff_gold | |
| 640 | 61.78-63.66 | "You should meet the others." | Close-up, a small smile (lip sync), then the beat of stillness; behind him the calm horizon. | Slow push in, hold: the stillness before the biggest moment. | ff_gold | silence |
| 641 | 63.66-66.06 | Behind me, the whole sea stood up. | THE SHARE MOMENT: the entire horizon rises; hundreds of serpents surge up out of a wall of water behind the hero. | Wide from the dock past the hero: the whole sea at his back. | ff_clear | huge swell |
| 642 | 66.06-67.57 | The king stopped laughing. | The king frozen mid-laugh, the shadow of the wave on him. | Same balcony angle as s610: the laugh dies. | ff_clear | laugh cuts |
| 643 | 67.57-68.83 | Hundreds of serpents. | Aerial: a sea full of serpents in every colour. | High aerial, tracking: count them. | ff_clear | |
| 644 | 68.83-70.11 | Hundreds of riders. | Riders standing on their serpents' heads, sweeping past. | Low tracking pass at head height. | ff_clear | |
| 645 | 70.11-72.43 | Every kid this town ever threw away, | The armada sweeps into the harbor, fishing boats bobbing like toys. | Aerial over the pier: they are home. | ff_clear | |
| 646 | 72.43-73.35 | coming home. | Townsfolk on the quay gape as serpents tower over the rooftops. | Low from the crowd up: the town is small now. | ff_clear | |
| 647 | 73.35-74.97 | And painted on every serpent | Tracking along a coral serpent's neck: FISH FOOD in bright war paint. | Tracking close-up. | ff_clear | |
| 648 | 74.97-76.38 | were the same two words | Gold and green serpents' necks pass, FISH FOOD on each. | Tracking close-up, whip between necks. | ff_clear | |
| 649 | 76.38-78.33 | they carved on our rafts. | The hero's old raft, worn smooth, lashed to his serpent's neck like a shield, FISH FOOD still carved on it. | Push in: the insult kept as a badge. | ff_clear | |
| 650 | 78.33-79.25 | Fish food. | The hero's serpent's neck: FISH FOOD huge. Signature text moment. | Frame-filling, slight low angle. | ff_clear | hit |
| 651 | 79.25-81.26 | Turns out, the fish liked us. | A serpent nudges the captain off the dock: comic splash; he pops up spluttering with seaweed on his head; riders grin. | Wide with the splash. | ff_clear | splash, laugh |
| 652 | 81.26-83.37 | Then the sea behind us rose again. | Every serpent turns its head to the horizon; far out, the ocean bulges into a mountain of water under a storm-green sky. | Over the hero's shoulder toward the horizon. | ff_storm | rumble |
| 653 | 83.37-84.92 | The first kid they ever pushed out | Slow push toward the bulge; the island tiny in front of it. | Slow push: dread turned to awe. | ff_storm | |
| 654 | 84.92-86.55 | was still coming. | The water mountain splits: ONE huge glowing eye opens inside it. | Long lens on the eye. | ff_storm | eye swell |
| 656 | 86.55-87.18 | His serpent... | Medium on the colossal's brow: the first exile, a tiny white-bearded old man with a staff and a banner, standing tall on the skull, storm sky. | Medium, slow push, banner flutters. | ff_storm | held low note |
| 655 | 87.18-88.52 | ...was bigger than the island. | The colossal head rises from the deep and bows toward camera; the head fills the upper third and blocks the sky, the island small below. Cut to black on "island." | Extreme wide, low, hold on the scale. | ff_storm | held low note, cut |

## Gate 1 stills (gate1/*.jpg)
f0 (601), harbor wide (602), balcony king (610), night top-down shadow (613), eye under the raft (615), island dawn reveal (621), lagoon serpents (623), raft fence (624), fog return (631), eruption (635), sea standing up (641), armada aerial (643), FISH FOOD on a serpent (650), colossal (655). Extras where useful: kid on the raft (604), FISH FOOD carved (607), captain (632).

## Instagram trial re-cut: opening fix (12-12 night; kit b4bf3ff2; retakes in raft/retakes/, raft/shots untouched)
- **s601 (0.00-0.92):** MOVING frame 0: the sapphire serpent surges toward the lens (9.5 studs/s) with water pouring off its chin; the camera cranes fast from low in front of the snout up past its eye to the grown hero on its head (cloak, FISH FOOD sash), the painted army rising behind. Frame 0 mean ~150, black ~1 %.
- **s602 (0.92-2.04):** replaces the harbor crane wide: side-on, low over bright open water (lens ~7 studs up, ~16 studs off), a little ahead of him so he turns his face to the lens; the serpent knifing west (26 studs/s, skimming pose) with the hero standing on its head (about 30 % of frame height), its eye and gold fin in the foreground; the festival harbor small on the horizon behind him.
- **s603 (2.04-3.75):** replaces the pier push-in: over the hero's shoulder from the serpent's head ~95 studs up: far below, the long packed pier with the tiny raft at its tip; the serpent's gold fin in the foreground for scale; slow push.
- None copies the fog return (from behind in fog), the dock eruption (low from the boards) or the sea standing up (from the dock): sunny open sea, high or side-on angles.
