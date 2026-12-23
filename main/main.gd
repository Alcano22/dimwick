extends Node2D

const CAMERA_PAN_DURATION: float = 0.35
const AMBIENT_FADE_DURATION: float = 0.6
const DARK_COLOR: Color = Color.BLACK
const LIT_COLOR: Color = Color(0.29, 0.27, 0.38)

@onready var _player: Player = $Player
@onready var _projectiles: Node2D = $Projectiles
@onready var _dungeon: Dungeon = $Dungeon
@onready var _camera: Camera2D = $Camera2D
@onready var _hud: Hud = $Hud
@onready var _ambient: CanvasModulate = $CanvasModulate


func _ready() -> void:
	_player.projectile_fired.connect(_on_player_projectile_fired)
	_dungeon.room_entered.connect(_on_dungeon_room_entered)
	_player.died.connect(_on_player_died)
	_hud.track_health(_player.get_health())
	_dungeon.enemy_killed.connect(_player.absorb_kill_light)
	_dungeon.room_cleared.connect(_player.refill_light)
	_ambient.color = LIT_COLOR
	_dungeon.room_cleared.connect(_fade_ambient.bind(LIT_COLOR))
	
	
func _on_player_projectile_fired(projectile: Projectile) -> void:
	_projectiles.add_child(projectile)
	
	
func _on_dungeon_room_entered(room: Room, direction: Vector2i) -> void:
	for projectile: Node in _projectiles.get_children():
		projectile.queue_free()
		
	_player.set_physics_process(false)
	_player.global_position = room.get_entry_position(direction)
	
	_fade_ambient(LIT_COLOR if room.is_safe() else DARK_COLOR)
	
	var tween: Tween = create_tween()
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(_camera, "global_position", room.get_center(), CAMERA_PAN_DURATION)
	await tween.finished
	
	_player.set_physics_process(true)
	
	room.activate()
	
	
func _fade_ambient(color: Color) -> void:
	create_tween().tween_property(_ambient, "color", color, AMBIENT_FADE_DURATION)
	
	
func _on_player_died() -> void:
	get_tree().reload_current_scene.call_deferred()
