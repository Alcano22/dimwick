class_name Room
extends Node2D

signal door_entered(direction: Vector2i)
signal enemy_killed(death_position: Vector2, light: float)
signal cleared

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
const LOCK_TILE: Vector2i = Vector2i(3, 3)
const INNER_CELLS: Rect2i = Rect2i(1, 1, 13, 7)
const MIN_DOOR_DISTANCE: float = 3.5
const TILE_SIZE: Vector2 = Vector2(16.0, 16.0)

@export var door_scene: PackedScene
@export var layout_scenes: Array[PackedScene] = []
@export var item_pickup_scene: PackedScene

@onready var _floor: TileMapLayer = $Floor
@onready var _walls: TileMapLayer = $Walls
@onready var _enemies: Node2D = $Enemies

var _door_directions: Array[Vector2i] = []
var _enemies_left: int = 0
var _obstacles: TileMapLayer
var _grid: AStarGrid2D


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
	_door_directions.append(direction)
	
	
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
		var enemy: Enemy = enemy_scenes.pick_random().instantiate()
		enemy.room = self
		enemy.position = _floor.map_to_local(cell)
		enemy.process_mode = Node.PROCESS_MODE_DISABLED
		enemy.died.connect(_on_enemy_died.bind(enemy))
		_enemies.add_child(enemy)
		_enemies_left += 1
		
		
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
		
		
func _on_enemy_died(enemy: Enemy) -> void:
	_enemies_left -= 1
	enemy_killed.emit(enemy.global_position, enemy.get_light_reward())
	if _enemies_left > 0:
		return
		
	_set_doors_locked(false)
	cleared.emit()
		
		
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
	for direction: Vector2i in _door_directions:
		if is_locked:
			_walls.set_cell(DOOR_CELLS[direction], FLOOR_SOURCE_ID, LOCK_TILE)
		else:
			_walls.erase_cell(DOOR_CELLS[direction])
