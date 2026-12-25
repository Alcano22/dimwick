class_name Minimap
extends Control

enum Look { SEEN, VISITED, CURRENT }

const COLUMNS: int = 3
const ROWS: int = 3
const TYPE_ROWS: Dictionary[RoomData.Type, int] = {
	RoomData.Type.TREASURE: 1,
	RoomData.Type.BOSS:		2
}
const TILE_SIZE: Vector2 = Vector2(11.0, 9.0)
const TILE_STEP: Vector2 = Vector2(10.0, 8.0)
const SLIDE_DURATION: float = 0.35
const FADE_DURATION: float = 0.6
const DIMMED_ALPHA: float = 0.2

@export var tile_texture: Texture2D

@onready var _tiles_root: Node2D = $Tiles

var _layout: Dictionary[Vector2i, RoomData] = {}
var _tiles: Dictionary[Vector2i, Sprite2D] = {}
var _current_cell: Vector2i = Vector2i.ZERO
var _slide_tween: Tween
var _fade_tween: Tween


func show_layout(layout: Dictionary[Vector2i, RoomData], start_cell: Vector2i) -> void:
	for tile: Sprite2D in _tiles.values():
		tile.queue_free()
	_tiles.clear()
	
	if _slide_tween != null:
		_slide_tween.kill()
		
	_layout = layout
	_visit(start_cell)
	_tiles_root.position = _get_centered_position(start_cell)
	
	
func enter_room(cell: Vector2i) -> void:
	_set_look(_current_cell, Look.VISITED)
	_visit(cell)
	
	if _slide_tween != null:
		_slide_tween.kill()
	_slide_tween = create_tween()
	_slide_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_slide_tween.tween_property(_tiles_root, "position", _get_centered_position(cell), SLIDE_DURATION)
	
	
func set_lit(is_lit: bool) -> void:
	if _fade_tween != null:
		_fade_tween.kill()
	_fade_tween = create_tween()
	_fade_tween.tween_property(self, "modulate:a", 1.0 if is_lit else DIMMED_ALPHA, FADE_DURATION)
	
	
func _visit(cell: Vector2i) -> void:
	_current_cell = cell
	_set_look(cell, Look.CURRENT)
	
	for direction: Vector2i in DungeonGenerator.DIRECTIONS:
		var neighbor: Vector2i = cell + direction
		if _layout.has(neighbor) and not _tiles.has(neighbor):
			_set_look(neighbor, Look.SEEN)
			
			
func _set_look(cell: Vector2i, look: Look) -> void:
	if not _tiles.has(cell):
		_add_tile(cell)
	
	var row: int = TYPE_ROWS.get(_layout[cell].type, 0)
	_tiles[cell].frame = row * COLUMNS + look
	
	
func _add_tile(cell: Vector2i) -> void:
	var tile: Sprite2D = Sprite2D.new()
	tile.texture = tile_texture
	tile.hframes = COLUMNS
	tile.vframes = ROWS
	tile.centered = false
	tile.position = Vector2(cell) * TILE_STEP
	_tiles_root.add_child(tile)
	_tiles[cell] = tile
	
	
func _get_centered_position(cell: Vector2i) -> Vector2:
	return (size - TILE_SIZE) / 2.0 - Vector2(cell) * TILE_STEP
