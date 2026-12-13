## Period rendering story 021 (lead carry-over, story 020 ruling 6; art bible "How a wood is lit"):
## the sun flecks' pattern is one fixed image, the same pixels on every call (a fixed hash, no chance
## and no clock: flecks do not move), 256 by 256 RGB8, red the soft spots and green the slow noise of the gaps. It
## leaves whole stretches empty, holds both full spots and soft edges, and repeats without a seam.
## The image is made in memory; nothing is read from or written to a file.
extends "res://tests/support/test_case.gd"

## A seam shows as a jump between the last column and the first (or row) much larger than between
## two neighbours inside: the mean step across the wrap may be at most this many times the inside's.
const SEAM_RATIO_MAX: float = 2.0
## Whole stretches empty, and flecks somewhere: the share of texels whose spot value is 0 or full.
const EMPTY_SHARE_MIN: float = 0.3
const FULL_SHARE_MIN: float = 0.01
## Soft edges: some texels sit between none and full.
const SOFT_SHARE_MIN: float = 0.05


func _red(image: Image, x: int, y: int) -> float:
	return image.get_pixel(x, y).r


func test_two_calls_give_the_same_pixels() -> void:
	# Act
	var first: Image = DapplePattern.image()
	var second: Image = DapplePattern.image()
	# Assert
	assert_eq(first.get_data(), second.get_data())


func test_the_image_is_256_square_rgb8() -> void:
	var image: Image = DapplePattern.image()
	assert_eq(image.get_size(), Vector2i(DapplePattern.SIDE, DapplePattern.SIDE))
	assert_eq(DapplePattern.SIDE, 256)
	assert_eq(image.get_format(), Image.FORMAT_RGB8)
	assert_false(image.has_mipmaps(), "no mipmaps: a far road's flecks must not average away")


func test_a_draw_is_fixed_and_spread_from_0_to_1() -> void:
	# Arrange
	var low: float = 1.0
	var high: float = 0.0
	var sum: float = 0.0
	var count: int = 1000
	# Act
	for n: int in count:
		var v: float = DapplePattern.draw(n)
		assert_eq(v, DapplePattern.draw(n), "draw(%d) is the same every call" % n)
		low = minf(low, v)
		high = maxf(high, v)
		sum += v
	# Assert
	assert_ge(low, 0.0)
	assert_true(high < 1.0, "under 1")
	assert_le(low, 0.01, "reaches near 0")
	assert_ge(high, 0.99, "reaches near 1")
	assert_almost_eq(sum / count, 0.5, 0.03, "spread evenly")


func test_spots_leave_whole_stretches_empty_and_have_soft_edges() -> void:
	# Arrange
	var image: Image = DapplePattern.image()
	var empty: int = 0
	var full: int = 0
	var soft: int = 0
	# Act
	for y: int in DapplePattern.SIDE:
		for x: int in DapplePattern.SIDE:
			var r: float = _red(image, x, y)
			if r <= 0.0:
				empty += 1
			elif r >= 0.99:
				full += 1
			else:
				soft += 1
	# Assert
	var all: float = float(DapplePattern.SIDE * DapplePattern.SIDE)
	assert_ge(empty / all, EMPTY_SHARE_MIN, "empty share")
	assert_ge(full / all, FULL_SHARE_MIN, "full share")
	assert_ge(soft / all, SOFT_SHARE_MIN, "soft share")


func test_the_gaps_noise_spans_its_range() -> void:
	var image: Image = DapplePattern.image()
	var low: float = 1.0
	var high: float = 0.0
	for y: int in range(0, DapplePattern.SIDE, 4):
		for x: int in range(0, DapplePattern.SIDE, 4):
			var g: float = image.get_pixel(x, y).g
			low = minf(low, g)
			high = maxf(high, g)
	assert_le(low, 0.3, "the gaps noise reaches below the fleck cut's lower end")
	assert_ge(high, 0.52, "the gaps noise reaches above the fleck cut's upper end")


func test_it_repeats_without_a_seam() -> void:
	# Arrange
	var image: Image = DapplePattern.image()
	var last: int = DapplePattern.SIDE - 1
	var across_wrap: float = 0.0
	var inside: float = 0.0
	# Act: the mean step from the last column to the first against the step between two inner columns,
	# and the same for rows, in red and green.
	for i: int in DapplePattern.SIDE:
		for channel: int in 2:
			across_wrap += absf(image.get_pixel(last, i)[channel] - image.get_pixel(0, i)[channel])
			across_wrap += absf(image.get_pixel(i, last)[channel] - image.get_pixel(i, 0)[channel])
			inside += absf(image.get_pixel(127, i)[channel] - image.get_pixel(128, i)[channel])
			inside += absf(image.get_pixel(i, 127)[channel] - image.get_pixel(i, 128)[channel])
	# Assert
	assert_le(across_wrap, inside * SEAM_RATIO_MAX, "step across the wrap %.2f against inside %.2f" % [across_wrap, inside])
