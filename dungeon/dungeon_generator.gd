class_name DungeonGenerator
extends RefCounted

const DIRECTIONS: Array[Vector2i] = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]
const MAX_ATTEMPTS: int = 200
const SKIP_CHANCE: float = 0.5


func generate(room_count: int, rng: RandomNumberGenerator) -> Dictionary[Vector2i, RoomData]:
	for attempt: int in MAX_ATTEMPTS:
		var rooms: Dictionary[Vector2i, RoomData] = _grow_rooms(room_count, rng)
		if rooms.size() == room_count and _assign_special_rooms(rooms, rng):
			return rooms
			
	push_error("Dungeon generation failed after %d attempts" % MAX_ATTEMPTS)
	return {}
	
	
func _grow_rooms(room_count: int, rng: RandomNumberGenerator) -> Dictionary[Vector2i, RoomData]:
	var start: RoomData = RoomData.new(Vector2i.ZERO, 0)
	start.type = RoomData.Type.START
	
	var rooms: Dictionary[Vector2i, RoomData] = {}
	rooms[start.cell] = start
	var queue: Array[RoomData] = [start]
	
	while not queue.is_empty():
		var current: RoomData = queue.pop_front()
		
		for direction: Vector2i in DIRECTIONS:
			if rooms.size() >= room_count:
				return rooms
				
			var cell: Vector2i = current.cell + direction
			if rooms.has(cell) or _count_neighbors(rooms, cell) > 1:
				continue
			if rng.randf() < SKIP_CHANCE:
				continue
				
			var room: RoomData = RoomData.new(cell, current.distance + 1)
			rooms[cell] = room
			queue.append(room)
			
	return rooms
	
	
func _assign_special_rooms(rooms: Dictionary[Vector2i, RoomData], rng: RandomNumberGenerator) -> bool:
	var dead_ends: Array[RoomData] = []
	for room: RoomData in rooms.values():
		if room.type == RoomData.Type.NORMAL and _count_neighbors(rooms, room.cell) == 1:
			dead_ends.append(room)
			
	if dead_ends.size() < 2:
		return false
		
	dead_ends.sort_custom(func(a: RoomData, b: RoomData) -> bool: return a.distance > b.distance)
	dead_ends[0].type = RoomData.Type.BOSS
	dead_ends[rng.randi_range(1, dead_ends.size() - 1)].type = RoomData.Type.TREASURE
	return true
	

func _count_neighbors(rooms: Dictionary[Vector2i, RoomData], cell: Vector2i) -> int:
	var count: int = 0
	for direction: Vector2i in DIRECTIONS:
		if rooms.has(cell + direction):
			count += 1
	return count
