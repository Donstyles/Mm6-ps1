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
	if not is_instance_valid(game.hud):
		push_error("Market did not initialize. Check the prepared scene.")
		quit(1)
		return
	await capture("watch",Vector2(0,game.hud.height*.24),Vector2(418,166))
	game._use()
	await capture("district",Vector2(116,40)-game.hud.centre,Vector2(146,41))
	game.options.value.guide = 1
	game.options.value.map_size = 1
	game.touch = true
	await capture("bearing",Vector2(minf(game.hud.centre.x,game.hud.book_at().x-132.),42)-Vector2(game.hud.centre),Vector2(128,28))
	game.touch = false
	game.options.value.guide = 0
	game.options.value.map_size = 0
	game._pause()
	await capture("pause")
	game._choose(4)
	if game.panel!=game.Mode.SAVED: failures += 1
	await capture("saved")
	game._choose(0)
	game._pause()
	game.save_failed = true
	await capture("retry")
	game.save_failed = false
	game._reset_request()
	await capture("restart")
	game._pause()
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
	# Show a completed local survey without changing quest progress.
	for x: int in range(20,29,2):
		for z: int in range(20,34,2):
			game.rite.chart[Vector2i(x,z)] = true
			game.atlas.pending.append(Vector2i(x,z))
	while not game.atlas.pending.is_empty(): game.atlas.survey(game)
	game.atlas.center = Vector2(94,105)
	game.atlas.zoom = 2
	game.atlas._mark(game)
	await capture("survey",Vector2(254,0),Vector2(200,414))
	game.rite.crosses.clear()
	game.rite.visited_lift = true
	game.rite.bower = true
	for cell: Vector2i in [Vector2i(20,-13),Vector2i(23,-11),Vector2i(107,0),Vector2i(104,0)]:
		game.atlas.pending.append(cell)
	while not game.atlas.pending.is_empty(): game.atlas.survey(game)
	game.atlas.center = game.atlas.landing(game,false,true)
	await capture("upper_lift",Vector2(254,0),Vector2(200,414))
	var flip := InputEventKey.new()
	flip.physical_keycode = KEY_TAB
	flip.pressed = true
	game.receive_input(flip)
	await capture("lower_lift",Vector2(254,0),Vector2(200,414))
	game.rite.bower = false
	game.rite.visited_lift = false
	game.atlas.down = false
	game.journal.open(game)
	await capture("journal")
	game.rite.kindle(0)
	game.journal.collect(game.rite)
	game.journal.page = 1
	await capture("fires")
	game.journal.page = 0
	for i: int in 3: game.rite.kindle(i)
	game.rite.ring()
	game.rite.silver = true
	game.day = 1.
	game._form(false)
	await capture("formation")
	game._use()
	game.player.position = Vector3(383.8,10.,0.)
	game.player.rotation.y = PI*.5
	for i: int in 22: await physics_frame
	var hud: Control = game.hud
	var top := Vector2(0,42-hud.centre.y)
	await capture("keeper",top,Vector2(208,46))
	game.vault.keepers[0]._warn(false)
	game.rite.company.ailments[0].lay("poisoned")
	game.rite.company.ailments[0].lay("hobbled")
	game.rite.company.ailments[1].steady = 4.
	await capture("warning",top+Vector2(0,53),Vector2(144,26))
	game.touch = true
	game.options.value.map_size = 1
	await capture("touch",Vector2(minf(hud.centre.x,hud.width-498.),42)-Vector2(hud.centre),Vector2(208,46))
	game.touch = false
	game.rite.company.rest()
	game.vault.seals = 3
	for reward: String in LanternGoods.KEEPERS: game.rite.company.bag.grant(reward)
	game.player.position = Vector3(400,10,-9.6)
	await physics_frame
	game._use()
	game.vault.hall.tick(3.,game.vault.crystal)
	game.player.position = Vector3(400,10,-28.3)
	await physics_frame
	game._use()
	game.vault.hall.end_time = 1.5
	await physics_frame
	await capture("bell",Vector2(0,46-hud.centre.y),Vector2(314,50))
	game.vault.hall.end_time = 7.5
	await physics_frame
	await capture("homecoming",Vector2(0,hud.centre.y-103.),Vector2(630,146))
	game._pause()
	game.journal.open(game)
	game.journal.page = game.journal.index["Below"][0]
	await capture("seals")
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
	if label=="district": _check_night(frame)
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

# Ignore the stationery, compass and control strip. Measure the playable
# street in screen fractions so the check also covers the narrower 4:3 view.
func _check_night(frame: Image) -> void:
	var shadow := 0
	var paving := 0
	var ember := 0
	var size := Vector2(frame.get_size())
	for y: int in 80:
		for x: int in 160:
			var uv := Vector2((x+.5)/160.,.2+.65*(y+.5)/80.)
			var c := frame.get_pixelv(Vector2i(uv*size))
			var value := c.get_luminance()
			if value<.16: shadow += 1
			if uv.y>.65 and absf(uv.x-.5)<.2 and value>.085: paving += 1
			if c.r>.65 and c.r>c.g*1.25 and c.g>c.b*1.3: ember += 1
	var ok := shadow>6400 and paving>800 and ember>12 and ember<650
	if not ok: failures += 1
	print("PASS " if ok else "FAIL ","night street shadows ",shadow," paving ",paving," firelight ",ember)
