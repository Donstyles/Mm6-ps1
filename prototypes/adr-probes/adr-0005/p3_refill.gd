# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
## A store-like owner with a signal, and a holder that keeps its reference from "Boot".
class Store extends RefCounted:
	signal loaded(count: int)
	var records: Dictionary = {}
	func fill_from(other: Store) -> void:
		records = other.records.duplicate(true)
		loaded.emit(records.size())
	func clear() -> void:
		records.clear()
class Holder extends RefCounted:
	var store: Store
	var heard: Array[int] = []
	func _init(s: Store) -> void:
		store = s
		store.loaded.connect(_on_loaded)
	func _on_loaded(c: int) -> void:
		heard.append(c)
	func value() -> Variant:
		return store.records.get("a")
func _initialize() -> void:
	var boot_store := Store.new()
	var id_before := boot_store.get_instance_id()
	var h := Holder.new(boot_store)
	var scratch := Store.new(); scratch.records = {"a": 1, "b": 2}
	boot_store.fill_from(scratch)
	print("P3a refill: same id=", boot_store.get_instance_id() == id_before, " holder sees a=", h.value(), " heard=", h.heard, " connections=", boot_store.loaded.get_connections().size())
	boot_store.clear()
	print("P3b clear in place: holder sees a=", h.value())
	# replace: the "loader" makes a new store and keeps it as the current one
	var current := Store.new(); current.records = {"a": 99}
	current.loaded.emit(1)
	print("P3c replaced: holder sees a=", h.value(), " (new store says 99) heard=", h.heard, " new store connections=", current.loaded.get_connections().size())
	quit()
