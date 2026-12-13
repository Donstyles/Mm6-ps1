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
##   3  BPTC  foliage atlases (their cut-out edges checked against the lossless edge at the near read);
##            REFUSED for cut-out foliage atlases (story 036b lead ruling 1, `STEP_3_CUTOUT_REFUSAL`)
##   4  DXT1  far-mass tiles with no cut-out, and nothing else; REFUSED for a place whose haze at
##            100 m is under 30 percent (story 036b lead ruling 5, `step_4_refusal`; story 036c)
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
## ADR-0020: a far mass stands more than this many metres from any path (its nearest view; story 036b).
const FAR_MASS_NEAREST: float = 100.0
## ADR-0020: a far mass stands under at least this much haze; a far-mass step is judged at it (story
## 036, Lead rulings after the sign-off, 3).
const FAR_MASS_HAZE_LEAST: float = 0.30
## A block's side in texels (BPTC and DXT1 alike).
const BLOCK: int = 4
## Story 036b lead ruling 1 (2026-12-14): step 3 is refused for cut-out foliage atlases. Judged over
## the card's own covered pixels (story 036b), BPTC on the stand-in atlas `leafcard.png` put 0.7421
## percent of the covered pixels off by more than 12 in 255 on story 028's near card at 2.2 m (35,169
## covered; mean 1.4628) and 0.5728 percent on a leaf card 1 m ahead filling the frame (267,277 covered;
## mean 1.3685), against the picture test's 0.1 percent; the block-edge contrast over drawn texels rose
## from 1.005 to 1.239 (llvmpipe, 2026-12-13). The measure stands and is not loosened: a cut-out foliage
## atlas stays lossless at every step, and a place that needs more savings goes back to fewer textures.
const STEP_3_CUTOUT_REFUSAL: String = "step 3 (BPTC) is refused for cut-out foliage atlases: off by more than 12 on 0.74 percent of a near card's covered pixels and 0.57 percent at 1 m, against 0.1 percent (story 036b lead ruling 1); the atlas stays lossless"


## Whether `step` takes a texture of `kind` (`cutout`: it has a cut-out edge). Step 4, DXT1, takes
## only far-mass tiles with no cut-out; no step takes a texture its `refusal()` names (step 3 and a
## cut-out foliage atlas).
static func takes(step: int, kind: StringName, cutout: bool) -> bool:
	if step < 1 or step > STEPS:
		return false
	if format_of(step) == Image.FORMAT_DXT1 and cutout:
		return false
	if refusal(step, kind, cutout) != "":
		return false
	return (STEP_KINDS[step] as Array).has(kind)


## The named refusal of `step` for a texture of `kind` (`cutout`: it has a cut-out edge), or empty when
## the step is not refused for it. One today: `STEP_3_CUTOUT_REFUSAL`, step 3 for a cut-out foliage
## atlas (story 036b lead ruling 1).
static func refusal(step: int, kind: StringName, cutout: bool) -> String:
	if step == 3 and kind == &"foliage_atlas" and cutout:
		return STEP_3_CUTOUT_REFUSAL
	return ""


## The haze at `FAR_MASS_NEAREST` (100 m) in the place `manifest` gives: `HazeFormulas.haze_amount` over
## its haze figures, with the haze's end as the bridge writes it (`HazeFormulas.haze_end` of its
## `far_far`, its `view_far`, then `knob_view_far`, the view knob's). 0.0 with no manifest or no haze
## figures: such a place stands in clear air (story 036c).
##
## Example:
## [codeblock]
## var haze: float = CompressionSteps.haze_at_nearest(manifest, view_knobs.view_far)
## [/codeblock]
static func haze_at_nearest(manifest: PlaceManifest, knob_view_far: float) -> float:
	if manifest == null or manifest.haze == null:
		return 0.0
	var end: float = HazeFormulas.haze_end(manifest.far_far, manifest.view_far, knob_view_far)
	return HazeFormulas.haze_amount(FAR_MASS_NEAREST, manifest.haze.reach, manifest.haze.curve,
			manifest.haze.most, end)


## The named refusal of step 4 for place `place_id`, whose haze at 100 m is `haze_at_100`
## (`haze_at_nearest`), or empty when step 4 stands. Story 036b lead ruling 5 (story 036c): DXT1 on a
## plain far mass passed the mean judge only under at least `FAR_MASS_HAZE_LEAST` haze at 100 m (with
## none its masked mean moved 2.48 in 255, over the 2.0 limit), so a place under it takes no step 4.
## Exactly `FAR_MASS_HAZE_LEAST` takes it. The reason names the place and the figure, for the bake's
## report line.
##
## Example:
## [codeblock]
## CompressionSteps.step_4_refusal(&"clear_overlook", 0.12)   # "step 4 (DXT1) is refused for place ..."
## [/codeblock]
static func step_4_refusal(place_id: StringName, haze_at_100: float) -> String:
	if haze_at_100 >= FAR_MASS_HAZE_LEAST:
		return ""
	return ("step 4 (DXT1) is refused for place '%s': its haze at %d m is %.4f, under %.2f (story 036b lead"
			+ " ruling 5); its far mass takes no DXT1 and the place goes back to fewer textures") % [
			place_id, int(FAR_MASS_NEAREST), haze_at_100, FAR_MASS_HAZE_LEAST]


