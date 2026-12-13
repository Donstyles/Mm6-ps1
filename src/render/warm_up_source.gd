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


## Every material to draw once behind the Loading screen: each cell and part material (both
## `HAZE_FROM_INSTANCE` variants where used), each figure kind's two materials, each card kind and each
## glow. The task does not edit the list or the materials. This base answers an empty list.
func materials() -> Array[Material]:
	return []
