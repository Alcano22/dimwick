class_name BossCandle
extends TextureProgressBar

const BURN_DURATION: float = 0.25
const FADE_DURATION: float = 0.5
const SMOLDER_DURATION: float = 2.0
const MIN_MAX_WIDTH: float = 4.0
const FLARE_SCALE: Vector2 = Vector2(2.5, 2.5)
const FLARE_DURATION: float = 0.8

@onready var _tip: Sprite2D = $Tip
@onready var _flame: AnimatedSprite2D = $Tip/Flame

var _burn_tween: Tween


func _ready() -> void:
	hide()
	step = 0.0
	value_changed.connect(_move_tip)
	
	
func track_boss(boss: Boss) -> void:
	var health: Health = boss.get_health()
	max_value = health.max_health
	value = health.get_current()
	_move_tip(value)
	health.changed.connect(_on_health_changed)
	boss.enraged.connect(_start_raging)
	
	_flame.play("burn")
	modulate.a = 0.0
	show()
	create_tween().tween_property(self, "modulate:a", 1.0, FADE_DURATION)
	
	
func _on_health_changed(current: int, _maximum: int) -> void:
	if _burn_tween != null:
		_burn_tween.kill()
	_burn_tween = create_tween()
	_burn_tween.tween_property(self, "value", float(current), BURN_DURATION)
	
	if current == 0:
		_flame.play("fade")
		_burn_tween.tween_interval(SMOLDER_DURATION)
		_burn_tween.tween_property(self, "modulate:a", 0.0, FADE_DURATION)
		
		
func _start_raging() -> void:
	_flame.play("rage")
	_flame.scale = FLARE_SCALE
	
	var tween: Tween = create_tween()
	tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(_flame, "scale", Vector2.ONE, FLARE_DURATION)
		
		
func _move_tip(_new_value: float) -> void:
	var wax_width: float = texture_progress.get_width() * ratio
	_tip.position.x = texture_progress_offset.x + maxf(wax_width, MIN_MAX_WIDTH)
