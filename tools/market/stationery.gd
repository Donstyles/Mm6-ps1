## Run with godot --headless -s tools/market/stationery.gd. The interface
## stretches the interior of each piece and keeps the bevels at native size.
extends SceneTree

var noise := FastNoiseLite.new()
var rng := RandomNumberGenerator.new()

func _initialize() -> void:
	noise.frequency = 1.
	noise.seed = 294
	rng.seed = 41
	for piece: String in ["vellum","oak","brass","slip","mount"]:
		var size: Vector2i = {"vellum":Vector2i(1050,740),"oak":Vector2i(812,560),
				"brass":Vector2i(164,52),"slip":Vector2i(446,84),"mount":Vector2i(64,64)}[piece]
		var img := Image.create_empty(size.x,size.y,false,Image.FORMAT_RGBA8)
		for y: int in size.y:
			for x: int in size.x:
				img.set_pixel(x,y,paint(piece,x,y,size.x-1-x,size.y-1-y))
		if img.save_png("res://src/market/art/"+piece+".png")!=OK:
			quit(1)
			return
	quit()

func paint(piece: String,x: int,y: int,u: int,v: int) -> Color:
	var dx := mini(x,u)
	var dy := mini(y,v)
	var edge := mini(dx,dy)
	var grit := rng.randfn(0,.034)
	var mottling := noise.get_noise_2d(x*.013,y*.013)
	var grain := noise.get_noise_2d(x*.16,y*.16)
	var strength := 1.+grit
	var dye: Color
	if piece in ["vellum","slip"]:
		var tear := minf(dx+noise.get_noise_1d(y*.13)*2.,dy+noise.get_noise_1d(x*.13)*2.)+grit*11.
		if piece=="slip": tear = minf(tear,dx-13.+dy*.28+grain)
		if tear<1.6: return Color.TRANSPARENT
		dye = Color("e6d3ab")
		strength += .073*mottling+.046*grain-.175*exp(-tear/13.)-.36*exp(-tear/2.5)
		strength -= .046*absf(sin(.011*x+.007*y+grain*.19))
		if rng.randf()<.004: strength -= rng.randf_range(.07,.38)
		if piece=="vellum":
			var mark := Vector2(x-820,y-390).length()+grain*2.+4.*mottling
			strength -= .05*exp(-absf(mark-66.)*.29)*maxf(0.,1.+mottling)
			strength -= .06*exp(-absf(x-540.+grain*2.-y*.04)*.17)
	else:
		var light := 1. if mini(x,y)<mini(u,v) else -1.
		if piece=="oak":
			if edge==0 or dx+dy<6: return Color.TRANSPARENT
			dye = Color("694028")
			var lines := noise.get_noise_2d(x*.019,y*.44+mottling)
			strength += .57*lines+.38*mottling+.26*grain+grit*3.
			strength -= .17*cos(y*.36+mottling*3.+lines)
			if edge<5: strength += light*(.86-edge*.14)
			if edge==1: strength *= .4
		else:
			var cut := dx+dy if piece=="brass" else 61-x-y
			if cut<3: return Color.TRANSPARENT
			edge = mini(edge,cut-3)
			if piece=="mount" and cut<6: light = -1.
			dye = Color("d29448")
			strength += .10*grain+.21*mottling+.16*cos(.069*x+.076*y)+grit
			if edge==0: strength *= .28
			elif edge<=3: strength += light*(.65-edge*.12)
			elif edge==4: strength *= .73
			if piece=="mount":
				var d := Vector2(x-18,y-18)
				if d.length()<6.:
					strength = .36 if d.length()>4.5 else .65-.085*(d.x+d.y)
				elif d.length()<8.: strength -= .27
	return Color(dye.r*strength,dye.g*strength,dye.b*strength,1.)
