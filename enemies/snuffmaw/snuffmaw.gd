class_name Snuffmaw
extends Boss

enum State { CHASE, WINDUP, CHARGE, STUNNED, ROAR }

const SQUASH_SCALE: Vector2 = Vector2(1.25, 0.75)
const STRETCH_DURATION: float = 0.1
const RECOVER_DURATION: float = 0.3
const REBOUND_SPEED: float = 80.0
const CRASH_TRAUMA: float = 0.7
const MIN_CRASH_ANGLE: float = 0.5
const CANDLE_CHARGE_INTERVAL: int = 2
const ROAR_SCALE: Vector2 = Vector2(1.3, 1.3)
const ROAR_GROW_DURATION: float = 0.2
const ROAR_TRAUMA: float = 1.0
const ENRAGE_HEALTH_RATIO: float = 0.5
const EYE_FADE_SPEED: float = 8.0
const GLOWING_STATES: Array[State] = [State.WINDUP, State.CHARGE, State.ROAR]
const STEP_FRAME: int = 3

@export var chase_duration: float = 3.0
@export var windup_duration: float = 0.6
@export var charge_duration: float = 0.7
@export var charge_multiplier: float = 4.0
@export var stun_duration: float = 1.2
@export var snuff_radius: float = 64.0
@export var candle_charge_duration: float = 2.0
@export var roar_duration: float = 1.0
@export var enraged_pace: float = 1.4

@onready var _step_sound: AudioStreamPlayer2D = $StepSound

var _state: State = State.CHASE
var _state_left: float = 0.0
var _charge_direction: Vector2 = Vector2.ZERO
var _charge_count: int = 0
var _target_candle: Candle
var _is_enraged: bool = false
var _pace: float = 1.0
var _scale_tween: Tween
var _eye_glow: float = 0.0


func _ready() -> void:
	super()
	_state_left = chase_duration
	_health.changed.connect(_on_health_changed)
	_sprite.frame_changed.connect(_on_sprite_frame_changed)
	
	
func _on_health_changed(current: int, maximum: int) -> void:
	if not _is_enraged and current <= maximum * ENRAGE_HEALTH_RATIO:
		_enrage()
		
	
func _on_sprite_frame_changed() -> void:
	if _sprite.animation == &"run" and _sprite.frame == STEP_FRAME:
		_step_sound.play()
		
		
func _enrage() -> void:
	_is_enraged = true
	_pace = enraged_pace
	_state = State.ROAR
	_state_left = roar_duration
	
	_tween_scale(ROAR_SCALE, ROAR_GROW_DURATION)
	_shake_camera(ROAR_TRAUMA)
	room.extinguish_candles(global_position, INF)
	enraged.emit()
	

func _physics_process(delta: float) -> void:
	_state_left -= delta
	if _state_left <= 0.0:
		_enter_next_state()
		
	var target_glow: float = 1.0 if _state in GLOWING_STATES else 0.0
	_eye_glow = move_toward(_eye_glow, target_glow, EYE_FADE_SPEED * delta)
	super(delta)
	
	if _state != State.CHARGE:
		return
	var crash_normal: Vector2 = _get_crash_normal()
	if crash_normal != Vector2.ZERO:
		_crash(crash_normal)
		
		
func _update_eye_glow() -> void:
	super()
	_eyes.modulate.a *= _eye_glow
		

func _get_crash_normal() -> Vector2:
	for i: int in get_slide_collision_count():
		var normal: Vector2 = get_slide_collision(i).get_normal()
		if -normal.dot(_charge_direction) > MIN_CRASH_ANGLE:
			return normal
	return Vector2.ZERO
	
	
func _crash(normal: Vector2) -> void:
	_state = State.STUNNED
	_state_left = stun_duration
	velocity = normal * REBOUND_SPEED
	
	_sprite.scale = SQUASH_SCALE
	_tween_scale(Vector2.ONE, RECOVER_DURATION)
	_shake_camera(CRASH_TRAUMA)
		
	room.extinguish_candles(global_position, snuff_radius)
	
	
func _shake_camera(trauma: float) -> void:
	var camera: ShakeCamera = get_viewport().get_camera_2d() as ShakeCamera
	if camera != null:
		camera.add_trauma(trauma)


func _enter_next_state() -> void:
	match _state:
		State.CHASE:
			_state = State.WINDUP
			_state_left = windup_duration / _pace
			_tween_scale(SQUASH_SCALE, _state_left)
			_target_candle = _pick_candle()
			_sprite.flip_h = _get_charge_goal().x < global_position.x
		State.WINDUP:
			_state = State.CHARGE
			_state_left = charge_duration if _target_candle == null else candle_charge_duration
			_charge_direction = global_position.direction_to(_get_charge_goal())
			_tween_scale(Vector2.ONE, STRETCH_DURATION)
		State.CHARGE, State.STUNNED, State.ROAR:
			_state = State.CHASE
			_state_left = chase_duration / _pace
			_tween_scale(Vector2.ONE, RECOVER_DURATION)
			

func _pick_candle() -> Candle:
	_charge_count += 1
	if _charge_count % CANDLE_CHARGE_INTERVAL != 0:
		return null
	return room.get_closest_lit_candle(_target.global_position)
	
	
func _get_charge_goal() -> Vector2:
	return _target.global_position if _target_candle == null else _target_candle.global_position
			

func _get_move_direction() -> Vector2:
	match _state:
		State.WINDUP, State.STUNNED, State.ROAR: return Vector2.ZERO
		State.CHARGE: 				 			 return _charge_direction * charge_multiplier
		_:			  				 			 return _get_chase_direction()


func _tween_scale(target: Vector2, duration: float) -> void:
	if _scale_tween != null:
		_scale_tween.kill()
	_scale_tween = create_tween()
	_scale_tween.tween_property(_sprite, "scale", target, duration)
