# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
# can a test await frames / does process run when SceneTree script _init runs?
var frames := 0
func _process(d):
	frames += 1
	if frames == 2:
		print("process ran frames=", frames); quit(0)
	return false
func _init():
	print("init")