## The steps refused for a whole place, for `plan`'s `refused`: step 4 when `step_4_refusal` names it
## for `place_id` at `haze_at_100`, else none.
##
## Example:
## [codeblock]
## var refused: PackedInt32Array = CompressionSteps.place_refused_steps(place_id, haze)
## var result: Dictionary = CompressionSteps.plan(rows, budget, refused)
## [/codeblock]
static func place_refused_steps(place_id: StringName, haze_at_100: float) -> PackedInt32Array:
	if step_4_refusal(place_id, haze_at_100) != "":
		return PackedInt32Array([STEPS])
	return PackedInt32Array()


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


## A view's figures over the pixels the surface covers only (story 036b): a pixel counts when its alpha
## is above 0 in either picture (both drawn over a transparent background in the same frame, so the
## alpha is the coverage mask). Answers `covered` (the count), `mean` (the mean R, G, B difference in
## steps of 255 over the covered pixels), `share_over` (the share of covered pixels with a channel off
## by more than `off_steps`) and `worst_diff`; all 0 when nothing is covered.
##
## Example:
## [codeblock]
## var figures: Dictionary = CompressionSteps.compare_covered(lossless_view, compressed_view, 12)
## var mean_off: float = figures["mean"]   # over figures["covered"] pixels
## [/codeblock]
static func compare_covered(lossless: Image, compressed: Image, off_steps: int) -> Dictionary:
	var a: PackedByteArray = _rgba8(lossless).get_data()
	var b: PackedByteArray = _rgba8(compressed).get_data()
	var covered: int = 0
	var total: int = 0
	var over: int = 0
	var worst: int = 0
	for i: int in range(0, mini(a.size(), b.size()), 4):
		if a[i + 3] == 0 and b[i + 3] == 0:
			continue
		covered += 1
		var dr: int = absi(a[i] - b[i])
		var dg: int = absi(a[i + 1] - b[i + 1])
		var db: int = absi(a[i + 2] - b[i + 2])
		total += dr + dg + db
		var most: int = maxi(dr, maxi(dg, db))
		if most > off_steps:
			over += 1
		worst = maxi(worst, most)
	if covered == 0:
		return {"covered": 0, "mean": 0.0, "share_over": 0.0, "worst_diff": 0}
	return {"covered": covered, "mean": float(total) / float(covered * 3), "share_over": float(over) / float(covered), "worst_diff": worst}


## The block-edge contrast of `image`'s top level: the mean step across `BLOCK`-texel block seams over
## the mean step inside blocks (1 when the seams are like any other texel step; higher when the blocks
## show). A step between two texels counts only when both are drawn: alpha at least `alpha_floor` (0 to
## 1) in `alpha_from`'s top level, the lossless texture, so both pictures leave out the same texels
## (story 036b: transparent texels left out). `alpha_floor` 0 counts every texel.
static func block_edge_contrast(image: Image, alpha_from: Image, alpha_floor: float) -> float:
	var top: Image = _rgba8(image)
	var mask: PackedByteArray = _rgba8(alpha_from).get_data()
	var data: PackedByteArray = top.get_data()
	var w: int = top.get_width()
	var floor_steps: int = ceili(alpha_floor * CHANNEL_RANGE - 0.0001)
	var seam: float = 0.0
	var inside: float = 0.0
	var seams: int = 0
	var insides: int = 0
	for y: int in top.get_height():
		for x: int in range(1, w):
			var i: int = (y * w + x) * 4
			if mask[i + 3] < floor_steps or mask[i - 1] < floor_steps:
				continue
			var step: int = absi(data[i] - data[i - 4]) + absi(data[i + 1] - data[i - 3]) + absi(data[i + 2] - data[i - 2])
			if x % BLOCK == 0:
				seam += step
				seams += 1
			else:
				inside += step
				insides += 1
	return (seam / maxf(1.0, seams)) / maxf(0.001, inside / maxf(1.0, insides))


## The haze reach (m) at which the near curve (`HazeFormulas.haze_amount`, before its knee) gives
## `FAR_MASS_HAZE_LEAST` at `FAR_MASS_NEAREST` for `curve`: d / (-ln(1 - h))^(1 / curve).
static func far_mass_haze_reach(curve: float) -> float:
	return FAR_MASS_NEAREST / pow(-log(1.0 - FAR_MASS_HAZE_LEAST), 1.0 / maxf(curve, 0.0001))


## Empty when a place that took `steps_taken` steps may be imported, else the problem naming
## `SETTING` (BPTC is imported only with it on; it reads false in a new project, ADR-0020 V5).
static func setting_problem(steps_taken: int, setting_on: bool) -> String:
	if steps_taken <= 0 or setting_on:
		return ""
	return "the place takes compression step %d but %s is off (ADR-0002 amendment 2026-12-14, third)" % [steps_taken, SETTING]


## The top level of `image`, decoded, as RGBA8.
static func _rgba8(image: Image) -> Image:
	var top: Image = image.duplicate() as Image
	if top.is_compressed():
		top.decompress()
	top.clear_mipmaps()
	top.convert(Image.FORMAT_RGBA8)
	return top


static func _sum(held: Dictionary) -> int:
	var total: int = 0
	for name: Variant in held:
		total += int(held[name])
	return total
