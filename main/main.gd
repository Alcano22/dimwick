extends Node2D

const CAMERA_PAN_DURATION: float = 0.35

@onready var _player: Player = $Player
@onready var _projectiles: Node2D = $Projectiles
@onready var _dungeon: Dungeon = $Dungeon
@onready var _camera: Camera2D = $Camera2D
@onready var _hud: Hud = $Hud


func _ready() -> void:
	_player.projectile_fired.connect(_on_player_projectile_fired)
	_dungeon.room_entered.connect(_on_dungeon_room_entered)
	_player.died.connect(_on_player_died)
	_hud.track_health(_player.get_health())
	_dungeon.enemy_killed.connect(_player.absorb_kill_light)
	_dungeon.room_cleared.connect(_player.refill_light)
	
	
func _on_player_projectile_fired(projectile: Projectile) -> void:
	_projectiles.add_child(projectile)
	
	
func _on_dungeon_room_entered(room: Room, direction: Vector2i) -> void:
	for projectile: Node in _projectiles.get_children():
		projectile.queue_free()
		
	_player.set_physics_process(false)
	_player.global_position = room.get_entry_position(direction)
	
	var tween: Tween = create_tween()
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(_camera, "global_position", room.get_center(), CAMERA_PAN_DURATION)
	await tween.finished
	
	_player.set_physics_process(true)
	
	room.activate()
	
	
func _on_player_died() -> void:
	get_tree().reload_current_scene.call_deferred()
