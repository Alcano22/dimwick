class_name Room
extends Node2D

const DOOR_CELLS: Dictionary[Vector2i, Vector2i] = {
	Vector2i.UP: 	Vector2i(7, 0),
	Vector2i.RIGHT: Vector2i(14, 4),
	Vector2i.DOWN:  Vector2i(7, 8),
	Vector2i.LEFT:  Vector2i(0, 4)
}

@onready var _floor: TileMapLayer = $Floor
@onready var _walls: TileMapLayer = $Walls


func open_door(direction: Vector2i) -> void:
	_walls.erase_cell(DOOR_CELLS[direction])
	
	
func set_type(type: RoomData.Type) -> void:
	match type:
		RoomData.Type.BOSS: 	_floor.modulate = Color.INDIAN_RED
		RoomData.Type.TREASURE: _floor.modulate = Color.GOLD
