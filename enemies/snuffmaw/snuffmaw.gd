class_name Snuffmaw
extends Enemy

enum State { CHASE, WINDUP, CHARGE, STUNNED }

const SQUASH_SCALE: Vector2 = Vector2(1.25, 0.75)
const STRETCH_DURATION: float = 0.1
const RECOVER_DURATION: float = 0.3
const REBOUND_SPEED: float = 80.0
const CRASH_TRAUMA: float = 0.7
const MIN_CRASH_ANGLE: float = 0.5

@export var chase_duration: float = 3.0
@export var windup_duration: float = 0.6
@export var charge_duration: float = 0.7
@export var charge_multiplier: float = 4.0
@export var stun_duration: float = 1.2
@export var snuff_radius: float = 64.0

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
	
	if _state == State.CHARGE and _has_crashed():
		_crash()
		
		
func _has_crashed() -> bool:
	return is_on_wall() and -get_wall_normal().dot(_charge_direction) > MIN_CRASH_ANGLE
	
	
func _crash() -> void:
	_state = State.STUNNED
	_state_left = stun_duration
	velocity = get_wall_normal() * REBOUND_SPEED
	
	_sprite.scale = SQUASH_SCALE
	_tween_scale(Vector2.ONE, RECOVER_DURATION)
	
	var camera: ShakeCamera = get_viewport().get_camera_2d() as ShakeCamera
	if camera != null:
		camera.add_trauma(CRASH_TRAUMA)
		
	room.extinguish_candles(global_position, snuff_radius)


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
		State.CHARGE, State.STUNNED:
			_state = State.CHASE
			_state_left = chase_duration
			

func _get_move_direction() -> Vector2:
	match _state:
		State.WINDUP, State.STUNNED: return Vector2.ZERO
		State.CHARGE: 				 return _charge_direction * charge_multiplier
		_:			  				 return _get_chase_direction()


func _tween_scale(target: Vector2, duration: float) -> void:
	create_tween().tween_property(_sprite, "scale", target, duration)
