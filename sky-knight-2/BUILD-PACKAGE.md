# BUILD PACKAGE: THE STORM DRAGON KNELT TO ME (Sky Knight Part 2)

**Builder:** the SAME Codex chat that built Part 1 ("Build Sky-Knight Animated Film"), now on **GPT Sol 6.2** (Jake switched from Astra on 11-30 to save usage).

**Approvals (Mon 11-30):**
- Jake approved the script at 10:19 PM ("go through the full process to complete that video").
- The voice is final: `skyknight2-voice-final.mp3`, 123.8 s. Never re-voice or re-time it.
- Style: **CINEMA SAGA with FULL ANIMATION**, the same as Part 1 (`../styles/cinema-saga/STYLE.md`).
- Part 1 is live on Jake's main page Tue 9 AM and he expects a hit. Part 2 must match Part 1's look exactly: same world, cast, faces, light and sound quality.

## TWO PHASES. Do phase A, then STOP.

### PHASE A: new assets only, for Jake's approval (Jake's rule for this series)
Reuse everything from Part 1 as is (Remy, Pip, Tara, Gus, the giants, the chest, the blade of light, the armor and wings of light, the town square, the Sky Isles, the Crown Isle). Build ONLY these new things and render one clean, bright, sharp approval still of each (1080x1920 JPG, no captions):

1. `01-storm-dragon.jpg`: the STORM DRAGON at full size over the Sky Isles. A huge dragon made of dark grey-blue storm clouds, with lightning running through it like veins. Readable dragon shape: head, horns, cloud wings, long tail. Glowing eyes like lanterns in fog. Kid-friendly: big and scary like a thunderstorm, never gory and no teeth close-ups. It is bigger than the whole town (show the bell tower for scale).
2. `02-dragon-bows.jpg`: frame-0 candidate. The storm dragon BOWING low to Remy (armor and wings of light, blade of light held up), with Pip beside him and the stone giants standing behind. Sunlight is breaking through, so it's bright (mean about 120).
3. `03-storm-stone.jpg`: the STORM STONE. An apple-sized glowing stone (white-blue core, tiny crackling lightning) at the centre of a swirling storm. Also show it alone in Pip's hand.
4. `04-cloud-pup.jpg`: the little CLOUD DRAGON, no bigger than a puppy. Fluffy white-grey cloud body, tiny lightning whiskers, big cute eyes, a small rain shower under it.
5. `05-slingshots.jpg`: Pip's slingshot, Common (plain wood, as in Part 1) next to Legendary (glowing gold with the storm stone set in the fork).
6. `06-gus-umbrella.jpg`: Gus, grumpy and soaked, under an umbrella, with the cloud pup raining on him. Comedy.
7. `07-giants-carry.jpg`: the stone giants striding up the isles with Tara, Gus, Remy and Pip on their shoulders, plus a second pose of the giants standing tall at the end (job done).
8. `08-storm-town.jpg`: the town square under the storm sky (grey clouds, banners whipping, people looking up). Lighting check: keep it readable, mean about 95-110 with rim light and lightning flashes, never murky.
9. `sheet.jpg`: all of the above on one sheet.

Push them to `proofs/sky-knight-2/approve/` on main and report the commit. Then STOP and wait. Claude will send Jake's yes or his changes.

### PHASE B: the film (only after Jake's yes)
1. FIRST render `proofs/sky-knight-2/kling/bow-src.png`, a clean 1080x1920 source frame with no text, of the dragon bowing to Remy (like still 02, sharp, faces readable, mean 120-135). Push it right away. Claude makes the Kling clip from it, and it opens the film (the first ~1.5 s) and plays again at the BOW beat (99.7 s).
2. Build the whole film, using the same approach as Part 1.
   - FULL ANIMATION: nothing frozen. Storm clouds churn, lightning flickers, banners whip, the crowd reacts, the giants walk with weight, mouths move only on spoken quotes, and faces change on stressed words.
   - About one shot per second; each shot shows what the voice says at that moment.
   - Captions: Cinema Saga style (big white, centred, red key words), the same as Part 1.
   - Sound: real recorded CC0 sound only (the sfx-bank and your Part 1 recordings). Use layered location beds (wind, rain, thunder) and hits on every named move and sound word: Rrrumble, Gale shot/Fwoosh, Boulder punch/Splash, thunder, Thwip, each sword swing, the storm burst, the bow, the shrink "poof", and the umbrella pop. Mix to -14 LUFS, peaks under -1.5 dB. NO music.
3. Deliver to `ready/sky-knight-2/`, the same as Part 1:
   - `clean.mp4`, with captions;
   - `notext.mp4`, the same film with no captions;
   - `cover.png`;
   - `notes.json`, with the checksums.

   Claude adds the title band, the rarity roll and the handle in finishing, so leave the 9-20% title band clear in the first 3 s.

