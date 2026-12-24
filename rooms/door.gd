class_name Door
extends Area2D

signal entered(direction: Vector2i)

const TRIGGER_OFFSET: float = 8.0
const SLIDE_DURATION: float = 0.2
const FRAMES_PER_ROW: int = 4

const STYLE_ROWS: Dictionary[RoomData.Type, int] = {
	RoomData.Type.BOSS: 	3,
	RoomData.Type.TREASURE: 6
}

const DIRECTION_ROWS: Dictionary[Vector2i, int] = {
	Vector2i.UP: 	0,
	Vector2i.RIGHT: 1,
	Vector2i.LEFT: 	1,
	Vector2i.DOWN: 	2
}

@onready var _trigger_shape: CollisionShape2D = $CollisionShape2D
@onready var _sprite: Sprite2D = $Sprite2D
@onready var _blocker_shape: CollisionShape2D = $Blocker/CollisionShape2D

var direction: Vector2i
var type: RoomData.Type = RoomData.Type.NORMAL

var _open_frame: int = 0
var _tween: Tween


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	
	_trigger_shape.position = Vector2(direction) * TRIGGER_OFFSET
	_blocker_shape.disabled = true
	
	_open_frame = (STYLE_ROWS.get(type, 0) + DIRECTION_ROWS[direction]) * FRAMES_PER_ROW
	_sprite.frame = _open_frame
	_sprite.flip_h = direction == Vector2i.LEFT
	
	
func set_locked(is_locked: bool) -> void:
	_blocker_shape.set_deferred("disabled", not is_locked)
	
	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	var target_frame: int = _open_frame + (FRAMES_PER_ROW - 1 if is_locked else 0)
	_tween.tween_property(_sprite, "frame", target_frame, SLIDE_DURATION)
	
	
func _on_body_entered(_body: Node2D) -> void:
	entered.emit(direction)
