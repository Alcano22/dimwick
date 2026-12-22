class_name Dungeon
extends Node2D

const CELL_SIZE: Vector2 = Vector2(320.0, 180.0)

@export var room_scene: PackedScene
@export var room_count: int = 10
@export var dungeon_seed: int = 0

var _layout: Dictionary[Vector2i, RoomData] = {}
var _rooms: Dictionary[Vector2i, Room] = {}


func _ready() -> void:
	_generate_layout()
	_spawn_rooms()
	

func _generate_layout() -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	if dungeon_seed == 0:
		rng.randomize()
	else:
		rng.seed = dungeon_seed
		
	print("Dungeon seed: %d" % rng.seed)
	_layout = DungeonGenerator.new().generate(room_count, rng)
	
	
func _spawn_rooms() -> void:
	for data: RoomData in _layout.values():
		var room: Room = room_scene.instantiate()
		room.position = Vector2(data.cell) * CELL_SIZE
		add_child(room)
		room.set_type(data.type)
		_rooms[data.cell] = room
		
		for direction: Vector2i in DungeonGenerator.DIRECTIONS:
			if _layout.has(data.cell + direction):
				room.open_door(direction)
