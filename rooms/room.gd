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
const FLOOR_SOURCE_ID: int = 0
const CRACK_CHANCE: float = 0.12
const PLAIN_TILE: Vector2i = Vector2i(0, 0)
const CRACKED_TILES: Array[Vector2i] = [
	Vector2i(1, 0), Vector2i(2, 0), Vector2i(0, 1), Vector2i(1, 1),
	Vector2i(2, 1), Vector2i(0, 2), Vector2i(1, 2)
]
const SHADOW_TILES: Array[Vector2i] = [Vector2i(4, 1), Vector2i(5, 1)]
const DOORWAY_TILES: Dictionary[Vector2i, Vector2i] = {
	Vector2i.UP: 	Vector2i(4, 1),
	Vector2i.RIGHT: Vector2i(5, 2),
	Vector2i.DOWN:  Vector2i(6, 2),
	Vector2i.LEFT:  Vector2i(4, 2)
}

@export var door_scene: PackedScene

@onready var _floor: TileMapLayer = $Floor
@onready var _walls: TileMapLayer = $Walls


func _ready() -> void:
	_decorate_floor()

func open_door(direction: Vector2i) -> void:
	var cell: Vector2i = DOOR_CELLS[direction]
	_walls.erase_cell(cell)
	_floor.set_cell(cell, FLOOR_SOURCE_ID, DOORWAY_TILES[direction])
	
	if direction == Vector2i.UP:
		_floor.set_cell(cell + Vector2i.DOWN, FLOOR_SOURCE_ID, PLAIN_TILE)
	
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
		
		
func _decorate_floor() -> void:
	for cell: Vector2i in _floor.get_used_cells():
		if cell.y == 1:
			_floor.set_cell(cell, FLOOR_SOURCE_ID, SHADOW_TILES.pick_random())
		elif randf() < CRACK_CHANCE:
			_floor.set_cell(cell, FLOOR_SOURCE_ID, CRACKED_TILES.pick_random())
