# PROTOTYPE - NOT FOR PRODUCTION
# A placement mark that carries its id, kind and settings as exported fields, the other way
# ADR-0001 allows besides metadata. It holds no behaviour.
@tool
extends Marker3D

@export var placement_id: String = ""
@export var kind: StringName = &""
@export var data: Dictionary = {}
