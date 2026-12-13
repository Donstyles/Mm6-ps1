## The picture test's one measuring helper (period rendering story 013; ADR-0002 Validation 1): the
## mean difference between a kept picture and a drawn one, the share of pixels off by more than 12,
## the worst pixel, the mean of a region and the ratio of one region to another, the verdict on
## one view, and the shadow-tone line of story 019 (`to_light`, `to_display`, `pass_sum_shortfall`,
## `keep_line`). Every shader story's figures come from this code. Pure: it reads no file and draws
## nothing, so its own tests run headless (`tests/unit/render/render_picture_measure_test.gd`).
##
## Units: a difference is in 8-bit steps (0 to 255), taken per RGB channel; alpha is ignored. The
## mean is over every pixel and all three channels. A pixel is "off by more than 12" when its
## largest channel difference is above 12.
##
## Example:
## [codeblock]
## var verdict: Dictionary = PictureMeasure.judge("stand_in_corridor", kept, drawn,
##         RenderingServer.get_current_rendering_method(), RenderingServer.get_video_adapter_name())
## print(verdict["line"])    # PICTURE PASS view stand_in_corridor: mean 0.000 in 255, ...
## [/codeblock]
class_name PictureMeasure
extends RefCounted

## A view drawn and found within the record's limits.
const PASS: String = "PASS"
## A view drawn, compared and found off (or of the wrong size).
const FAIL: String = "FAIL"
## A view that could not be compared: never a pass.
const NOT_RUN: String = "NOT RUN"
## A view drawn under the other renderer and left out of the compare by its mark (story 027;
## ADR-0002 Decision 3: views with a dynamic light or an additive effect are not compared).
const NOT_COMPARED: String = "NOT COMPARED"
## ADR-0002 Validation 2: under the other renderer a view's mean difference from its Compatibility
## picture must be under this, in 8-bit steps. A mean only: no share line is named.
const OTHER_MEAN_LIMIT: float = 3.0
## A view script's constants that keep it out of the other renderer's compare, and the words each
## is reported by (story 027). A view sets them true in its own script.
const MARKS: Dictionary = {"HAS_DYNAMIC_LIGHT": "has a dynamic light", "HAS_ADDITIVE_EFFECT": "has an additive effect"}
## ADR-0002 Validation 1: the mean difference must be under this, in 8-bit steps.
const MEAN_LIMIT: float = 2.0
## ADR-0002 Validation 1: a pixel off by more than this many steps counts against the share.
const OFF_STEPS: int = 12
## ADR-0002 Validation 1: the share of pixels off by more than `OFF_STEPS` must be under this.
const OFF_SHARE_LIMIT: float = 0.001
## The only renderer whose pictures are kept (ADR-0002 D1).
const METHOD: String = "gl_compatibility"
## The only driver whose pictures are kept: the container's software OpenGL.
const DRIVER: String = "llvmpipe"


## Why pictures drawn by `method` on the adapter named `adapter` cannot be compared with the kept
## ones, or "" when they can.
static func renderer_problem(method: String, adapter: String) -> String:
	if method != METHOD:
		return "the renderer is '%s', not %s" % [method, METHOD]
	if not adapter.to_lower().contains(DRIVER):
		return "the driver is '%s', not %s" % [adapter, DRIVER]
	return ""


## True when `image` is null, has no pixels, or every pixel is the same colour (the engine drew
## nothing: a view always has structure).
static func is_blank(image: Image) -> bool:
	if image == null or image.is_empty():
		return true
	var data: PackedByteArray = _rgba8(image).get_data()
	for i: int in range(4, data.size(), 4):
		if data[i] != data[0] or data[i + 1] != data[1] or data[i + 2] != data[2]:
			return false
	return true


