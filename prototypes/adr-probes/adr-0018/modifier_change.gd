# PROTOTYPE - NOT FOR PRODUCTION
class_name ModifierChange extends RefCounted
enum Op { ADD, REMOVE }
var op: ModifierChange.Op = ModifierChange.Op.ADD
var value: float = 0.0
