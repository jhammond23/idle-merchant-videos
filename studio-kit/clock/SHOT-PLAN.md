# I FROZE THE WHOLE TOWN: SHOT PLAN (producer, 12-12 05:15)

- **Voice:** `vo/pkg/ct/ct-voice-final.mp3`, 101.46 s (last word "eyes." ends 101.53). Word times in `pkg/ct/ct-word-timings.json`; every cut below is on a word start from that file.
- **51 shots (s801-s849 plus the splits s851, s852), average 1.99 s.** Opening (s801-s813) averages 1.8 s. The builder may split any shot over 2.5 s into two angles; keep the cut on a word start.
- **Peaks:** frame 0 (s801); the hammer bounce (s810); the bucket dump (s815); the key (s818-s820); STILLNESS (s821, 42.6-43.7 total silence); THE TICK (s822); the freeze ripple (s823); birds, fountain, dragon (s824-s826); THE FIRE RIBBON (s827, share moment); the bucket flip (s831-s832); "Don't get up" (s836, stick-it); the climb and the dragon's back (s837-s839); STILLNESS 2 (s840, 84.1-85.3 silence); THE BLINK (s842); the second key (s846); THE EYE OPENS (s849, cliff, hard cut to black on "eyes.").
- **Lip sync:** the prince (20.70-23.02), the kid's "Don't get up." (75.33-76.21, narrator voice, flat and cool), the king (91.25-94.14, calm, amused).
- **Light:** `ct_noon` bright noon, blue sky (s801-s823 exteriors, s829-s849); `ct_tower` warm dusty sunbeams inside the tower (s814, s817-s821); `ct_freeze` = `ct_noon` with a slight cool tint in the shadows, 10 % less saturation and dust motes hanging still in the air, never dark (s823-s849 and frame 0).

