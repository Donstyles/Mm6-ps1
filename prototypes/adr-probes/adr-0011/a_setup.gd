# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
func _initialize() -> void:
	_run.call_deferred()
func _run() -> void:
	var ps: PackedScene = load("res://screen.tscn")
	var s := ps.instantiate() as ProbeScreen
	s.setup(2.625)
	root.add_child(s)
	var f := s.get_node("%First") as ProbePiece
	print("First size ", f.size, " expect ", Vector2(roundi(50*2.625), roundi(20*2.625)))
	var l := Label.new()
	l.text = "A rather long line of words"
	root.add_child(l)
	await process_frame
	l.size = Vector2(10, 5)
	print("Label size after set small: ", l.size, " min ", l.get_combined_minimum_size())
	l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	await process_frame
	l.size = Vector2(10, 5)
	print("Label with ellipsis size: ", l.size, " min ", l.get_combined_minimum_size())
	l.autowrap_mode = TextServer.AUTOWRAP_WORD
	l.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	await process_frame
	l.size = Vector2(60, 5)
	await process_frame
	print("Label autowrap width 60: ", l.size, " lines ", l.get_line_count())
	var p := ProbePiece.new()
	root.add_child(p)
	await process_frame
	p.size = Vector2(3, 3)
	await process_frame
	print("Piece with zero min, size set 3x3: ", p.size, " draws ", p.draws)
	p.queue_redraw(); p.queue_redraw()
	await process_frame
	print("draws after two queue_redraw in one frame: ", p.draws)
	await process_frame
	print("draws after an idle frame: ", p.draws)
	p.offset_transform_enabled = true
	p.offset_transform_position = Vector2(0, -16)
	await process_frame
	print("offset transform: position ", p.position, " rect ", p.get_rect(), " global xform origin ", p.get_global_transform().origin, " canvas xform ", p.get_global_transform_with_canvas().origin)
	quit()