## Compares two pictures of the same size. Returns `{"mean": float, "share_over": float,
## "worst_diff": int, "worst_at": Vector2i, "kept_rgb": Color, "drawn_rgb": Color}`; `worst_at` is
## the first pixel (row by row) with the largest channel difference. Both must be non-empty and
## the same size (`judge` checks this first).
static func compare(kept: Image, drawn: Image) -> Dictionary:
	var a: PackedByteArray = _rgba8(kept).get_data()
	var b: PackedByteArray = _rgba8(drawn).get_data()
	var width: int = kept.get_width()
	var pixels: int = a.size() / 4
	var total: int = 0
	var over: int = 0
	var worst: int = -1
	var worst_index: int = 0
	for i: int in range(0, a.size(), 4):
		var dr: int = absi(a[i] - b[i])
		var dg: int = absi(a[i + 1] - b[i + 1])
		var db: int = absi(a[i + 2] - b[i + 2])
		total += dr + dg + db
		var most: int = maxi(dr, maxi(dg, db))
		if most > OFF_STEPS:
			over += 1
		if most > worst:
			worst = most
			worst_index = i / 4
	var at: Vector2i = Vector2i(worst_index % width, worst_index / width)
	return {
		"mean": float(total) / float(pixels * 3),
		"share_over": float(over) / float(pixels),
		"worst_diff": worst,
		"worst_at": at,
		"kept_rgb": kept.get_pixelv(at),
		"drawn_rgb": drawn.get_pixelv(at),
	}


## The verdict on one view: `{"status": PASS|FAIL|NOT_RUN, "passed": bool, "line": String}` plus
## `compare`'s figures when it compared. NOT RUN (never passed) when the renderer or driver is not
## the kept pictures' own, there is no kept picture, or the drawn picture is missing or blank; FAIL
## when the sizes differ or the figures are over the record's limits. `line` begins
## `PICTURE <status> view <view>` and gives the reason, the figures and the worst pixel.
static func judge(view: String, kept: Image, drawn: Image, method: String, adapter: String) -> Dictionary:
	var problem: String = renderer_problem(method, adapter)
	if problem != "":
		return _verdict(NOT_RUN, view, problem)
	if kept == null or kept.is_empty():
		return _verdict(NOT_RUN, view, "no kept picture (keep one on purpose: bash tests/picture/run_picture.sh --keep %s --reason \"...\")" % view)
	if drawn == null or drawn.is_empty():
		return _verdict(NOT_RUN, view, "the engine drew no picture")
	if is_blank(drawn):
		return _verdict(NOT_RUN, view, "the drawn picture is blank (one colour): the engine drew nothing")
	if drawn.get_size() != kept.get_size():
		return _verdict(FAIL, view, "the picture is the wrong size: drawn %dx%d, kept %dx%d" % [
				drawn.get_width(), drawn.get_height(), kept.get_width(), kept.get_height()])
	var figures: Dictionary = compare(kept, drawn)
	var ok: bool = figures["mean"] < MEAN_LIMIT and figures["share_over"] < OFF_SHARE_LIMIT
	var at: Vector2i = figures["worst_at"]
	var k: Color = figures["kept_rgb"]
	var d: Color = figures["drawn_rgb"]
	var text: String = "mean %.3f in 255 (under %.3f to pass), %.3f%% of pixels off by more than %d (under %.3f%% to pass), worst pixel (%d, %d) off by %d: kept %d,%d,%d drawn %d,%d,%d" % [
			figures["mean"], MEAN_LIMIT, figures["share_over"] * 100.0, OFF_STEPS, OFF_SHARE_LIMIT * 100.0,
			at.x, at.y, figures["worst_diff"], k.r8, k.g8, k.b8, d.r8, d.g8, d.b8]
	var verdict: Dictionary = _verdict(PASS if ok else FAIL, view, text)
	verdict.merge(figures)
	return verdict


## The mean of the RGB channels over `rect`, in 8-bit steps.
static func region_mean(image: Image, rect: Rect2i) -> float:
	var region: Image = _rgba8(image).get_region(rect)
	var data: PackedByteArray = region.get_data()
	var total: int = 0
	for i: int in range(0, data.size(), 4):
		total += data[i] + data[i + 1] + data[i + 2]
	return float(total) / float(maxi(1, data.size() / 4 * 3))


