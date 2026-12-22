class_name RoomData
extends RefCounted

enum Type { NORMAL, START, BOSS, TREASURE }

var cell: Vector2i
var distance: int
var type: Type = Type.NORMAL


func _init(room_cell: Vector2i, room_distance: int) -> void:
	cell = room_cell
	distance = room_distance
