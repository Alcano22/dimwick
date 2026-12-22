class_name Room
extends Node2D

signal door_entered(direction: Vector2i)

const SIZE: Vector2 = Vector2(240.0, 144.0)
const DOOR_TRIGGER_OFFSET: float = 8.0
const ENTRY_OFFSET: float = 20.0
const DOOR_CELLS: Dictionary[Vector2i, Vector2i] = {
	Vector2i.UP: 	Vector2i(7, 0),
	Vector2i.RIGHT: Vector2i(14, 4),
	Vector2i.DOWN:  Vector2i(7, 8),
	Vector2i.LEFT:  Vector2i(0, 4)
}

@export var door_scene: PackedScene

@onready var _floor: TileMapLayer = $Floor
@onready var _walls: TileMapLayer = $Walls


func open_door(direction: Vector2i) -> void:
	_walls.erase_cell(DOOR_CELLS[direction])
	
	var door: Door = door_scene.instantiate()
	door.direction = direction
	door.position = _get_door_position(direction) + Vector2(direction) * DOOR_TRIGGER_OFFSET
	door.entered.connect(door_entered.emit)
	add_child(door)
	
	
func get_center() -> Vector2:
	return global_position + SIZE / 2.0
	
	
func get_entry_position(direction: Vector2i) -> Vector2:
	return global_position + _get_door_position(-direction) + Vector2(direction) * ENTRY_OFFSET
	
	
func _get_door_position(direction: Vector2i) -> Vector2:
	return _walls.map_to_local(DOOR_CELLS[direction])
	
	
func set_type(type: RoomData.Type) -> void:
	match type:
		RoomData.Type.BOSS: 	_floor.modulate = Color.INDIAN_RED
		RoomData.Type.TREASURE: _floor.modulate = Color.GOLD
