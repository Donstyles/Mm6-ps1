# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
## P8: px -> units -> px round trip, the notifications that fire, and no loop with lay_out.
func _initialize() -> void:
	_run.call_deferred()
func _run() -> void:
	var p := DragPiece.new()
	p.force_editor_path = true
	root.add_child(p)
	await process_frame
	var d0 := p.derived
	print("P8a after lay_out: derived ", d0, " place_u ", p.place_u, " pos ", p.position, " size ", p.size)
	p.position = Vector2(101, 52)
	print("P8b move: derived +", p.derived - d0, " place_u ", p.place_u)
	p.size = Vector2(77, 31)
	print("P8c resize: place_u ", p.place_u)
	var before_pos := p.position; var before_size := p.size
	p.lay_out()
	print("P8d lay_out after drag: pos ", p.position, " (was ", before_pos, ") size ", p.size, " (was ", before_size, ")")
	# exhaustive round trip at scale 3 for many origins
	var bad := 0; var n := 0
	for ox in [0.0, 7.25, 8.0, 13.333, 2.5]:
		p.origin_u = Vector2(ox, ox)
		for px in range(-30, 1950):
			p._laying_out = true
			p.position = Vector2(px, px); p.size = Vector2(40, 40)
			p._laying_out = false
			p.derive()
			var want := p.position
			p.lay_out()
			n += 1
			if p.position != want: bad += 1
	print("P8f round trip at 3.0: ", n, " positions, ", bad, " moved")
	# at 1080p game scale 3 vs other preview scales
	for sc in [2.0, 2.5, 4.0]:
		p.preview_scale = sc; bad = 0
		for px in range(0, 1000):
			p._laying_out = true; p.position = Vector2(px, 0); p.size = Vector2(40, 40); p._laying_out = false
			p.derive(); var w := p.position; p.lay_out()
			if p.position != w: bad += 1
		print("P8g round trip at ", sc, ": 1000 positions, ", bad, " moved")
	quit()
