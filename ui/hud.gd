class_name Hud
extends CanvasLayer

const FADE_DURATION: float = 0.5

@onready var _heart_bar: HeartBar = $MarginContainer/HeartBar
@onready var _boss_candle: BossCandle = $BossCandle
@onready var _fade: ColorRect = $Fade
@onready var _item_bar: ItemBar = $ItemBar
@onready var _banner: Banner = $Banner
@onready var _minimap: Minimap = $Minimap


func _ready() -> void:
	_fade.modulate.a = 0.0
	
	
func show_item(item: Item) -> void:
	_banner.open(item.display_name, item.description)
	_item_bar.add_item(item)
	
	
func show_stage(stage: int) -> void:
	_banner.open("Depth %d" % stage)
	
	
func fade_to(alpha: float) -> void:
	var tween: Tween = create_tween()
	tween.tween_property(_fade, "modulate:a", alpha, FADE_DURATION)
	await tween.finished
	
	
func track_health(health: Health) -> void:
	health.changed.connect(_heart_bar.set_health)
	_heart_bar.set_health(health.get_current(), health.max_health)
	
	
func track_boss(boss: Boss) -> void:
	_boss_candle.track_boss(boss)
	
	
func show_map(layout: Dictionary[Vector2i, RoomData], start_cell: Vector2i) -> void:
	_minimap.show_layout(layout, start_cell)
	
	
func enter_map_room(cell: Vector2i) -> void:
	_minimap.enter_room(cell)
	
	
func set_map_lit(is_lit: bool) -> void:
	_minimap.set_lit(is_lit)
