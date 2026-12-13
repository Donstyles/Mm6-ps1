## The block-compression steps a place may take past its texture budget (ADR-0020 Decision 10;
## ADR-0002 amendment 2026-12-14, third, Textures; period rendering story 036). Pure rules, no state:
## which step takes which kind of texture, the format and per-file import settings of each step, the
## size the engine holds at each, the plan that takes the steps in order only past the budget, and the
## mean judge that refuses a step naming the texture. Whether no block edge shows at the near read is
## the picture test's (`tests/picture/render_compression_steps_picture.gd`); the budget's own count and
## the never-compress import check are the place pipeline's (story 074).
##
## The art director's order, least seen texel first (2026-12-14):
##   1  BPTC  far-mass tiles (more than 100 m from any path, under at least 30 percent haze)
##   2  BPTC  ground, rock, masonry and bark tiles and dressed features
##   3  BPTC  foliage atlases (their cut-out edges checked against the lossless edge at the near read)
##   4  DXT1  far-mass tiles with no cut-out, and nothing else
## Never compressed: figure sheets, the sky, interface pictures and lettering; DXT1 on any near tile,
## cut-out or figure. Prop sheets are in no step (story 036 lead ruling needed), so they stay lossless.
##
## Kinds are StringNames: `far_mass`, `ground`, `rock`, `masonry`, `bark`, `dressed_feature`,
## `foliage_atlas`, `prop_sheet`, `figure_sheet`, `sky`, `interface`.
class_name CompressionSteps
extends RefCounted

## The number of steps.
const STEPS: int = 4
## ADR-0020 Decision 10: a compressed texture's mean stays within 1 percent of a channel's range of
## the lossless one's (story 036 lead ruling needed: "1 percent a channel" read as of the full range,
## 2.55 in 255, not of the lossless mean).
const MEAN_SHIFT_SHARE: float = 0.01
## A channel's full range, in steps.
const CHANNEL_RANGE: float = 255.0
## The project setting BPTC needs on in any place that takes a step (ADR-0002 amendment, third).
const SETTING: String = "rendering/textures/vram_compression/import_s3tc_bptc"
## The importer's VRAM-compressed mode (`compress/mode` 2; 0 is lossless, story 028).
const VRAM_COMPRESSED: int = 2
## The kinds each step takes, by step (index 0 unused).
const STEP_KINDS: Array = [
	[],
	[&"far_mass"],
	[&"ground", &"rock", &"masonry", &"bark", &"dressed_feature"],
	[&"foliage_atlas"],
	[&"far_mass"],
]
## Bytes a 4 by 4 block holds, by step (index 0 unused): BPTC 16, DXT1 8.
const BLOCK_BYTES: PackedInt32Array = [0, 16, 16, 16, 8]
## Bytes a lossless texel holds (RGBA8).
const LOSSLESS_TEXEL_BYTES: int = 4
const CHANNELS: String = "RGBA"


## Whether `step` takes a texture of `kind` (`cutout`: it has a cut-out edge). Step 4, DXT1, takes
## only far-mass tiles with no cut-out.
static func takes(step: int, kind: StringName, cutout: bool) -> bool:
	if step < 1 or step > STEPS:
		return false
	if format_of(step) == Image.FORMAT_DXT1 and cutout:
		return false
	return (STEP_KINDS[step] as Array).has(kind)


## The format the engine holds a texture in after `step`: `FORMAT_BPTC_RGBA` or `FORMAT_DXT1`.
static func format_of(step: int) -> int:
	return Image.FORMAT_DXT1 if step == STEPS else Image.FORMAT_BPTC_RGBA


## The per-file import settings that apply `step` (names from the 4.7.2 importer's own `.import`
## output; probed: high quality imports BPTC, not high quality imports DXT1 for an opaque texture).
static func import_params(step: int) -> Dictionary:
	return {"compress/mode": VRAM_COMPRESSED, "compress/high_quality": format_of(step) == Image.FORMAT_BPTC_RGBA}


## Bytes a lossless `width` by `height` RGBA8 texture holds with its mipmaps down to 1 by 1.
static func lossless_bytes(width: int, height: int) -> int:
	var sum: int = 0
	var w: int = width
	var h: int = height
	while true:
		sum += w * h * LOSSLESS_TEXEL_BYTES
		if w == 1 and h == 1:
			break
		w = maxi(1, w >> 1)
		h = maxi(1, h >> 1)
	return sum