## `region_mean` of `a` divided by `region_mean` of `b` (0 when `b` is black).
static func region_ratio(image: Image, a: Rect2i, b: Rect2i) -> float:
	var below: float = region_mean(image, b)
	return 0.0 if below == 0.0 else region_mean(image, a) / below


## The measure of light a display value `c` (0 to 1) stands for: the sRGB curve, as `to_light()` in
## `screen.gdshaderinc` has it.
static func to_light(c: float) -> float:
	return c / 12.92 if c < 0.04045 else pow((c + 0.055) / 1.055, 2.4)


## `to_light()`'s inverse: a measure of light back to a display value (0 to 1; light under 0 is black).
## Also Godot's output curve, the one Decision 7's worked figure is taken with (ADR-0002).
static func to_display(l: float) -> float:
	if l <= 0.0:
		return 0.0
	return l * 12.92 if l < 0.0031308 else 1.055 * pow(l, 1.0 / 2.4) - 0.055


## ADR-0002 Decision 7's worked figure, in 8-bit steps: the most two passes added as display values,
## each kept at exactly `keep` of its own light, can fall short of `keep` of the whole pixel taken back
## through `to_light()` (about 5.5 at 0.30, 8.2 at 0.12). Worked over every pair of passes whose sum is
## on screen, on a grid of `steps` per display unit.
static func pass_sum_shortfall(keep: float, steps: int = 200) -> float:
	var most: float = 0.0
	for i: int in steps + 1:
		for j: int in range(i, steps + 1 - i):
			var a: float = float(i) / float(steps)
			var b: float = float(j) / float(steps)
			var whole: float = to_display(keep * to_light(a + b))
			most = maxf(most, (whole - to_display(keep * to_light(a)) - to_display(keep * to_light(b))) * 255.0)
	return most


## ADR-0002 Validation 25's line: each pixel of the pass `drawn - drawn_minus` must be at least
## `to_display(keep x to_light(reference - reference_minus))`, per channel (`keep` per channel).
## `drawn_minus` and `reference_minus` may be null (the pass is the whole picture). A pixel with any
## channel of `clip_from` at 255 is counted as clipped and not judged (`clip_from` may be null). All
## pictures the same size. Returns `{"worst": float, "worst_at": Vector2i, "worst_channel": int,
## "worst_drawn": int, "worst_line": float, "worst_by_channel": Vector3, "judged": int, "clipped": int}`:
## `worst` is the largest shortfall (line less drawn) in 8-bit steps over the judged pixels, negative
## when every pixel is above its line; `worst_drawn` the pass's drawn value there and `worst_line` its
## line, in steps; `judged` and `clipped` count pixels.
static func keep_line(drawn: Image, drawn_minus: Image, reference: Image, reference_minus: Image, keep: Vector3, clip_from: Image) -> Dictionary:
	var d: PackedByteArray = _rgba8(drawn).get_data()
	var r: PackedByteArray = _rgba8(reference).get_data()
	var dm: PackedByteArray = _rgba8(drawn_minus).get_data() if drawn_minus != null else PackedByteArray()
	var rm: PackedByteArray = _rgba8(reference_minus).get_data() if reference_minus != null else PackedByteArray()
	var clip: PackedByteArray = _rgba8(clip_from).get_data() if clip_from != null else PackedByteArray()
	# The line for every reference value 0 to 255, per channel: the pictures hold 8-bit steps only.
	var lines: Array[PackedFloat32Array] = []
	for channel: int in 3:
		var table: PackedFloat32Array = PackedFloat32Array()
		table.resize(256)
		for v: int in 256:
			table[v] = to_display(keep[channel] * to_light(float(v) / 255.0)) * 255.0
		lines.append(table)
	var width: int = drawn.get_width()
	var worst: float = -256.0
	var worst_index: int = 0
	var worst_channel: int = 0
	var worst_drawn: int = 0
	var worst_line: float = 0.0
	var by_channel: Vector3 = Vector3(-256.0, -256.0, -256.0)
	var judged: int = 0
	var clipped: int = 0
	for i: int in range(0, d.size(), 4):
		if not clip.is_empty() and (clip[i] == 255 or clip[i + 1] == 255 or clip[i + 2] == 255):
			clipped += 1
			continue
		judged += 1
		for channel: int in 3:
			var pass_drawn: int = d[i + channel] - (dm[i + channel] if not dm.is_empty() else 0)
			var pass_reference: int = clampi(r[i + channel] - (rm[i + channel] if not rm.is_empty() else 0), 0, 255)
			var line: float = lines[channel][pass_reference]
			var short: float = line - float(pass_drawn)
			if short > by_channel[channel]:
				by_channel[channel] = short
			if short > worst:
				worst = short
				worst_index = i / 4
				worst_channel = channel
				worst_drawn = pass_drawn
				worst_line = line
	return {
		"worst": worst,
		"worst_at": Vector2i(worst_index % width, worst_index / width),
		"worst_channel": worst_channel,
		"worst_drawn": worst_drawn,
		"worst_line": worst_line,
		"worst_by_channel": by_channel,
		"judged": judged,
		"clipped": clipped,
	}


