extends Node2D

@onready var _player: Player = $Player
@onready var _projectiles: Node2D = $Projectiles


func _ready() -> void:
	_player.projectile_fired.connect(_on_player_projectile_fired)
	
	
func _on_player_projectile_fired(projectile: Projectile) -> void:
	_projectiles.add_child(projectile)
