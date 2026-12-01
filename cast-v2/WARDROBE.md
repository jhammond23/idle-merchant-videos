# House cast wardrobe (Cast v2 + outfits), Claude 12-01

Jake asked on 12-01 for textured clothes and "the same character but different outfits". He approved the direction at 9:44 AM with these notes: hats must fit, and no pattern may cover the whole body.

## Files (scripts-inbox `cast-v2/`)
- **`cast-v2-wardrobe.blend`:** all 13 Cast v2 characters in 3 outfits each. That makes 39 collections, named `Cast v2 | <Name> | <Outfit>`. Every texture is packed into the file.
  - To use one: File > Append > Collection > pick `Cast v2 | Hero kid | Royal`. The root empty stands at the origin; move or rotate the root.
- **`wardrobe-kids.jpg`, `wardrobe-adults.jpg`:** the outfit sheets.
- **`cast_wardrobe2.py`, `_w_tiles.txt`, `cast_textures.py`:** the code that builds them (Blender 5.3 `bpy`). Textures are in `wardrobe/tex/`; GPT made them on 12-01.

## Outfits
| Name | Hero kid | Girl hero | Newbie | Bacon kid | Little sister | Big kid | Rich kid | Slender teen | Knight | Queen | Wizard | Villain | Goofy guard |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| **Basic** = original Cast v2 look | orange tee, jeans, boots, strap | red knit, leather vest, sword | classic blue/green | green tee, backpack | pink knit, skirt, flower | red shirt, denim straps | purple, gold belt, cape | black hoodie, shades | quilted gambeson | green linen gown, circlet | blue robe, fitted hat, staff | dark robe, collar, staff | grey tunic, pot helmet, spear |
| **Adventurer** | canvas tunic, leather vest, belt | quilted top, studded strap, sword | canvas, denim, backpack | quilted top, backpack | linen top, denim skirt | red flannel, straps | white shirt, flower-embroidered vest | canvas hoodie, strap | chainmail, engraved pauldrons | knit top, tartan skirt, cloak | canvas robe, tartan sash, hat | leather, studded pauldrons | quilted top, tartan tabard |
| **Royal** | red velvet, damask panel + lion crest, blue cape, fur collar, circlet | green velvet, damask panel + star-moon, white cape, circlet | blue velvet, red cape, fur collar, crown | green velvet, damask panel + oak leaf, gold cape, circlet | pink velvet, flower skirt, circlet | velvet, damask panel + sun crest, cape, circlet | purple velvet, damask panel + dragon crest, fur collar, crown | black velvet, scale panel + dragon crest, silver circlet | engraved steel, chainmail, damask tabard + lion crest, red cape | red velvet, damask gown, ermine cape, crown | velvet top, star-cloth robe and hat with gold band | velvet, scale panel + dragon crest, high collar, steel crown | chainmail, damask tabard + shield crest, steel helmet |

## Rules builders keep
- **People:** come only from this file, or from the older plain `cast-v2.blend` for films already in progress. Never invent people; ask Claude for a new character or outfit.
- **Patterns:** at most one patterned piece per outfit. Torso, sleeves and pants are separate pieces.
- **Headwear:** hats, crowns and circlets are already fitted to each head. If you scale a character, scale its root, never the hat.
- **Mixing:** in a crowd, mix outfits and characters, and don't put two neighbours in the same outfit.
- **Engine:** materials are Cycles-first. In EEVEE the worn-edge effect drops out gracefully; everything else works.
