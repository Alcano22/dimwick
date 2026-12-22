class_name Door
extends Area2D

signal entered(direction: Vector2i)

var direction: Vector2i


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	
	
func _on_body_entered(_body: Node2D) -> void:
	entered.emit(direction)
