class_name Room
extends Node2D

signal door_entered(direction: Vector2i)
signal enemy_killed(death_position: Vector2, light: float)
signal cleared
signal boss_awakened(boss: Boss)
signal exit_entered

const SIZE: Vector2 = Vector2(240.0, 144.0)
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
const INNER_CELLS: Rect2i = Rect2i(1, 1, 13, 7)
const MIN_DOOR_DISTANCE: float = 3.5
const TILE_SIZE: Vector2 = Vector2(16.0, 16.0)
const CANDLE_CELLS: Array[Vector2i] = [
	Vector2i(1, 1), Vector2i(13, 1), Vector2i(1, 7), Vector2i(13, 7)
]
const RELIGHT_DELAY: float = 0.35
const LADDER_TILE: Vector2i = Vector2i(2, 2)

@export var door_scene: PackedScene
@export var layout_scenes: Array[PackedScene] = []
@export var item_pickup_scene: PackedScene
@export var candle_scene: PackedScene
@export var stage_exit_scene: PackedScene

@onready var _floor: TileMapLayer = $Floor
@onready var _walls: TileMapLayer = $Walls
@onready var _enemies: Node2D = $Enemies

var _doors: Array[Door] = []
var _enemies_left: int = 0
var _obstacles: TileMapLayer
var _grid: AStarGrid2D
var _candles: Array[Candle] = []
var _boss: Boss


func _ready() -> void:
	_decorate_floor()

func open_door(direction: Vector2i, type: RoomData.Type) -> void:
	var cell: Vector2i = DOOR_CELLS[direction]
	_walls.erase_cell(cell)
	_floor.set_cell(cell, FLOOR_SOURCE_ID, DOORWAY_TILES[direction])
	
	if direction == Vector2i.UP:
		_floor.set_cell(cell + Vector2i.DOWN, FLOOR_SOURCE_ID, PLAIN_TILE)
	
	var door: Door = door_scene.instantiate()
	door.direction = direction
	door.type = type
	door.position = _get_door_position(direction)
	door.entered.connect(door_entered.emit)
	add_child(door)
	_doors.append(door)
	
	
func get_center() -> Vector2:
	return global_position + SIZE / 2.0
	
	
func is_safe() -> bool:
	return _enemies_left == 0
	
	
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
			
			
func add_random_layout() -> void:
	if layout_scenes.is_empty():
		return
		
	var layout: PackedScene = layout_scenes.pick_random()
	_obstacles = layout.instantiate()
	_obstacles.y_sort_enabled = true
	add_child(_obstacles)
	move_child(_obstacles, _enemies.get_index())
	
	
func spawn_item(item: Item) -> void:
	var pickup: ItemPickup = item_pickup_scene.instantiate()
	pickup.item = item
	pickup.position = SIZE / 2.0
	add_child(pickup)
			
			
func spawn_enemies(enemy_scenes: Array[PackedScene], count: int) -> void:
	_build_grid()
	
	var cells: Array[Vector2i] = _get_spawn_cells()
	cells.shuffle()
	
	for cell: Vector2i in cells.slice(0, count):
		_add_enemy(enemy_scenes.pick_random(), cell)
		
		
func damage_enemies(amount: int) -> void:
	for enemy: Enemy in _enemies.get_children():
		enemy.take_damage(amount, Vector2.ZERO)
		
		
func spawn_boss(boss_scene: PackedScene) -> void:
	_build_grid()
	_add_candles()
	_boss = _add_enemy(boss_scene, INNER_CELLS.get_center()) as Boss
	
	
func extinguish_candles(center: Vector2, radius: float) -> void:
	for candle: Candle in _candles:
		if candle.global_position.distance_to(center) <= radius:
			candle.extinguish()
			
			
func is_lit_by_candle(point: Vector2) -> bool:
	for candle: Candle in _candles:
		if candle.is_illuminating(point):
			return true
	return false
	
	
func get_closest_lit_candle(point: Vector2) -> Candle:
	var closest: Candle = null
	var closest_distance: float = INF
	for candle: Candle in _candles:
		var distance: float = candle.global_position.distance_to(point)
		if candle.is_lit() and distance < closest_distance:
			closest = candle
			closest_distance = distance
	return closest
	
	
