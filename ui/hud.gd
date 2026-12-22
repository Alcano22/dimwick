class_name Hud
extends CanvasLayer

@onready var _heart_bar: HeartBar = $MarginContainer/HeartBar


func track_health(health: Health) -> void:
	health.changed.connect(_heart_bar.set_health)
	_heart_bar.set_health(health.get_current(), health.max_health)
