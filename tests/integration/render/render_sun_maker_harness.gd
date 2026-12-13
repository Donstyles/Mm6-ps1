## The place harness with a handed sun maker in place of its own `DirectionalLight3D.new` (period
## rendering story 039 hands the render bridge's `make_sun`, as App will: world-structure story 007
## ruling 1). Set `maker` before the first load; every light it made is kept in `made`, in order.
extends PlaceHarness

## `func() -> DirectionalLight3D`; an invalid one makes no Sun.
var maker: Callable = Callable()
## Every light the maker made for this harness.
var made: Array[DirectionalLight3D] = []


func _init(scene_root: Node, test_place: TestPlace) -> void:
	super(scene_root, test_place)


# World structure calls this through the Callable the base handed `setup`.
func _make_sun() -> DirectionalLight3D:
	if not maker.is_valid():
		return null
	var sun: DirectionalLight3D = maker.call() as DirectionalLight3D
	made.append(sun)
	return sun
