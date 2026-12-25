extends Node2D

const CAMERA_PAN_DURATION: float = 0.35
const AMBIENT_FADE_DURATION: float = 0.6
const DARK_COLOR: Color = Color.BLACK
const LIT_COLOR: Color = Color(0.29, 0.27, 0.38)
const LIGHT_PER_MOTE: float = 3.0
const MAX_MOTES: int = 8
const HIT_TRAUMA: float = 0.7
const KILL_TRAUMA: float = 0.4
const STAGE_HEAL: int = 2
const STAGE_TITLE_DURATION: float = 1.4

@export var light_mote_scene: PackedScene
@export var ember_scene: PackedScene

@onready var _player: Player = $Player
@onready var _projectiles: Node2D = $Projectiles
@onready var _dungeon: Dungeon = $Dungeon
@onready var _camera: ShakeCamera = $Camera2D
@onready var _hud: Hud = $Hud
@onready var _ambient: CanvasModulate = $CanvasModulate
@onready var _effects: Node2D = $Effects


func _ready() -> void:
	_player.projectile_fired.connect(_on_player_projectile_fired)
	_dungeon.room_entered.connect(_on_dungeon_room_entered)
	_player.died.connect(_on_player_died)
	_hud.track_health(_player.get_health())
	_dungeon.enemy_killed.connect(_on_enemy_killed)
	_dungeon.room_cleared.connect(_player.refill_light)
	_ambient.color = LIT_COLOR
	_dungeon.room_cleared.connect(_fade_ambient.bind(LIT_COLOR))
	_player.damaged.connect(_camera.add_trauma.bind(HIT_TRAUMA))
	_player.item_picked_up.connect(_hud.show_item)
	_dungeon.boss_awakened.connect(_hud.track_boss)
	_dungeon.stage_completed.connect(_on_stage_completed)
	_hud.show_map(_dungeon.get_layout(), _dungeon.get_current_cell())
	_dungeon.room_cleared.connect(_hud.set_map_lit.bind(true))
	_player.item_picked_up.connect(_spawn_companion)
	
	
func _on_stage_completed() -> void:
	_player.set_physics_process(false)
	await _hud.fade_to(1.0)
	
	for node: Node in _projectiles.get_children() + _effects.get_children():
		node.queue_free()
	_dungeon.enter_next_stage()
	_hud.show_map(_dungeon.get_layout(), _dungeon.get_current_cell())
	_player.global_position = _dungeon.get_start_position()
	_player.get_health().heal(STAGE_HEAL)
	_camera.global_position = _player.global_position
	
	_hud.show_stage(_dungeon.get_stage())
	await get_tree().create_timer(STAGE_TITLE_DURATION).timeout
	await _hud.fade_to(0.0)
	_player.set_physics_process(true)
	
	
func _on_player_projectile_fired(projectile: Projectile) -> void:
	projectile.shattered.connect(_spawn_ember)
	_projectiles.add_child(projectile)
	
	
func _spawn_ember(at: Vector2, light: float) -> void:
	var ember: Ember = ember_scene.instantiate()
	ember.launch(at, _player, light)
	_projectiles.add_child.call_deferred(ember)
	
	
func _spawn_companion(item: Item) -> void:
	if item.companion_scene == null:
		return
		
	var companion: Node2D = item.companion_scene.instantiate()
	companion.position = _player.position
	add_child.call_deferred(companion)
	
	
func _on_dungeon_room_entered(room: Room, direction: Vector2i) -> void:
	for projectile: Node in _projectiles.get_children():
		projectile.queue_free()
		
	_player.set_physics_process(false)
	_player.global_position = room.get_entry_position(direction)
	
	_fade_ambient(LIT_COLOR if room.is_safe() else DARK_COLOR)
	
	_hud.enter_map_room(_dungeon.get_current_cell())
	_hud.set_map_lit(room.is_safe())
	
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
	
	
func _on_enemy_killed(death_position: Vector2, light: float) -> void:
	_camera.add_trauma(KILL_TRAUMA)
	
	var target: Node2D = _find_light_target(death_position)
	var count: int = clampi(ceili(light / LIGHT_PER_MOTE), 1, MAX_MOTES)
	for i: int in count:
		var mote: LightMote = light_mote_scene.instantiate()
		mote.launch(death_position, target, _player, light / count)
		_effects.add_child(mote)
		
		
func _find_light_target(from: Vector2) -> Node2D:
	var closest: Node2D = _player
	for eater: LightEater in get_tree().get_nodes_in_group("light_eaters"):
		if eater.is_queued_for_deletion() or not eater.can_process() or eater.is_full():
			continue
		if eater.global_position.distance_to(from) < closest.global_position.distance_to(from):
			closest = eater
	return closest
