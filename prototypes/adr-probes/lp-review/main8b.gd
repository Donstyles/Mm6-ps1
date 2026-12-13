# PROTOTYPE - NOT FOR PRODUCTION
extends RefCounted
func go():
	await Engine.get_main_loop().process_frame
	print("AFTER AWAIT (never printed if not awaited by caller + quit)")
