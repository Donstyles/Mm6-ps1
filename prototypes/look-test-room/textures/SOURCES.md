<!-- PROTOTYPE - NOT FOR PRODUCTION -->
# Texture sources

Every texture here is made by `../tools/textures.py` from the photo sources below.
All sources are published under CC0 (public domain). The source files are not
kept in the repository.

- **Poly Haven** (https://polyhaven.com, CC0). Asset page: `https://polyhaven.com/a/<id>`.
  - Surfaces: the 1k JPG diffuse map,
    `https://dl.polyhaven.org/file/ph-assets/Textures/jpg/1k/<id>/<id>_diff_1k.jpg`,
    saved as `<sources>/ph/<id>.jpg`.
  - Sky: the tonemapped JPG of the panorama,
    `https://dl.polyhaven.org/file/ph-assets/HDRIs/extra/Tonemapped%20JPG/<id>.jpg`,
    saved as `<sources>/sky/<id>.jpg`.
- **ambientCG** (https://ambientcg.com, CC0). Asset page: `https://ambientcg.com/view?id=<Asset>`.
  File used: `https://ambientcg.com/get?file=<Asset>_1K-JPG.zip`; from the archive, the
  `_Color.jpg` map and, for leaf atlases, the `_Opacity.jpg` map, saved in `<sources>/acg/`.

Downloaded 2026-12-08.

## Processing

Second pass. Each surface is scaled down to 64, 128 or 256 texels a side, evened out so
no slow light or dark drift shows when it repeats, and graded toward the region's
colours (brightness, contrast, saturation, tint). Colours are kept in full: no palette
cut. Leaf atlases are split into single leaves by their opacity map; sprays, ivy, grass
and lily pads are composed from those leaves and saved with soft coverage, with leaf
colour carried out into the empty texels so linear filtering finds no dark rim. The
sky is the upper half of the panorama, turned so its sun matches the scene's sun,
toned down and faded into the haze colour at the horizon.

## Textures

| Texture | Library | Asset |
|---|---|---|
| `rubble.png` | Poly Haven | `castle_wall_slates` |
| `rubble_kept.png` | Poly Haven | `old_stone_wall` |
| `dressed.png` | Poly Haven | `medieval_blocks_03` |
| `paving.png` | Poly Haven | `grassy_cobblestone` |
| `rock.png` | Poly Haven | `mossy_rock` |
| `grassground.png` | Poly Haven | `forrest_ground_01` |
| `earth.png`, `cloth.png` | Poly Haven | `forest_ground_04` |
| `bark.png` | Poly Haven | `bark_brown_02` |
| `timber.png` | Poly Haven | `weathered_brown_planks` |
| `water.png` | Poly Haven | `rock_face` (as the bed seen through the water) |
| `sky.jpg` | Poly Haven | `farm_field_puresky` |
| `moss.png` | ambientCG | `Moss002` |
| `canopy.png` | ambientCG | `Moss004` |
| `leafcard.png`, `leafcard2.png`, `leafmass.png` | ambientCG | `LeafSet014`, `LeafSet016`, `LeafSet024` |
| `ivy.png`, `ivy2.png` | ambientCG | `LeafSet017` |
| `mosshang.png` | ambientCG | `LeafSet017`, `LeafSet004` |
| `grass.png` | ambientCG | `Foliage001` |
| `fern.png` | ambientCG | `LeafSet026` |
| `lily.png` | ambientCG | `LeafSet009` |
| `flame.png`, `glow.png` | none | drawn by the script |
