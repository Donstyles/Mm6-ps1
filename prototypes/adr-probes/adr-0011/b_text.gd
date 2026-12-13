# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
func _initialize() -> void:
	_run.call_deferred()
func _run() -> void:
	var font := FontFile.new()
	font.load_dynamic_font("/usr/share/fonts/truetype/liberation/LiberationSerif-Regular.ttf")
	print("TextServer: ", TextServerManager.get_primary_interface().get_name())
	for px in [20, 26, 27, 30]:
		var tl := TextLine.new()
		tl.add_string("The door is barred", font, px)
		print("px ", px, " line size ", tl.get_size(), " ascent ", tl.get_line_ascent(), " descent ", tl.get_line_descent())
	var tl2 := TextLine.new()
	tl2.add_string("Leave without saving the game", font, 30)
	tl2.width = 200
	tl2.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	print("ellipsis width 200: size ", tl2.get_size())
	var tl3 := TextLine.new()
	tl3.add_string("Press ", font, 30)
	tl3.add_object(&"pic_use", Vector2(36, 30), INLINE_ALIGNMENT_CENTER)
	tl3.add_string(" to open", font, 30)
	print("inline object rect ", tl3.get_object_rect(&"pic_use"), " line ", tl3.get_size())
	var para := TextParagraph.new()
	para.add_string("The door is barred from the other side, and no key you carry fits its lock.", font, 30)
	para.width = 300
	para.break_flags = TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE
	print("paragraph width 300: lines ", para.get_line_count(), " size ", para.get_size())
	var para2 := TextParagraph.new()
	para2.add_string("Supercalifragilisticexpialidocious", font, 30)
	para2.width = 150
	para2.break_flags = TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE
	print("long word width 150 adaptive: lines ", para2.get_line_count())
	para2.break_flags = TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND
	print("long word width 150 word only: lines ", para2.get_line_count(), " w ", para2.get_size())
	var ch := font.has_char("é".unicode_at(0))
	print("font has e-acute ", ch, " has U+0416 ", font.has_char(0x416))
	quit()
