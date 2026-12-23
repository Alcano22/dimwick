class_name ItemPickup
extends Area2D

const SPRITE_BASE_Y: float = -6.0
const BOB_HEIGHT: float = 2.0
const BOB_SPEED: float = 3.0

var item: Item

var _time: float = 0.0

@onready var _sprite: Sprite2D = $Sprite2D


func _ready() -> void:
	_sprite.texture = item.icon
	body_entered.connect(_on_body_entered)
	

func _process(delta: float) -> void:
	_time += delta
	_sprite.position.y = SPRITE_BASE_Y + sin(_time * BOB_SPEED) * BOB_HEIGHT
	

func _on_body_entered(body: Node2D) -> void:
	var player: Player = body as Player
	if player == null:
		return
		
	player.pick_up(item)
	queue_free()
