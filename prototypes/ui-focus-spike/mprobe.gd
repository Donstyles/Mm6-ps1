# PROTOTYPE - NOT FOR PRODUCTION
# Probe: which synthetic mouse paths make the GUI see hover and clicks.
extends Node
func _ready() -> void:
	var b := Button.new(); b.position = Vector2(100,100); b.size = Vector2(200,50); add_child(b)
	var log := []
	b.mouse_entered.connect(func(): log.append("enter"))
	b.pressed.connect(func(): log.append("pressed"))
	b.focus_entered.connect(func(): log.append("focus"))
	await get_tree().process_frame
	var vp := get_viewport()
	print("MP|mouse_mode=", Input.mouse_mode, " feature_mouse=", DisplayServer.has_feature(DisplayServer.FEATURE_MOUSE))
	for path in ["push", "push_notified", "parse", "warp_input", "warp_vp"]:
		vp.gui_release_focus(); log.clear()
		var off := InputEventMouseMotion.new(); off.position = Vector2(700,600); off.global_position = off.position
		vp.push_input(off); Input.parse_input_event(off)
		await get_tree().process_frame; await get_tree().process_frame
		log.clear()
		var p := Vector2(150, 125)
		match path:
			"push":
				var e := InputEventMouseMotion.new(); e.position = p; e.global_position = p; vp.push_input(e)
			"push_notified":
				vp.notify_mouse_entered()
				var e := InputEventMouseMotion.new(); e.position = p; e.global_position = p; vp.push_input(e)
			"parse":
				var e := InputEventMouseMotion.new(); e.position = p; e.global_position = p; Input.parse_input_event(e)
			"warp_input":
				Input.warp_mouse(p)
			"warp_vp":
				vp.warp_mouse(p)
		await get_tree().process_frame; await get_tree().process_frame
		var hov := vp.gui_get_hovered_control()
		for pr in [true, false]:
			var e := InputEventMouseButton.new(); e.position = p; e.global_position = p; e.button_index = MOUSE_BUTTON_LEFT; e.pressed = pr
			e.button_mask = MOUSE_BUTTON_MASK_LEFT if pr else 0
			if path == "parse": Input.parse_input_event(e)
			else: vp.push_input(e)
			await get_tree().process_frame
		print("MP|", path, "|hovered=", hov, "|vp_mouse=", vp.get_mouse_position(), "|log=", log, "|owner=", vp.gui_get_focus_owner())
	get_tree().quit()
