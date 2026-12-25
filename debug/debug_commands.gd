class_name DebugCommands
extends Node

const KILL_DAMAGE: int = 9999
const MAX_SPAWN_COUNT: int = 20
const FIGHT_MESSAGE: String = "Not during a fight, use 'kill' first"
const ROOM_TYPES: Dictionary[String, RoomData.Type] = {
	"start": 	RoomData.Type.START,
	"treasure": RoomData.Type.TREASURE,
	"boss": 	RoomData.Type.BOSS
}

@export var console: DebugConsole
@export var player: Player
@export var dungeon: Dungeon


func _ready() -> void:
	console.register("item", 	"Give an item: item mirror", 			  _give_item)
	console.register("goto", 	"Teleport: goto boss, treasure or start", _go_to)
	console.register("spawn", 	"Spawn enemies: spawn goblin 3", 		  _spawn)
	console.register("hit", 	"Damage all enemies: hit 15", 			  _hit)
	console.register("kill", 	"Kill all enemies in the room", 		  _kill)
	console.register("god", 	"Toggle invulnerability", 			 	  _toggle_god)
	console.register("heal", 	"Refill health and light", 				  _heal)
	console.register("stage", 	"Go to the next stage", 				  _next_stage)
	console.register("restart", "Restart the run", 						  _restart)
	
	
func _give_item(args: PackedStringArray) -> String:
	var item: Item = _find(dungeon.items, args) as Item
	if item == null:
		return "Items: " + _list_names(dungeon.items)
		
	player.pick_up(item)
	return "Picked up " + item.display_name
	
	
func _go_to(args: PackedStringArray) -> String:
	if args.is_empty() or not ROOM_TYPES.has(args[0]):
		return "Rooms: " + ", ".join(ROOM_TYPES.keys())
	if not dungeon.get_current_room().is_safe():
		return FIGHT_MESSAGE
	if not dungeon.teleport_to(ROOM_TYPES[args[0]]):
		return "This stage has no such room"
		
	console.close()
	return "Teleported to " + args[0]
	
	
func _spawn(args: PackedStringArray) -> String:
	var scene: PackedScene = _find(dungeon.enemy_scenes, args) as PackedScene
	if scene == null:
		return "Enemies: " + _list_names(dungeon.enemy_scenes)
	if dungeon.get_current_room_type() == RoomData.Type.BOSS:
		return "Not in the boss room"
		
	var count: int = 1
	if args.size() > 1:
		count = clampi(args[1].to_int(), 1, MAX_SPAWN_COUNT)
		
	var room: Room = dungeon.get_current_room()
	room.spawn_enemies([scene], count)
	room.activate()
	return "Spawned %d" % count
	
	
func _hit(args: PackedStringArray) -> String:
	if args.is_empty() or args[0].to_int() <= 0:
		return "Usage: hit 15"
		
	dungeon.get_current_room().damage_enemies(args[0].to_int())
	return "Dealt %d damage" % args[0].to_int()
	
	
func _kill(_args: PackedStringArray) -> String:
	dungeon.get_current_room().damage_enemies(KILL_DAMAGE)
	return "Killed all enemies"
	
	
func _toggle_god(_args: PackedStringArray) -> String:
	var health: Health = player.get_health()
	health.is_invulnerable = not health.is_invulnerable
	return "God mode " + ("on" if health.is_invulnerable else "off")
	
	
func _heal(_args: PackedStringArray) -> String:
	var health: Health = player.get_health()
	health.heal(health.max_health)
	player.refill_light()
	return "Healed"
	
	
func _next_stage(_args: PackedStringArray) -> String:
	if not dungeon.get_current_room().is_safe():
		return FIGHT_MESSAGE
		
	console.close()
	dungeon.stage_completed.emit()
	return "Descending"
	
	
func _restart(_args: PackedStringArray) -> String:
	console.close()
	get_tree().reload_current_scene.call_deferred()
	return "Restarting"
	
	
func _find(resources: Array, args: PackedStringArray) -> Resource:
	if args.is_empty():
		return null
	for resource: Resource in resources:
		if resource.resource_path.get_file().begins_with(args[0]):
			return resource
	return null
	
	
func _list_names(resources: Array) -> String:
	var names: PackedStringArray = []
	for resource: Resource in resources:
		var file_name: String = resource.resource_path.get_file().get_basename()
		if not names.has(file_name):
			names.append(file_name)
	return ", ".join(names)
