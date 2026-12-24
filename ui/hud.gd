class_name Hud
extends CanvasLayer

@onready var _heart_bar: HeartBar = $MarginContainer/HeartBar
@onready var _item_label: Label = $ItemLabel
@onready var _boss_candle: BossCandle = $BossCandle

var _item_tween: Tween


func _ready() -> void:
	_item_label.modulate.a = 0.0
	
	
func show_item(item: Item) -> void:
	_item_label.text = "%s\n%s" % [item.display_name, item.description]
	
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
