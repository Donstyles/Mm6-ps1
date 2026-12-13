## One chunk's faces and baked light, for ADR-0014's `GroundLightSource` adapter through
## `ChunkLightView` (ADR-0008 Key Interfaces `ChunkLight`). Made once by `LoadedPlace.add_body` when
## the chunk's body is entered at load; never per frame. Read-only to every reader.
##
## Usage:
## [codeblock]
## var light: ChunkLight = view.chunk_light(hit.body)        # null: not a chunk of the place
## var local: Vector3 = light.to_local * hit.point
## var corner_a: Vector3 = light.faces[hit.face_index * 3]
## var bytes: int = light.face_light.size()                  # 12 a face; 0 when body_only
## [/codeblock]
class_name ChunkLight
extends RefCounted

## The shape's faces (`ConcavePolygonShape3D.get_faces()`), 3 corners a face, in local space.
var faces: PackedVector3Array = PackedVector3Array()
## `CellChunk.face_light`, 12 bytes a face; empty when the chunk is `body_only`.
var face_light: PackedByteArray = PackedByteArray()
## From the world to the shape's local space (identity today: chunks are built in place).
var to_local: Transform3D = Transform3D.IDENTITY
