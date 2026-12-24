class_name Banner
extends Control

const BURN_DURATION: float = 1.0
const HOLD_DURATION: float = 2.0
const FADE_DURATION: float = 0.4

@onready var _reveal: Control = $Reveal
@onready var _title: Label = $Reveal/Title
@onready var _description: Label = $Reveal/Description
@onready var _flame: AnimatedSprite2D = $Flame
@onready var _full_width: float = _reveal.size.x

var _tween: Tween


func _ready() -> void:
	hide()
	
	
func open(title: String, description: String = "") -> void:
	_title.text = title
	_description.text = description
	_reveal.size.x = 0.0
	_flame.position.x = _reveal.position.x
	_flame.play("burn")
	modulate.a = 1.0
	show()
	
	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	_tween.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_tween.tween_property(_reveal, "size:x", _full_width, BURN_DURATION)
	_tween.parallel().tween_property(_flame, "position:x", _reveal.position.x + _full_width, BURN_DURATION)
	_tween.tween_callback(_flame.play.bind("fade"))
	_tween.tween_interval(HOLD_DURATION)
	_tween.tween_property(self, "modulate:a", 0.0, FADE_DURATION)
	_tween.tween_callback(hide)