## Builder changes (12-12, CT builder; the producer's beats, peaks and rules are unchanged)
- **The dragon is Astra's Ember** (the furnace dragon from "The King Sold My Dragon", red-orange with gold eyes). CreatureLib in this bank has no adult red dragon, only hatchlings, PebbleDragon, Phoenix and Griffin. The kit carries a fork, `CTEmber.luau`, whose only addition is `api:freezeAt` (an instant paused pose). In flight it spans about 110 studs nose to tail with an 88-stud wingspan; the saddle on its neck is where the kid stands.
- **Why the fire is over the square:** at noon the king's dragon puts on a fire show. It dives over the north-west of the square and breathes an arc of fire down onto the empty cobbles between the fountain and the stalls; nobody is near it. The townsfolk look up, point and cheer, so most of them freeze in those poses, and some freeze mid-laugh or mid-step. Its eyes are squeezed shut while it breathes fire, so in the freeze the eyes are closed, which sets up the s849 eye opening. s826 starts on that shut eye.
- **The freeze ring:** at the TICK a vertical ring bursts out of the clock face (s822). A second, ground-level ring leaves the tower base at 45.62 and expands at 250 studs/s; each thing freezes the moment the ring reaches it (s823). Particles freeze with it (`TimeScale` 0), including soup steam, fountain spray, the forge smoke and dust motes.
- **The prince** is the kid's height (scaled to match). He waits by the tower door with the kid's bucket raised for the daily dump and is frozen there; the water leaves the bucket as a glass sheet. In s831 the kid carries the bucket round, and the sheet ends 0.36 studs above his hair.
- **s804:** the bank has no dog. The busy square instead has running kids, a juggler's four balls, an apple falling from a stall and pigeons lifting off; all of them snap still at 5.88.
- **s810 is split in two:** s810 (16.621-18.626) is the whip pan with the hammer, which lands on the anvil just before the cut. s851 (18.626-19.317) is a 0.7 s close-up of the blacksmith's face dropping (comic beat).
- **s845 is split in two:** s845 (91.253-92.868, "It was never the soup.") is the over-the-shoulder shot from the dragon's back down to the king on a long lens, so his face and lips read from 75 studs. s852 (92.868-94.319, "It was the key.") is closer on the king, calm and amused, looking up in daylight.
- **Keys and times:** s801-s849 keep their numbers; the split-off shots are 851 and 852 (see `times.txt` when filming).
- **Sun:** `GeographicLatitude` 48 at noon puts the sun in the south, so the clock face on the south face of the tower is sunlit.
- **Gate 1 staging changes (camera reasons):**
  - **Frame 0 (s801):** camera far back and low at the south of the square; the dragon high in the north-west diving south-east so it never covers the clock; the kid big in front with the key up. The title is added in the edit.
  - **s802:** the "snap zoom" is a fast dolly push at V 46, not a telephoto zoom. Narrow lenses (V < 25) smear distant geometry in this engine; the same rule applies to s845 (fixed at filming: closer camera, V 25 or more, instead of a long lens from 75 studs).
  - **s807:** the three portraits hang **stacked on one wall** (oldest at the top) on a blue velvet hanging, and the camera **cranes down** past all three: 100 years ago (sepia), 50 (faded), last year (bright), the same young face in each. They are 3D painted shadow boxes (ViewportFrames don't render in captures).
  - **s808:** the king lifts the giant bowl two-handed and slurps over the rim, eyes shut in bliss, steam rising; then the quick tilt to the nodders. His chair seat is raised so he sits at table height.
  - **s810:** a **chase camera flies beside the spinning hammer** (whoosh trail) high over the square, then whips down to a wide on the forge as it lands on the anvil.
  - **s812:** worm's-eye from in front of the prince: his shouting face and pointing arm low in frame, the giant clock high above.
  - **s818:** over the kid's right shoulder; the key lies flat in the mesh between the great wheel and the pinion, crowned bow toward him. The pendulum hangs **stuck mid-swing** (24 degrees) in all gear-room shots until the key is pulled.
  - **s823:** thicker freeze ring with a faint frost tint on the cobbles inside it.
  - **s827:** side-on from above the west roofs so the whole S-curve of the ribbon reads from jaws to cobbles; the kid stands in the open by the frozen fountain looking up.
  - **s831:** one still tableau from the tower-door side, so both faces read: the prince's smug frozen smile under the turned bucket, the kid's grin.
  - **s839:** a wider, lower orbit (17 studs) so the dragon's back and both wings frame the kid against the sky.
  - **s843:** from the king's front-right: his empty open hand in the foreground, his calm smile above it (dutch tilt kept).
  - **s844-s847:** when he stands he steps out to the north end of the dais, clear of the table. The second key is drawn face-on and hangs on a fine gold chain.
  - **s849:** the camera looks straight down the eye's own gaze; the kid's tiny bright reflection sits in the black pupil.
- **Gate 2 changes (producer notes 12-12 and test filming):**
  - **Frame 0:** its own dragon placement (close, diving at the camera from the upper left, banked so its wings frame the clock without hiding it); the thick glowing ribbon pours from the jaws diagonally past the kid. Only frame 0 uses this placement; the story shots keep the original one.
  - **The kid's tunic and apron:** the tunic is the body itself (shirt removed, sky-blue cloth torso, round sleeves); the apron is a curved canvas shell built once in Edit (ServerStorage.CTApron, `CA.makeApron`), plain canvas with a hem (patches dropped: on camera they read as windows).
  - **s806:** tracks alongside the queue at medium distance to the door. **s808:** medium on his happy face slurping over the bowl rim, warm grade, soft steam, two nodders behind; cream cloth with a blue runner (no blown white). **s843:** frontal medium with a dutch tilt, his face high, the empty spot (pressed ring and two coins) low; the bowl pushed aside; no hand close-up.
  - **s822:** the crash zoom is a crash dolly up the line of sight (no long lens); the burst rings are slower so they read. **s823:** lighter frost tint inside the ground ring.
  - **s837:** low behind him on the cobbles, looking up the whole frozen fire to the jaws. **s838:** a chase from behind and above as he climbs; the dragon's head fills the top as he reaches the saddle. **s839:** a high orbit that ends on a stop; the bag hangs at his hip, the neck spikes are hidden for the orbit.
  - **s841:** his POV leans out over the side of the neck down to the king (no dragon head in frame). **s842:** crash-in from the front-right with the bowl moved aside. **s844:** low across the tabletop, face-on as he rises. **s845:** no long lens: over the kid's shoulder, then the camera dives the whole height down his line of sight and lands just above the king's upturned face (V 32-34). **s847:** low past the key, then up the line after the ring to the dragon. **s848/s849:** the neck spikes hidden from the saddle; the freckles are now built on the client (they showed as a magenta checker in Play).
  - **The parasol** moved to the south-east corner of the dais so the king reads from the dragon.
- **Gate 3 changes (filming, second builder after the restart):**
  - **s805:** the king now stands on the dais (he was placed 0.85 studs into it) and the camera sits just above the tabletop (it was under the table edge and lost him); the giant bowl is set to his left so his grin and the raised bag read.
  - **s817:** the start camera sat inside a timber frame post; it now starts in front of his face clear of the post, cranes up over him at the hatch and only then turns to the gear train.
  - **s833 / s834 / s836:** the giant bowl sits to his right (as in s842-s843) so his face reads. s833 is a high angle from his front-left (the parasol, moved at Gate 2, had blocked the old camera); s834 is low from his left: his frozen profile over the spoon and his hand on the bag; s836 has the kid lean across the table from the front, over his shoulder to the king's frozen face.
  - **s809, s812, s815** refilmed full length (the earlier takes hit the 30 s capture cap).
  - **Producer Gate 3 review (two redos):** **s813** is now a low angle from the square behind the prince (he stands out in the square, south of the tower): his raised arms big in the foreground, mid-shout, the clock face in the top half with its stuck hands; a feather (quill and two-tone vane) drifts across the face. **s821** is now the kid's face: he stands in front of the great wheel holding the golden key at his side, still and wide-eyed, head tipped back to the gears; a warm rim light behind his head, a slanting sunbeam and dust motes hanging still; a slow push-in from a medium shot to a close-up on his eyes. Silence 42.6-43.67 kept.

## The world (all new; nothing from the Splinter or Fish Food sets)
| Set | Look |
|---|---|
| The square: cobbles, a round stone fountain in the middle (three tiers), market stalls, bunting, a pigeon flock, the blacksmith's open forge on one side, the king's outdoor soup table (white cloth, giant silver soup bowl, a fat gold bag on the table) | `ct_noon` |
| The clock tower: the tallest thing in town, stone, a huge clock face (gold numerals on blue) with both hands stuck at 12, a bird's nest in the hands, a wide oak door at the base where the townsfolk queue | `ct_noon` |
| Inside the tower: a spiral staircase seen from the top (a perfect spiral pattern), then the gear room: wheels bigger than the kid, rusty brown teeth, a pendulum, one shiny golden key with a little crown on its bow jammed in the biggest wheel | `ct_tower` |
| The castle hall: three old portraits of the king stacked on one wall (oldest at the top), painted 100, 50 and 1 year ago (sepia, faded colour, bright colour), the king identical and young in all three | `ct_noon` (window light) |
| The sky: the king's red dragon (Ember, red-orange and gold, see Builder changes), flying over the rooftops on a loop before the freeze | |

## Cast
- **The kid (hero):** house Hero, a patched apron over a sky-blue tunic, a broom, a wooden mop bucket. Faces: `overlooked`, `shocked`, `determined`, `grin`, and `winning` at s839.
- **The young prince:** house Prince, **the same height as the kid** (he is a kid too; safety note), gold tabard, smug. Clean water in the bucket, never dirty mop water.
- **The king:** house King (crown, robe), young-looking, with a silver soup spoon; a golden key on a chain under his collar (hidden until s846). Funny and greedy early; from s842 on calm, sly and amused, never scary (no dark tint, no approach, no reaching for the kid).
- **The blacksmith:** house Blacksmith, leather apron, big hammer.
- **Town:** about 80 townsfolk and kids (idle, laugh, point, gasp; all freeze mid-pose at s823).
- **The dragon:** red, wings wide; frozen mid-flight from s823; its frozen fire is a glassy, solid, amber-orange ribbon that curves from its mouth down to the square like a slide. The kid can stand on it.

## Research: how top channels and films stage these moments (method only)
- **Opening / hook:** our S2E2 lake formula: crash zoom, the big thing is already on screen, a new place on the next cut. Frame 0 must work as a thumbnail with the sound off.
- **The freeze:** bullet time / "frozen moment": the subject and the world hold perfectly still and **only the camera moves** around or through them ([Bullet time](https://Www.wikipedia.org/wiki/Bullet_time), [StudioBinder](https://www.studiobinder.com/blog/what-is-bullet-time/)). A steady orbit should **end on a stop**, not drift ([CapCut guide](https://www.capcut.com/create/bullet-time-360-video-without-camera-rig)). Give the freeze a visible cause on screen: a ripple of light from the clock face crossing the town, freezing things as it passes.
- **Stillness before the payoff:** a full second of silence, then one loud sound (the TICK). Same before the blink.
- **The comedy (bucket):** one still tableau and one cut to the prince's face. Do **not** film it as a slow-motion run-around gag to music (that echoes a famous superhero-film scene; safety reviewer note).
- **The cliffhanger:** plan the last shot first. Cut after the audience can name the change (the dragon is waking up under the kid) and before anyone reacts; hard cut to black ([Pippit](https://www.pippit.ai/blog/ai-movie-maker-microdrama-hooks-cliffhangers), [invideo](https://invideo.io/blog/ai-micro-drama-hooks-cliffhangers/)). Let the king's smile hold long enough to register (s843).

## Shots
| # | In-out (s) | Words | On screen | Camera and why | Light | Sound / music |
|---|---|---|---|---|---|---|
| 801 | 0.00-1.41 | In this town, the giant | FRAME 0: the frozen square at noon. The kid in front, large, holding the golden key up; behind him the red dragon frozen mid-flight, its fire a glassy orange ribbon curving down to the square; pigeons hanging, the fountain frozen like glass, the clock tower behind. Only the kid's hair and apron move. Title I FROZE / THE WHOLE TOWN (9-20 % band, clear of faces and the dragon's head). | Low angle from the cobbles, crash zoom in 10 % in the first 0.3 s: the payoff before the story starts. | ct_freeze | intro ding; one slow tick |
| 802 | 1.41-3.99 | clock hasn't ticked in a hundred years. | The giant clock face, both hands stuck at 12, a bird's nest wedged in the hands, cobwebs on the numerals. | Worm's-eye tilt up the tower, then a snap zoom onto the stuck hands. | ct_noon | adventure, light |
| 803 | 3.99-5.14 | I started it, and the | The kid at the top of the tower beside the giant pendulum as it swings once. | Fast push past the pendulum to the kid: a new place. | ct_tower | a big clunk |
| 804 | 5.14-6.64 | whole town stopped. | The busy square from above; everything snaps still mid-motion (a juggler's balls, a falling apple, a running dog). | Bird's-eye, whip pan in: pattern and scale. | ct_freeze | sound cuts out for 0.3 s |
| 805 | 6.64-8.20 | The king pays a bag of gold | The king at his soup table in the square, holding up a fat gold bag, grinning. | Low angle past the bag: greed and power. | ct_noon | coins jingle |
| 806 | 8.20-9.73 | to whoever starts the clock. | A long queue of townsfolk at the tower door. | Tracking down the queue to the door. | ct_noon | crowd murmur |
| 807 | 9.73-12.39 | The king hasn't aged a day in all that time. | The castle hall: three portraits of the king, 100, 50 and 1 year old paintings, the same young face in each. | Slow crane down the three stacked portraits: the plant, seen. | ct_noon | a curious pluck |
| 808 | 12.39-15.06 | Everybody says his secret is the royal soup. | The king slurping from a giant silver bowl, steam rising; two townsfolk nod knowingly. | Close-up on the king's happy slurp, then a quick tilt to the nodding townsfolk. | ct_noon | a long slurp |
| 809 | 15.06-16.62 | The blacksmith hit the clock so hard, | The blacksmith swings his hammer into the tower's iron gear door; sparks. | Low angle from the cobbles: the strongest man in town. | ct_noon | comedic; huge clang |
| 810 | 16.62-18.63 | his hammer bounced back to his | The hammer flies backwards across the whole square and lands on the anvil in his forge (lands about 18.42). | Chase camera flying beside the hammer, whipping down to a wide on the forge. | ct_noon | whoosh, clang |
| 851 | 18.63-19.32 | forge. | (split from s810) The blacksmith's face drops: jaw open, empty hands. | Close-up, a fast comic reaction. | ct_noon | |
| 811 | 19.32-20.70 | The young prince shouted, | The prince (kid-sized, gold tabard) stomps in front of the tower. | Dutch tilt, low: the bully's first look. | ct_noon | |
| 812 | 20.70-23.20 | "Clock, I order you to tick!" | The prince points up and shouts at the clock. Lip sync. | Worm's-eye past the prince up to the giant clock face: tiny boss, giant clock. | ct_noon | prince voice |
| 813 | 23.20-24.83 | The clock did not tick. | The clock face, silent; a feather drifts past; the prince tiny below. | High angle from the clock looking down on the prince: he isn't in charge. | ct_noon | silence, then a cricket |
| 814 | 24.83-26.55 | I sweep the tower stairs. | The kid sweeping the spiral stairs, dust in sunbeams. | Top-down into the spiral stairwell: a perfect spiral pattern. | ct_tower | soft want |
| 815 | 26.55-29.66 | Every day, the prince dumps my mop bucket on my head. | At the tower door the prince tips the bucket over the kid (clean water); the queue laughs. | Side wide, locked: the gag lands. | ct_noon | splash, laughter |
| 816 | 29.66-32.33 | I wanted one day when nobody laughed at me. | The kid's face, hair dripping, the laughing crowd soft behind him. | Close-up, slow push-in: the one emotional beat. | ct_noon | soft want (strings) |
| 817 | 32.33-34.65 | One morning, I swept up to the gears. | The kid climbs into the gear room: rusty wheels bigger than he is. | Pull-back reveal from the kid to the whole gear room: scale. | ct_tower | mystery |
| 818 | 34.65-36.69 | A golden key with the king's crown | The kid leans in; the golden key glints in the teeth of the biggest wheel. | Over the kid's shoulder to the key (kid in frame, never a prop-only close-up). | ct_tower | a glint chime |
| 819 | 36.69-38.56 | was jammed in the rusty gears. | The whole frozen gear train, every wheel stopped by that one key; the kid small beside it. | Extreme wide inside the tower. | ct_tower | |
| 820 | 38.56-40.51 | I pulled the key out and kept it. | The kid braces a foot on the gear and yanks; the key pops free; he pockets it. | Low angle: effort, then the win. | ct_tower | metal squeal, pop |
| 821 | 40.51-43.67 | For one second, nothing made a sound. | The gears hold; dust hangs; nothing moves. | Slow push-in on the biggest wheel. | ct_tower | ALL sound and music out from 42.6 to 43.67 (stillness) |
| 822 | 43.67-45.80 | Then the giant clock went tick. | Exterior: the minute hand jumps one notch. A ring of white-blue light bursts out of the clock face. | Crash zoom onto the clock face on "tick." | ct_noon | ONE huge TICK on 45.19 |
| 823 | 45.80-47.60 | And the whole town stopped. | The ring of light sweeps over the square; everything it touches freezes mid-motion. | Bird's-eye, the ring passing under the camera. | ct_freeze | wonder/epic swells in; slow ticks continue under the whole freeze |
| 824 | 47.60-49.05 | Birds hung in the air. | The pigeon flock frozen mid-wingbeat. | The camera glides through the flock (only the camera moves). | ct_freeze | |
| 825 | 49.05-51.07 | The fountain froze like glass. | The fountain's arcs of water frozen solid and glassy, drops hanging. | Orbit around the fountain that ends on a stop. | ct_freeze | a glassy ring |
| 826 | 51.07-53.34 | The king's dragon stopped in the sky. | From the dragon's eye, pull out to the whole red dragon frozen mid-flight over the roofs, wings wide. | Pull-back reveal, low angle: size. | ct_freeze | low brass |
| 827 | 53.34-56.63 | The dragon's fire hung over the square like an orange ribbon. | SHARE MOMENT: the fire ribbon curving from the dragon's mouth down to the square; the kid tiny below, looking up. | Extreme wide, side-on from above the west roofs, slow crane up. | ct_freeze | epic peak |
| 828 | 56.63-58.69 | I was the only one who could move. | The kid walks through the frozen crowd: people mid-laugh, a hanging apple he steps around. | Tracking beside him at kid height. | ct_freeze | playful returns |
| 829 | 58.69-60.62 | The prince was frozen by the door, | The prince frozen mid-throw at the tower door. | Orbit around the frozen prince, ending on a stop. | ct_freeze | |
| 830 | 60.62-62.35 | with my bucket raised high. | The bucket over the prince's head, water leaving it in a frozen sheet; his smug frozen face in frame. | Low angle up at the bucket and face. | ct_freeze | |
| 831 | 62.35-64.94 | I tipped the bucket over the prince's head instead. | The kid turns the frozen bucket around so the water sheet now hangs over the prince. | Side wide, one still tableau (no run-around). | ct_freeze | comedic pluck |
| 832 | 64.94-67.44 | The water stopped one inch above his hair. | The prince's smug frozen face with the water hovering just above his hair. | Close-up on his face: the comedy reaction. | ct_freeze | |
| 833 | 67.44-69.41 | The king was frozen over his soup, | The king frozen mid-slurp, spoon up, soup drops hanging. | High angle: the king looks small now. | ct_freeze | |
| 834 | 69.41-71.50 | with one hand on the bag of gold. | The soup table: the king's face and the gold bag under his hand in one frame. | Medium, slight push. | ct_freeze | |
| 835 | 71.50-74.01 | I started the clock, so I took my gold. | The kid lifts the gold bag and weighs it with a grin. | Low angle hero shot. | ct_freeze | triumphant comedy; coins |
| 836 | 74.01-76.28 | I told the frozen king, "Don't get up." | The kid leans in to the frozen king's face and says it, cool. Lip sync. | Over the kid's shoulder to the frozen king: the face-off. | ct_freeze | music dips for the line |
| 837 | 76.28-78.06 | I climbed the cold, frozen fire | The kid steps onto the bottom of the glassy fire ribbon; it holds like amber steps. | Low at the base of the ribbon, looking up its length. | ct_freeze | glassy steps |
| 838 | 78.06-80.82 | like stairs, onto the dragon's back. | The kid climbs up the ribbon into the sky and steps onto the dragon's back; the town below. | Tracking alongside, rising with him. | ct_freeze | triumphant build |
| 839 | 80.82-83.32 | For once, nobody was laughing at me. | The kid stands on the frozen dragon's back above the frozen town, gold bag on his shoulder, broom in hand; `winning` face. | Orbit around the kid against the sky: the payoff of his want. | ct_freeze | triumphant peak (gold) |
| 840 | 83.32-85.33 | Nothing moved. | The whole frozen town from high above: birds, fountain, crowd, dragon. | Extreme wide, locked, held. | ct_freeze | ALL music out from 84.1; only one slow tick |
| 841 | 85.33-87.04 | Then, down in the square, | Looking down from the dragon to the tiny king at his soup table. | Kid's POV, slow push-in down to the king. | ct_freeze | a low string starts (tense) |
| 842 | 87.04-88.17 | the king blinked. | The king's eyes blink. | Crash-in close-up on his face. | ct_freeze | a tiny blink click; ticks stop |
| 843 | 88.17-90.36 | He looked at his empty hand and smiled. | The king looks at the empty spot where the gold bag was, then slowly smiles; hold the smile. | Medium, dutch tilt: something is wrong. | ct_freeze | tense |
| 844 | 90.36-91.25 | The king said, | The king stands up from the table, the only other thing moving in the town. | Low angle: power flips back to him. | ct_freeze | |
| 845 | 91.25-92.87 | "It was never the soup. | The king looks up at the kid, calm and amused. Lip sync. | Over the kid's shoulder from the dragon's back down to the king, long lens (his face reads from 75 studs). | ct_freeze | king voice; music dips |
| 852 | 92.87-94.32 | It was the key." | (split from s845) Closer on the king looking up, calm and amused, in daylight. Lip sync. | Medium close-up from the ground, slightly low. | ct_freeze | king voice |
| 846 | 94.32-96.71 | He pulled a second golden key from his collar. | The king draws a golden key on a chain from under his collar; it glints. | Medium on the king, slight push. | ct_freeze | a glint chime (same as s818) |
| 847 | 96.71-98.37 | He turned it once. | The king turns the key in the air; a thin ring of light runs from the key up into the sky toward the dragon. | Low angle past the key, following the ring up. | ct_freeze | a deep "click" |
| 848 | 98.37-99.89 | Under my feet, the frozen | The kid's shocked face as he looks down; the dragon's scales under his shoes. | Close-up on the kid, then a fast tilt down past his feet. | ct_freeze | low rumble rises |
| 849 | 99.89-101.53 | dragon opened its eyes. | CLIFF: the dragon's huge gold eye snaps open, the kid tiny in its reflection. Hard cut to black on "eyes." | Extreme close-up on the eye, snap zoom 5 %. | ct_freeze | one breath sound; hard cut, no sting |

## Captions (house v6 rule; Claude adds them in finishing)
- **Level 1 (most lines):** Poppins ExtraBold, white, black outline, on the caption line (y 1300), quick small pop-in.
- **Level 2 key words** (about one line in three): GOLD (sunlight gold, s805, s835), SOUP (warm cream, s808), KEY (gold, s818, s845), GLASS (icy blue, s825), FROZEN (icy blue, s829, s837). No red anywhere.
- **Level 3 signature moments (4):**
  1. **TICK** (s822, 45.19): the house font at 2.3x on the caption line, brass gold, one hard pop timed to the sound, then still.
  2. **STOPPED** (s823, 46.84): the word starts its pop-in and freezes halfway, letters caught mid-scale, with a thin icy edge.
  3. **RIBBON** (s827, 55.94): ember orange, a soft glow, sitting right on the caption line under the fire (never over the dragon's head or the kid).
  4. **EYES** (s849, 100.86): dragon gold at 2.3x, appears as the eye opens; cut to black takes it with the picture.
- Keep text out of the top 150 px and bottom 300 px. Check stills at each signature moment for collisions before rendering.

## Music and sound
- Intro ding on frame 0. Music start to finish, by mood: adventure (0-15 s), comedic (15-24 s), soft want (24-32 s), mystery (32-40.5 s), **silence** (42.6-43.67), wonder/epic (43.7-58 s), playful and triumphant comedy (58-83 s), **silence** (84.1-85.3, one slow tick only), tense low strings (85.3-101.5 s), hard cut to black at the end with no sting.
- After the TICK, a slow tick runs under the whole freeze (the clock is the only thing running) until the blink, when it stops.
- Music dips under every line and rises between lines; use the music bank first.

## End
- Signature end screen as on our recent videos, after the cut to black. No question in the narration.
- **Post copy (for later):** caption "In this town, the giant clock hasn't ticked in a hundred years. I pulled one key out of the gears, and the whole town stopped." A/B: "One key each. Who wins? A) the kid B) the king. Comment A or B." First comment: "The bucket is still hanging one inch above the prince. A or B?"

## Rules check
- Opening: lake formula, frame 0 works as a thumbnail, first 15 s average 1.8 s a cut with a new place or a big change each time. ✔
- No two cuts in a row with the same angle or place. ✔ (builder: keep it that way when splitting shots)
- Power shots only: no prop-only or hand close-ups (the key, bucket and gold are always framed with a face). ✔
- Stillness before the biggest moments (s821 before the TICK, s840 before the blink). ✔
- Reaction shots: the queue laughing, the blacksmith's face, the prince's frozen face, the king's smile, the kid's shock. ✔
- One emotional beat (s816, paid off at s839); stick-it at s836; share moment at s827; cliff at s849. ✔
- Kid-safe: the prince is a kid and only gets (almost) wet; the king is sly, not scary; the fire is cold and solid; the gold was promised. House cast only; no other company's characters. ✔

## Opening fix (12-12 night, flop review; kit 9d0bd05a)
- **s801 (0.00-1.41):** the camera now travels: starts low and wider (14.5 studs back, 1.3 up) and flies in fast (ease-out, still moving at the cut) to the kid holding the golden key up, ending big and low. The dragon frozen mid-flight stays in the top of frame with its glass ribbon pouring behind the kid; five pigeons hang in the air flanking him; the key glints (a twinkling 4-point star); the kid pumps the key, his head and torso sway. Frame 0 mean 130, black 4 % (PASS). (An arch of the ribbon over the lens was tried and rejected: it read as a blur band.)
- **s802 (1.41-3.99):** starts ON the clock face (no tower wall): a raking move from beside the hub up along the stuck hands to the bird's nest at XII; a pigeon asleep on the minute hand (head sunk), a cobweb strung over XI. Grazing angle, a few studs off the dial; different from s822's low frontal close-up.
- **s803 (3.99-5.14):** looking south across the gear room: the kid with his broom by the great wheel from frame 0, the glowing dial window behind; the pendulum bob swings through the foreground (crosses in front of him by ~0.4 s), fast push to his determined face. No brick-only frames.

## s802 retake (12-13 morning, producer note: 2.0-3.83 s read as a still; kit 8231c499)
- **s802 (1.41-3.99):** ONE continuous fast camera move, never settling: from beside the hub it whips up the stuck minute hand (a bright glint races up the gold ahead of the lens), swings left past the cobweb on XI (the web sways in the breeze), comes round the front of the nest where the pigeon asleep on the rim wakes as the lens arrives (head pops up, looks at us) and flaps off straight into the lens (~lt 1.22-1.52), a puff of dust and a few feathers falling from the nest; on up past the tip of the hand (a star twinkles on the tip), then a whip tilt down past the tip onto the live square ~100 studs below: the paved clock dial, the fountain, the crowd and the tiny kid standing by the XII stone looking up (from lt ~2.2 to the cut; a slight push down onto him keeps it moving). Camera = Hermite spline through 12 keys (cam + aim, or yaw/pitch for the whip). Stage: S[802] adds the kid at O + (0.8, 0, -27.2).
- Different from s804 (straight-down bird's-eye whip-roll over the fountain from 150-170 studs): this one is oblique from the clock tower, tower parapet in the bottom of frame, kid by XII.