## Bytes the same texture holds after `step`, with its mipmaps, every level a whole number of blocks.
static func bytes_at(step: int, width: int, height: int) -> int:
	var sum: int = 0
	var w: int = width
	var h: int = height
	while true:
		sum += ceili(w / 4.0) * ceili(h / 4.0) * BLOCK_BYTES[step]
		if w == 1 and h == 1:
			break
		w = maxi(1, w >> 1)
		h = maxi(1, h >> 1)
	return sum


## The plan for a place's textures past `budget` bytes. Each row: `name`, `kind`, `cutout`, `width`,
## `height` and `bytes` (as the engine holds it lossless). Steps are taken whole and in order, only
## while the total is over the budget; under it nothing is compressed. A step in `refused` stops the
## plan before it: the place goes back to fewer textures. Returns `steps` (the last step taken),
## `compressed` (name to the step that set its format), `total` (bytes after the plan), `fits`, and
## `refused` (the step that stopped it, 0 when none).
static func plan(rows: Array[Dictionary], budget: int, refused: PackedInt32Array = PackedInt32Array()) -> Dictionary:
	var held: Dictionary = {}
	for row: Dictionary in rows:
		held[row["name"]] = int(row["bytes"])
	var compressed: Dictionary = {}
	var taken: int = 0
	var stopped: int = 0
	var total: int = _sum(held)
	for step: int in range(1, STEPS + 1):
		if total <= budget:
			break
		if refused.has(step):
			stopped = step
			break
		for row: Dictionary in rows:
			if not takes(step, row["kind"], bool(row["cutout"])):
				continue
			var size: int = bytes_at(step, int(row["width"]), int(row["height"]))
			if size < int(held[row["name"]]):
				held[row["name"]] = size
				compressed[row["name"]] = step
		taken = step
		total = _sum(held)
	return {"steps": taken, "compressed": compressed, "total": total, "fits": total <= budget, "refused": stopped}


## The mean of each channel (R, G, B, A, in steps of 255) over the top level of `image`; a
## block-compressed image is read as its decoded texels.
static func channel_means(image: Image) -> PackedFloat64Array:
	var level: Image = image.duplicate() as Image
	if level.is_compressed():
		level.decompress()
	level.clear_mipmaps()
	level.convert(Image.FORMAT_RGBA8)
	var data: PackedByteArray = level.get_data()
	var sums: PackedFloat64Array = PackedFloat64Array([0.0, 0.0, 0.0, 0.0])
	for i: int in range(0, data.size(), 4):
		for k: int in 4:
			sums[k] += data[i + k]
	var count: float = maxf(1.0, data.size() / 4.0)
	for k: int in 4:
		sums[k] /= count
	return sums


## Whether `step` may stand for `texture`: every channel's mean of `compressed` within
## `MEAN_SHIFT_SHARE` of the range of `lossless`'s. Returns `passed`, `shifts` (each channel's move,
## signed, in steps) and `line`, which names the texture, the step and the worst channel.
static func judge_means(texture: String, step: int, lossless: Image, compressed: Image) -> Dictionary:
	var before: PackedFloat64Array = channel_means(lossless)
	var after: PackedFloat64Array = channel_means(compressed)
	var shifts: PackedFloat64Array = PackedFloat64Array()
	var worst: int = 0
	for k: int in 4:
		shifts.append(after[k] - before[k])
		if absf(shifts[k]) > absf(shifts[worst]):
			worst = k
	var most: float = MEAN_SHIFT_SHARE * CHANNEL_RANGE
	var passed: bool = absf(shifts[worst]) <= most
	var line: String = "step %d %s %s: means moved R %+.3f G %+.3f B %+.3f A %+.3f in 255 (at most %.2f); worst %s" % [
			step, "passes" if passed else "refused for", texture, shifts[0], shifts[1], shifts[2], shifts[3], most, CHANNELS[worst]]
	return {"passed": passed, "shifts": shifts, "line": line}


## Empty when a place that took `steps_taken` steps may be imported, else the problem naming
## `SETTING` (BPTC is imported only with it on; it reads false in a new project, ADR-0020 V5).
static func setting_problem(steps_taken: int, setting_on: bool) -> String:
	if steps_taken <= 0 or setting_on:
		return ""
	return "the place takes compression step %d but %s is off (ADR-0002 amendment 2026-12-14, third)" % [steps_taken, SETTING]


static func _sum(held: Dictionary) -> int:
	var total: int = 0
	for name: Variant in held:
		total += int(held[name])
	return total
