class_name Hud
extends CanvasLayer

const FADE_DURATION: float = 0.5

@onready var _heart_bar: HeartBar = $MarginContainer/HeartBar
@onready var _item_label: Label = $ItemLabel
@onready var _boss_candle: BossCandle = $BossCandle
@onready var _fade: ColorRect = $Fade

var _item_tween: Tween


func _ready() -> void:
	_item_label.modulate.a = 0.0
	_fade.modulate.a = 0.0
	
	
func show_item(item: Item) -> void:
	_show_message("%s\n%s" % [item.display_name, item.description])
	
	
func show_stage(stage: int) -> void:
	_show_message("Depth %d" % stage)
	
	
func fade_to(alpha: float) -> void:
	var tween: Tween = create_tween()
	tween.tween_property(_fade, "modulate:a", alpha, FADE_DURATION)
	await tween.finished
	
	
func _show_message(text: String) -> void:
	_item.label.text = text
	
	if _item_tween != null:
		_item_tween.kill()
	_item_tween = create_tween()
	_item_tween.tween_property(_item_label, "modulate:a", 1.0, 0.2)
	_item_tween.tween_interval(2.5)
	_item_tween.tween_property(_item_label, "modulate:a", 0.0, 0.5)


func track_health(health: Health) -> void:
	health.changed.connect(_heart_bar.set_health)
	_heart_bar.set_health(health.get_current(), health.max_health)
	
	
func track_boss(boss: Boss) -> void:
	_boss_candle.track_boss(boss)
