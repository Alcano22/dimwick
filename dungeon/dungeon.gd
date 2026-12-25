class_name Dungeon
extends Node2D

signal room_entered(room: Room, direction: Vector2i)
signal enemy_killed(death_position: Vector2, light: float)
signal room_cleared
signal boss_awakened(boss: Boss)
signal stage_completed

const CELL_SIZE: Vector2 = Vector2(320.0, 180.0)
const MAX_ROOM_COUNT: int = 20

@export var room_scene: PackedScene
@export var room_count: int = 10
@export var dungeon_seed: int = 0
@export var enemy_scenes: Array[PackedScene] = []
@export var boss_scene: PackedScene
@export var min_enemies: int = 2
@export var max_enemies: int = 4
@export var items: Array[Item] = []
@export var extra_rooms_per_stage: int = 2

var _layout: Dictionary[Vector2i, RoomData] = {}
var _rooms: Dictionary[Vector2i, Room] = {}
var _current_cell: Vector2i = Vector2i.ZERO
var _stage: int = 1
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	if dungeon_seed == 0:
		_rng.randomize()
	else:
		_rng.seed = dungeon_seed
	
	print("Dungeon seed: %d" % _rng.seed)
	_build_stage()
	

func enter_next_stage() -> void:
	_stage += 1
	for room: Room in _rooms.values():
		room.queue_free()
	_rooms.clear()
	_current_cell = Vector2i.ZERO
	_build_stage()
	
	
func get_stage() -> int:
	return _stage
	
	
func get_start_position() -> Vector2:
	return _rooms[Vector2i.ZERO].get_center()
	
	
func get_current_room() -> Room:
	return _rooms[_current_cell]
	
	
func get_current_room_type() -> RoomData.Type:
	return _layout[_current_cell].type
	
	
func get_layout() -> Dictionary[Vector2i, RoomData]:
	return _layout
	
	
func get_current_cell() -> Vector2i:
	return _current_cell
	
	
func teleport_to(type: RoomData.Type) -> bool:
	for data: RoomData in _layout.values():
		if data.type == type:
			_current_cell = data.cell
			room_entered.emit(_rooms[_current_cell], Vector2i.UP)
			return true
	return false
	
	
func _build_stage() -> void:
	_generate_layout()
	_spawn_rooms()
	

func _generate_layout() -> void:
	var count: int = mini(room_count + (_stage - 1) * extra_rooms_per_stage, MAX_ROOM_COUNT)
	_layout = DungeonGenerator.new().generate(count, _rng)
	
	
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
		room.exit_entered.connect(stage_completed.emit)
		
		for direction: Vector2i in DungeonGenerator.DIRECTIONS:
			if _layout.has(data.cell + direction):
				var neighbor: RoomData = _layout[data.cell + direction]
				room.open_door(direction, _get_door_type(data.type, neighbor.type))
				
		if data.type == RoomData.Type.NORMAL:
			room.add_random_layout()
			var extra_enemies: int = _stage - 1
			room.spawn_enemies(enemy_scenes, randi_range(min_enemies, max_enemies) + extra_enemies)
			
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
