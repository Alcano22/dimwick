extends Node2D

@export var room_count: int = 10
@export var dungeon_seed: int = 0

@onready var _player: Player = $Player
@onready var _projectiles: Node2D = $Projectiles
var _rooms: Dictionary[Vector2i, RoomData] = {}


func _ready() -> void:
	_player.projectile_fired.connect(_on_player_projectile_fired)
	_generate_dungeon()
	
	
func _generate_dungeon() -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	if dungeon_seed == 0:
		rng.randomize()
	else:
		rng.seed = dungeon_seed
		
	print("Dungeon seed: %d" % rng.seed)
	_rooms = DungeonGenerator.new().generate(room_count, rng)
	_print_dungeon()
	
	
func _print_dungeon() -> void:
	var top_left: Vector2i = Vector2i.ZERO
	var bottom_right: Vector2i = Vector2i.ZERO
	for cell: Vector2i in _rooms:
		top_left = top_left.min(cell)
		bottom_right = bottom_right.max(cell)
		
	for y: int in range(top_left.y, bottom_right.y + 1):
		var line: String = ""
		for x: int in range(top_left.x, bottom_right.x + 1):
			var room: RoomData = _rooms.get(Vector2i(x, y))
			if room == null:
				line += " . "
				continue
			match room.type:
				RoomData.Type.START: 	line += "[S]"
				RoomData.Type.BOSS: 	line += "[B]"
				RoomData.Type.TREASURE: line += "[T]"
				_:						line += "[ ]"
		print(line)
	
	
func _on_player_projectile_fired(projectile: Projectile) -> void:
	_projectiles.add_child(projectile)
