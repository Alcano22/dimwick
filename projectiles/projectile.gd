class_name Projectile
extends Area2D

@export var speed: float = 160.0
@export var max_range: float = 120.0

var _direction: Vector2 = Vector2.ZERO
var _travelled: float = 0.0


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	
	
func _physics_process(delta: float) -> void:
	var step: float = speed * delta
	position += _direction * step
	_travelled += step
	
	if _travelled >= max_range:
		queue_free()
		

func launch(start: Vector2, direction: Vector2) -> void:
	position = start
	_direction = direction
	

func _on_body_entered(_body: Node2D) -> void:
	queue_free()
	
	
func _draw() -> void:
	draw_circle(Vector2(0.0, -6.0), 3.0, Color.SKY_BLUE)
	
