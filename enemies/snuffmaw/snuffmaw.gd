class_name Snuffmaw
extends Enemy

enum State { CHASE, WINDUP, CHARGE }

const SQUASH_SCALE: Vector2 = Vector2(1.25, 0.75)
const STRETCH_DURATION: float = 0.1

@export var chase_duration: float = 3.0
@export var windup_duration: float = 0.6
@export var charge_duration: float = 0.7
@export var charge_multiplier: float = 4.0

var _state: State = State.CHASE
var _state_left: float = 0.0
var _charge_direction: Vector2 = Vector2.ZERO


func _ready() -> void:
	super()
	_state_left = chase_duration
	

func _physics_process(delta: float) -> void:
	_state_left -= delta
	if _state_left <= 0.0:
		_enter_next_state()
	super(delta)


func _enter_next_state() -> void:
	match _state:
		State.CHASE:
			_state = State.WINDUP
			_state_left = windup_duration
			_tween_scale(SQUASH_SCALE, windup_duration)
		State.WINDUP:
			_state = State.CHARGE
			_state_left = charge_duration
			_charge_direction = global_position.direction_to(_target.global_position)
			_tween_scale(Vector2.ONE, STRETCH_DURATION)
		State.CHARGE:
			_state = State.CHASE
			_state_left = chase_duration
			

func _get_move_direction() -> Vector2:
	match _state:
		State.WINDUP: return Vector2.ZERO
		State.CHARGE: return _charge_direction * charge_multiplier
		_:			  return _get_chase_direction()


func _tween_scale(target: Vector2, duration: float) -> void:
	create_tween().tween_property(_sprite, "scale", target, duration)