## The marks a view carries, from its script's constant map (`GDScript.get_script_constant_map()`):
## the words of every `MARKS` constant set true, in `MARKS`' order. Empty for an unmarked view.
static func view_marks(constants: Dictionary) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	for key: String in MARKS:
		if constants.get(key, false) == true:
			found.append(MARKS[key])
	return found


## The other renderer's verdict on one view (story 027; ADR-0002 Validation 2, ADVISORY): `kept` is
## the view's Compatibility picture, `drawn` the same view drawn by `method` (Mobile or Forward+),
## `marks` the view's marks (`view_marks`). NOT RUN when `method` is Compatibility itself, no kept
## picture exists, or the drawing is missing or blank (a marked view must still draw); NOT COMPARED
## when the view is marked, naming the marks; FAIL on a size difference or a mean of
## `OTHER_MEAN_LIMIT` or more; else PASS. Every line says ADVISORY. Same keys as `judge`.
static func judge_other(view: String, kept: Image, drawn: Image, method: String, marks: PackedStringArray) -> Dictionary:
	var tag: String = "(ADVISORY, %s against %s)" % [method, METHOD]
	if method == METHOD:
		return _verdict(NOT_RUN, view, "%s the renderer is %s itself: run it with --renderer mobile" % [tag, METHOD])
	if drawn == null or drawn.is_empty() or is_blank(drawn):
		return _verdict(NOT_RUN, view, "%s the engine drew nothing (a missing or one-colour picture)" % tag)
	if not marks.is_empty():
		return _verdict(NOT_COMPARED, view, "%s drawn, not compared: %s (ADR-0002 Decision 3)" % [tag, ", ".join(marks)])
	if kept == null or kept.is_empty():
		return _verdict(NOT_RUN, view, "%s no Compatibility picture is kept for it" % tag)
	if drawn.get_size() != kept.get_size():
		return _verdict(FAIL, view, "%s the picture is the wrong size: drawn %dx%d, kept %dx%d" % [
				tag, drawn.get_width(), drawn.get_height(), kept.get_width(), kept.get_height()])
	var figures: Dictionary = compare(kept, drawn)
	var ok: bool = figures["mean"] < OTHER_MEAN_LIMIT
	var text: String = "%s mean %.3f in 255 (under %.3f to pass), %.3f%% of pixels off by more than %d (reported only), worst %d" % [
			tag, figures["mean"], OTHER_MEAN_LIMIT, figures["share_over"] * 100.0, OFF_STEPS, figures["worst_diff"]]
	var verdict: Dictionary = _verdict(PASS if ok else FAIL, view, text)
	verdict.merge(figures)
	return verdict


static func _verdict(status: String, view: String, reason: String) -> Dictionary:
	return {"status": status, "passed": status == PASS, "line": "PICTURE %s view %s: %s" % [status, view, reason]}


static func _rgba8(image: Image) -> Image:
	if image.get_format() == Image.FORMAT_RGBA8:
		return image
	var copy: Image = image.duplicate() as Image
	copy.convert(Image.FORMAT_RGBA8)
	return copy
