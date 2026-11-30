# SFX bank (Jake 11-30: real recorded sounds, reused every video)

- `files/`: 323 sounds. `bank.json`: id, file, title, source, license, duration, loop.
- All CC0 (free for commercial use, no credit needed):
  - `sk_*`: Soundza SoundKit (github.com/soundza/soundkit). 225 SFX + 25 music beds, embedded in its repo.
  - `kn_*`: Kenney RPG Audio, 50 sounds (CC0 Kenney mirror on GitHub). Footsteps, creaks, doors, cloth, coins, knife/metal.
- Never use other creators' audio from their videos (research only).

## Picks for fantasy story beats (starting map; Jake listens on the first video and flags misses)
| Beat | Sound(s) |
|---|---|
| Chest shakes / opens | kn_creak1-3, kn_doorOpen_1, kn_metalLatch; open + sk_magic-shimmer-burst |
| Coins / gold | kn_handleCoins, kn_handleCoins2, sk_money-bag-jingle |
| Rarity roll ticks / land | existing intro ding + sk_glockenspiel-chime, sk_level-up-success-fanfare (Mythic) |
| Whoosh / arrows / wind | sk_air-whoosh, sk_big-whoosh-swipe, sk_compressed-air-whoosh, sk_quick-air-whoosh |
| Punch / impact / BOOM | sk_explosive-impact-whoosh, sk_distant-bass-boom, sk_deep-bass-thump, sk_punch-swish |
| Giant footsteps (Thud) | sk_deep-bass-thump + sk_distant-bass-boom layered, low-passed |
| Rumble / giants wake | sk_cinematic-sub-drop, sk_deep-sub-drop, sk_cinematic-braam |
| Blade of light appears | sk_airy-shimmer-riser into sk_cinematic-braam + sk_magical-appearance-poof |
| Sword swing / metal | sk_fast-metal-whoosh, sk_metal-skimmer-whoosh, kn_drawKnife1-3 |
| Sparkles / orb burst | sk_magic-shimmer-burst, sk_fairy-dust-shimmer, sk_crystal-shimmer, sk_first-light-particles |
| Footsteps (kids) | kn_footstep00-09 |
| Cloth / wings | kn_cloth1-4, sk_bright-cloth-swish, sk_fast-cloth-swish (layered and slowed for wings) |
| Crowd clapping | sk_crowd-clapping |

## Real recorded sounds from Freesound (CC0), added 11-30 (`fs_*`, 33 files)
GPT (Codex on Jake's PC) downloaded them; the full list with authors and links is in `SOURCES-freesound-1130.md`.
- Crowd laughs: fs_crowd-laugh-outdoor-kids-1, fs_crowd-laugh-playground-2
- Crowd gasps: fs_crowd-gasp-small-hall-1, fs_crowd-gasp-drawn-out-2
- Stone grinding: fs_stone-grind-dragged-slab-1, fs_stone-grind-heavy-door-2
- Giant stomps (pitched down): fs_giant-stomp-forest-1, fs_giant-stomp-heavy-run-2
- Rock cracks: fs_rock-crack-fracture-1, fs_rock-crack-falling-rock-2
- Boulder hits: fs_boulder-hit-rock-pile-1, fs_boulder-hit-cave-stone-2
- Wings: fs_wing-flaps-large-bird-1, fs_wing-flaps-close-bird-2, fs_wing-flaps-giant-foley-3
- Wind gusts: fs_wind-gust-heavy-1, fs_wind-gust-trees-2
- Ambience loops (seamless): fs_cliff-wind-pyrenees-loop-1, fs_cliff-wind-swiss-alps-loop-2, fs_town-square-swallows-market-loop-1, fs_town-square-quiet-chatter-loop-2
- Chest: fs_chest-open-antique-trunk-1, fs_chest-open-metal-lid-2
- Sword: fs_sword-draw-machete-ring-1, fs_sword-draw-unsheathe-2
- Magic: fs_magic-hum-resonant-bass-1, fs_magic-hum-singing-bowl-2, fs_magic-charge-up-bowed-cymbal-3, fs_magic-sparkle-wind-chimes-1, fs_magic-sparkle-chime-bar-2
- Bow and arrows: fs_bow-release-string-1, fs_bow-release-arrow-flyby-2, fs_arrow-whoosh-five-passes-3

## Gaps (old list, now filled by the fs_ files above)
- Crowd laughing.
- Crowd gasping.
- Stone grinding.
- Real wing flaps.
- Wind ambience bed.
- Town chatter bed.

Options:
- ElevenLabs sound effects (needs Jake's OK on credits).
- Jake downloads CC0 files from Pixabay or Freesound into a folder Claude can reach. The shell can't reach those sites.
