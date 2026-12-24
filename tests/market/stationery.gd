## Rendered regression check. Run with a disposable XDG_DATA_HOME and WARD_TEST_DIR.
## Optionally pass an existing capture directory after --.
extends SceneTree

var game: Node
var failures := 0

func _initialize() -> void:
	var tmp := OS.get_environment("WARD_TEST_DIR")
	if tmp.is_empty() or not OS.get_user_data_dir().begins_with(tmp+"/") or DisplayServer.get_name()=="headless":
		push_error("Use an isolated data directory and a rendering display.")
		quit(1)
		return
	await process_frame
	game = load("res://src/market/market.tscn").instantiate()
	root.add_child(game)
	for k: int in 8: await physics_frame
	await capture("watch",Vector2(0,game.hud.height*.24),Vector2(418,166))
	game._use()
	await capture("district",Vector2(116,40)-game.hud.centre,Vector2(146,41))
	game._pause()
	await capture("pause")
	game.options.open(game)
	await capture("preferences")
	game.options._change_tab(2)
	game.pad_test.opened = true
	await capture("controller")
	game.pad_test.opened = false
	game._show(game.Mode.OFFER)
	await capture("sable")
	game.rite.accept()
	game.trade.open(game,true)
	await capture("shop")
	game.trade.herbal.opened = true
	await capture("herbal")
	game.rite.formed = true
	game.companions.open(game,true)
	await capture("company")
	game.forge.open(game)
	await capture("forge")
	game.school.open(game)
	await capture("school")
	game.atlas.open(game)
	await capture("map")
	game.journal.open(game)
	await capture("journal")
	game._form(false)
	await capture("formation")
	game.clips.stop(game)
	OS.delay_msec(150)
	game.queue_free()
	for k: int in 5: await process_frame
	quit(1 if failures else 0)

func capture(label: String, offset := Vector2.ZERO, extent := Vector2(504,266)) -> void:
	game.hud.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var frame := root.get_texture().get_image()
	var center: Vector2 = game.hud.centre+offset
	var warm := 0
	var ink := 0
	# Sample the interior only. Paper should dominate, with contrasting ink.
	for y: int in 60:
		for x: int in 120:
			var p: Vector2 = center+extent*(Vector2((x+.5)/120.,(y+.5)/60.)-Vector2(.5,.5))
			var c := frame.get_pixelv(Vector2i(p*game.hud.factor))
			if c.r>.66 and c.g>.53 and c.r>c.b+.09: warm += 1
			if c.g<.42 and c.b<.4: ink += 1
	var ok := warm>4100 and ink>42
	if not ok: failures += 1
	print("PASS " if ok else "FAIL ",label," paper ",warm," ink ",ink)
	var args := OS.get_cmdline_user_args()
	if not args.is_empty() and frame.save_png(args[0].path_join(label+".png"))!=OK:
		failures += 1