## Kid-safe
- Nobody is hurt.
- Gus only lands in a puddle and gets rained on.
- The dragon is defeated by the stone popping out, never cut or wounded, and the sword swing bursts the clouds.
- No sad scenes.

## Shot ideas (times are in the final voice). Improve on them freely, but never use flat repeated medium shots.

| Time (s) | Line | Camera and action |
|---|---|---|
| 0.0-3.4 | rule | Kling clip of the dragon bowing (first 1.5 s), then a crane down onto the golden chest in the sunny square. |
| 3.6-5.8 | handle | Fast recap: the handle in Remy's palm and the crowd laughing (Part 1 look, quick cuts). |
| 6.0-9.7 | blade | Low angle: the blade of light shoots past the camera into the sky. "Too big to fit in any chest": chest in the foreground, blade towering. |
| 9.9-14.3 | Sky Knight | 3-shot montage: the giants kneel, the wings unfold, the crowd looks up. |
| 14.5-17.2 | split | Wide from the Crown Isle: one swing, the clouds split. |
| 17.4-18.3 | let something out | Slow push into the crack in the clouds; a huge eye opens behind it. Hard sting. |
| 18.5-21.9 | grey morning | Timelapse of grey clouds rolling over the square, banners whipping, people looking up. Rrrumble = camera shake. |
| 22.2-26.1 | dragon rises | Extreme low angle from the square: the dragon rises behind the bell tower, much bigger than the town. |
| 26.3-28.8 | eyes | Extreme close-up of the eye flickering like a lantern in fog. |
| 29.0-33.3 | giants reveal | The giants straining upward, holding the clouds; "And I opened it" on Remy's guilty face. |
| 33.6-36.7 | three sent | Hero line-up: Tara, Gus and Remy step forward as the crowd parts. |
| 36.8-38.9 | Pip runs | Follow-cam behind Pip sprinting after them: "Take me too!" |
| 39.0-43.4 | Pip's slingshot | Insert: Pip knocks the top apple off a tree in one shot. "Nobody ever picks him": kids walking past him. |
| 43.6-46.6 | Gus laughs | Low angle, cocky Gus flexing the stone fist. |
| 46.8-48.1 | "He's coming." | Two-shot: Remy beside Pip, and Pip's face lights up. |
| 48.3-50.3 | giants carry | Aerial: the giants stride up the isles with the four kids on their shoulders, clouds swirling. |
| 50.5-55.3 | Tara | Draw and release, the arrow trails, and the storm sucks the wind in like a straw (spiral). |
| 55.5-60.3 | Gus | Jump, fist straight through the cloud like cotton candy, comic splash into a puddle. |
| 60.5-65.3 | Remy swings | Huge slow-motion swing; the storm splits, then curls back together like smoke. |
| 65.5-68.0 | dragon laughs | Thunder; cut to the town, where the bell tower shakes and the bell clangs. |
| 68.1-70.2 | Pip points | Over Pip's shoulder into the storm's centre. |
| 70.4-74.6 | storm stone | Crash zoom through the swirl to the apple-sized glowing stone. |
| 74.8-79.0 | too big | The blade sweeps through the clouds all around the stone and misses it; Remy is frustrated. |
| 79.2-81.4 | wind | Everyone braced, capes and hair whipping, heavy shake. |
| 81.6-82.7 | except Pip | Slow push on Pip, calm in the chaos. |
| 82.9-85.7 | climb | A giant lifts Pip up on its open hand; he draws the band back (creak). |
| 85.9-87.7 | Common | Hold on the plain slingshot (Claude overlays the grey COMMON tag here). |
| 87.9-88.2 | Thwip | Bullet-time: follow the pebble. |
| 88.4-89.3 | never misses | Hit, with a spark flash. |
| 89.5-92.2 | pops out | The stone pops out of the storm and arcs, like an apple off a tree. |
| 92.3-94.5 | "Now, Remy!" | The clouds crumble; Pip shouts up. |
| 94.7-96.5 | one swing | Upward follow-cam: wings, then the blade arc. |
| 96.7-99.6 | burst | Wide: the storm bursts open with god rays over the isles. |
| 99.7-102.6 | the bow | The dragon bows to Remy (the rest of the Kling clip plays here). |
| 102.7-106.4 | shrink | It shrinks and shrinks into the cloud pup; the crowd says "aww". |
| 106.6-110.7 | giants stand | The giants rise in a dust burst and stand tall in the sunlight. |
| 110.9-114.4 | stone to Pip | The stone drops into Pip's hand and the slingshot starts to glow. |
| 114.5-117.0 | roll | The slingshot glows brighter on each word (Claude overlays Common, Rare, Epic, LEGENDARY). |
| 117.2-120.4 | Gus rained on | The cloud pup follows Gus home, raining on his head. |
| 120.6-123.8 | umbrella | Gus at the chest; it pops out an umbrella; end on his deadpan face under it, still being rained on. Hard cut. |