func _add_candles() -> void:
	for cell: Vector2i in CANDLE_CELLS:
		var candle: Candle = candle_scene.instantiate()
		candle.position = _floor.map_to_local(cell)
		add_child(candle)
		_candles.append(candle)
		_grid.set_point_solid(cell)

	
func _add_enemy(enemy_scene: PackedScene, cell: Vector2i) -> Enemy:
	var enemy: Enemy = enemy_scene.instantiate()
	enemy.room = self
	enemy.position = _floor.map_to_local(cell)
	enemy.process_mode = Node.PROCESS_MODE_DISABLED
	enemy.died.connect(_on_enemy_died.bind(enemy))
	_enemies.add_child(enemy)
	_enemies_left += 1
	return enemy
		
		
func get_next_waypoint(from: Vector2, to: Vector2) -> Vector2:
	var path: Array[Vector2i] = _grid.get_id_path(_get_grid_cell(from), _get_grid_cell(to), true)
	if path.size() < 2:
		return to
		
	return _floor.to_global(_floor.map_to_local(path[1]))
	
	
func _build_grid() -> void:
	_grid = AStarGrid2D.new()
	_grid.region = INNER_CELLS
	_grid.cell_size = TILE_SIZE
	_grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	_grid.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	_grid.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	_grid.update()
	
	if _obstacles == null:
		return
	
	for cell: Vector2i in _obstacles.get_used_cells():
		if INNER_CELLS.has_point(cell):
			_grid.set_point_solid(cell)
			
			
func _get_grid_cell(point: Vector2) -> Vector2i:
	var cell: Vector2i = _floor.local_to_map(_floor.to_local(point))
	return cell.clamp(INNER_CELLS.position, INNER_CELLS.end - Vector2i.ONE)
		

func activate() -> void:
	if _enemies_left == 0:
		return
		
	_set_doors_locked(true)
	
	for enemy: Node in _enemies.get_children():
		enemy.process_mode = Node.PROCESS_MODE_INHERIT
		
	if _boss != null:
		boss_awakened.emit(_boss)
		
		
func _on_enemy_died(enemy: Enemy) -> void:
	_enemies_left -= 1
	enemy_killed.emit(enemy.global_position, enemy.get_light_reward())
	if _enemies_left > 0:
		return
		
	_set_doors_locked(false)
	cleared.emit()
	
	if enemy is Boss:
		_complete_boss_room()
		
		
func _complete_boss_room() -> void:
	await _relight_candles()
	_open_exit()
	
	
func _open_exit() -> void:
	var cell: Vector2i = INNER_CELLS.get_center()
	_floor.set_cell(cell, FLOOR_SOURCE_ID, LADDER_TILE)
	
	var stage_exit: Area2D = stage_exit_scene.instantiate()
	stage_exit.position = _floor.map_to_local(cell)
	stage_exit.body_entered.connect(_on_exit_body_entered, CONNECT_ONE_SHOT)
	add_child(stage_exit)
	
	
func _on_exit_body_entered(_body: Node2D) -> void:
	exit_entered.emit()
	
	
func _relight_candles() -> void:
	for candle: Candle in _candles:
		await get_tree().create_timer(RELIGHT_DELAY).timeout
		candle.ignite()
		
		
func _get_spawn_cells() -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for y: int in range(INNER_CELLS.position.y, INNER_CELLS.end.y):
		for x: int in range(INNER_CELLS.position.x, INNER_CELLS.end.x):
			var cell: Vector2i = Vector2i(x, y)
			if _is_far_from_doors(cell) and not _is_blocked(cell):
				cells.append(cell)
	return cells
	
	
func _is_blocked(cell: Vector2i) -> bool:
	return _obstacles != null and _obstacles.get_cell_source_id(cell) != -1
	
	
func _is_far_from_doors(cell: Vector2i) -> bool:
	for door_cell: Vector2i in DOOR_CELLS.values():
		if Vector2(cell).distance_to(Vector2(door_cell)) < MIN_DOOR_DISTANCE:
			return false
	return true
	
	
func _set_doors_locked(is_locked: bool) -> void:
	for door: Door in _doors:
		door.set_locked(is_locked)
