class_name Dungeon
extends Node2D

signal room_entered(room: Room, direction: Vector2i)
signal enemy_killed(death_position: Vector2, light: float)
signal room_cleared
signal boss_awakened(boss: Boss)

const CELL_SIZE: Vector2 = Vector2(320.0, 180.0)

@export var room_scene: PackedScene
@export var room_count: int = 10
@export var dungeon_seed: int = 0
@export var enemy_scenes: Array[PackedScene] = []
@export var boss_scene: PackedScene
@export var min_enemies: int = 2
@export var max_enemies: int = 4
@export var items: Array[Item] = []

var _layout: Dictionary[Vector2i, RoomData] = {}
var _rooms: Dictionary[Vector2i, Room] = {}
var _current_cell: Vector2i = Vector2i.ZERO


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
		room.door_entered.connect(_on_door_entered)
		room.enemy_killed.connect(enemy_killed.emit)
		room.cleared.connect(room_cleared.emit)
		room.boss_awakened.connect(boss_awakened.emit)
		
		for direction: Vector2i in DungeonGenerator.DIRECTIONS:
			if _layout.has(data.cell + direction):
				var neighbor: RoomData = _layout[data.cell + direction]
				room.open_door(direction, _get_door_type(data.type, neighbor.type))
				
		if data.type == RoomData.Type.NORMAL:
			room.add_random_layout()
			room.spawn_enemies(enemy_scenes, randi_range(min_enemies, max_enemies))
			
		if data.type == RoomData.Type.TREASURE and not items.is_empty():
			room.spawn_item(items.pick_random())
			
		if data.type == RoomData.Type.BOSS:
			room.spawn_boss(boss_scene)
			
func _get_door_type(from: RoomData.Type, to: RoomData.Type) -> RoomData.Type:
	for special: RoomData.Type in [RoomData.Type.BOSS, RoomData.Type.TREASURE]:
		if from == special or to == special:
			return special
	return RoomData.Type.NORMAL
				
				
func _on_door_entered(direction: Vector2i) -> void:
	_current_cell += direction
	room_entered.emit(_rooms[_current_cell], direction)
