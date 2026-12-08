<!-- PROTOTYPE - NOT FOR PRODUCTION -->
# Texture sources

Every tile here is made by `../tools/textures.py` from the colour maps below.
All sources are published under CC0 (public domain). The source files are not
kept in the repository.

- **Poly Haven** (https://polyhaven.com, CC0). Asset page: `https://polyhaven.com/a/<id>`.
  File used: the 1k JPG diffuse map,
  `https://dl.polyhaven.org/file/ph-assets/Textures/jpg/1k/<id>/<id>_diff_1k.jpg`,
  saved as `<sources>/ph/<id>.jpg`.
- **ambientCG** (https://ambientcg.com, CC0). Asset page: `https://ambientcg.com/view?id=<Asset>`.
  File used: `https://ambientcg.com/get?file=<Asset>_1K-JPG.zip`; from the archive, the
  `_Color.jpg` map and, for leaf atlases, the `_Opacity.jpg` map, saved in `<sources>/acg/`.

Downloaded 2026-12-08.

## Processing

Each surface is scaled down to 32 texels per metre, graded toward the art bible's
colours (brightness, contrast, saturation, tint) and reduced to at most 16 colours.
Leaf atlases are split into single leaves by their opacity map; the cut-outs are
composed from those leaves and reduced to at most 15 colours plus transparency.

## Tiles

| Tile | Library | Asset |
|---|---|---|
| `rubble.png` | Poly Haven | `castle_wall_slates` |
| `rubble_low.png` | Poly Haven + ambientCG | `castle_wall_slates` with `Moss002` in the joints and lower part |
| `rubble_kept.png` | Poly Haven | `old_stone_wall` |
| `dressed.png` | Poly Haven | `medieval_blocks_03` |
| `paving.png` | Poly Haven | `grassy_cobblestone` |
| `rock.png` | Poly Haven | `mossy_rock` |
| `mossground.png` | Poly Haven | `forrest_ground_01` |
| `earth.png`, `earthblob.png` | Poly Haven | `forest_ground_04` |
| `bark.png` | Poly Haven | `bark_brown_02` |
| `timber.png` | Poly Haven | `weathered_brown_planks` |
| `canopy.png` | ambientCG | `Moss003` |
| `mosscap.png`, `mossblob.png` | ambientCG | `Moss002` |
| `leafcard.png`, `leafcard2.png` | ambientCG | `LeafSet024`, `LeafSet004` |
| `ivy.png`, `ivy2.png` | ambientCG | `LeafSet017` |
| `mosshang.png` | ambientCG | `LeafSet017`, `LeafSet024`, `LeafSet004` |
| `grass.png` | ambientCG | `Foliage001` |
| `fern.png` | ambientCG | `LeafSet026` |
| `lily.png` | ambientCG | `LeafSet009` |
| `water.png`, `flame.png` | none | drawn by the script |
