## The narrow base the render bridge holds for the warm-up's list (period-rendering story 025;
## ADR-0002 Key Interfaces, the warm-up). `WarmUpTask.begin()` asks it once for every material the held
## place and its figures use. The real source reads the held place (ADR-0001) and Figures' kinds
## (ADR-0014), both Blocked; a test hands its own list. Holds no state and takes no `_init` argument.
##
## Example:
## [codeblock]
## class ListedMaterials extends WarmUpSource:
##     var listed: Array[Material] = []
##     func materials() -> Array[Material]:
##         return listed
## [/codeblock]
class_name WarmUpSource
extends RefCounted

## The warm-up's shader list (story 038; ADR-0002 Validation Criterion 7; amendment 2026-12-14, one
## air, which reads "each card kind" as both its forms): every `.gdshader` under `src/render/shaders/`
## that a material can use in play. `WarmUpTask.begin()` adds a body for each one no listed material
## already uses, so a shader the place's list leaves out (a card kind's own-values form, used only past
## `instance_uniform_max`; the far picture's shaders) still compiles behind the Loading screen.
## `tests/integration/render/render_warm_up_shader_list_test.gd` fails, naming the file, on a shader in
## the folder that is neither here nor in `NOT_WARMED`.
const SHADERS: Array[String] = [
	"res://src/render/shaders/spatial_env_baked.gdshader",
	"res://src/render/shaders/spatial_env_blend.gdshader",
	"res://src/render/shaders/spatial_env_cutout.gdshader",
	"res://src/render/shaders/spatial_env_fall.gdshader",
	"res://src/render/shaders/spatial_env_far.gdshader",
	"res://src/render/shaders/spatial_env_sky.gdshader",
	"res://src/render/shaders/spatial_env_sky_far.gdshader",
	"res://src/render/shaders/spatial_env_sprite.gdshader",
	"res://src/render/shaders/spatial_env_water.gdshader",
	"res://src/render/shaders/spatial_fx_card_add.gdshader",
	"res://src/render/shaders/spatial_fx_card_add_own.gdshader",
	"res://src/render/shaders/spatial_fx_card_mix.gdshader",
	"res://src/render/shaders/spatial_fx_card_mix_own.gdshader",
	"res://src/render/shaders/spatial_fx_glow.gdshader",
]

## The named skip list: a `.gdshader` under `src/render/shaders/` no material uses in play, its path to
## the reason. Empty: every shader there is used in play.
const NOT_WARMED: Dictionary = {}


## Every material to draw once behind the Loading screen: each cell and part material (both
## `HAZE_FROM_INSTANCE` variants where used), each figure kind's two materials, each card kind and each
## glow. The task does not edit the list or the materials. This base answers an empty list.
func materials() -> Array[Material]:
	return []
