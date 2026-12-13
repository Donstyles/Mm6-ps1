# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
func _init():
	for n in ["App","FrameLoop","Deferrer","ClockView","ClockWriter","DataCatalog","Schema","ValidationReport","Text","ChanceSource","ChanceStreams","Log","WorldQuery","NavQuery","InputReader","InputActions","Bindings","Contexts","GameFlow","ModeRow","ModeStack","LoadingTask","HeroesAndParty","Modifier","Hits","Conditions","Sound","SoundDef","Mix","Hud","Kit","Focus","Screens","Notices","Units","Canvas","Cell","PlaceRoot","RenderBridge","LightPool","Settings","Strike","Condition","Roster","Movement"]:
		if ClassDB.class_exists(n): print("COLLIDES: ", n)
	var ss = []
	print("Engine singletons has Log? ", Engine.has_singleton("Log"), " Time/Input exist")
	quit(0)
