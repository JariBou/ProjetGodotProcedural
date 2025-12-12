class_name LevelGenerator extends Node

enum Biome {FOREST = 1, MYSTICAL = 2, DESERT = 3}

@export var room_range: Vector2i = Vector2i(7, 15)
@export var secondary_paths_range: Vector2i = Vector2i(2, 5)
@export var secondary_paths_attempts: int = 3
@export var bonus_rooms_range: Vector2i = Vector2i(1, 5)
@export var rooms_data : RoomsData;
@export var grid_size: int = 5000;
@export var is_random: bool = false;

@export var biome_room_datas: Dictionary[Biome, RoomsData];

@export var room_map: Array[Array];


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	#Test();
	await get_tree().create_timer(0.5).timeout
	var biome: Biome = randi_range(1, 3) as Biome;
	GenerateLevel(biome);
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func GenerateLevel(biome: Biome):
	Player.Instance._set_state(CharacterBase.STATE.STUNNED);
	Fader.SetFadeValue(1);
	var array_size : int = room_range.y*2 + secondary_paths_range.y*secondary_paths_attempts + 3 as int;
	var visited_rooms: Array[Vector2i] = []
	room_map = []
	if is_random:
		rooms_data = biome_room_datas[biome];
		
	for x in range(array_size):
		room_map.append([])
		for y in range(array_size):
			room_map[x].append(null)
			
	
	var center : int = array_size/2.0 as int;
	var current_pos: Vector2i = Vector2i(center, center);
	
	var room_count: int = randi_range(room_range.x, room_range.y);

	var startRoomData = rooms_data.GetRandomStartRoom();
	var startRoom = startRoomData.CreateAndSetup();
	startRoom.room_type = MyRoom.RoomType.START;
	startRoom.global_position = Vector2(0, 0)
	var roomRelativePos = Vector2i(0, 0);
	startRoom.room_relative_pos = roomRelativePos;
	startRoom.room_pos = current_pos;
	room_map[current_pos.x][current_pos.y] = startRoom;
	visited_rooms.push_back(Vector2i(center, center));
	add_child(startRoom)
	
	Player.Instance.global_position = startRoom.GetDefaultPlayerSpawnPos();
	print("Starting at: ", current_pos)
	await get_tree().create_timer(0.01).timeout
	
	var i: int = 0;
	var prevRoom: MyRoom = null;
	
	# REGULAR ROOMS
	while (i != room_count):
		var temp_room: MyRoom = room_map[current_pos.x][current_pos.y] as MyRoom;
		if (temp_room == prevRoom):
			temp_room = GetRandomRoomWithFreeDirections();
			current_pos = temp_room.room_pos;
		prevRoom = temp_room;
		var directions: Array[Utils.ORIENTATION] = prevRoom.GetFreeDirections();
		directions.shuffle();
		for direction in directions:
			var vec_dir: Vector2i = Utils.OrientationToDir(direction)
			var neighbour: Vector2i = current_pos + vec_dir; 
			if (neighbour.x >= room_map.size() || neighbour.x < 0):
				continue;
			if (neighbour.y >= room_map[neighbour.x].size() || neighbour.y < 0):
				continue;
			var pot_room = room_map[neighbour.x][neighbour.y]
			if pot_room != null:
				continue;
			
			var mask_vec = Vector2(vec_dir.x, -vec_dir.y);
			var random_room = rooms_data.GetRandomRoomWithOrientation(Utils.OppositeOrientation(direction));
			if random_room == null:
				continue;
			
			roomRelativePos += vec_dir;
			var room: MyRoom = random_room.CreateAndSetup();
			
			var curr_bounds = room.get_local_bounds();
			room.position = prevRoom.position + prevRoom.get_local_bounds().size * Vector2(0.5, -0.5) + Vector2(grid_size, grid_size) * mask_vec - curr_bounds.size * Vector2(0.5, -0.5);
			add_child(room);
			GeneratePath(prevRoom, room, direction);
			
			room_map[neighbour.x][neighbour.y] = room;
			current_pos = neighbour;
			room.room_pos = current_pos;
			room.room_relative_pos = roomRelativePos;
			room.room_type = MyRoom.RoomType.REGULAR;
			print("Moving to: ", current_pos, "  ", Utils.ORIENTATION.find_key(direction))
			await get_tree().create_timer(0.01).timeout
			break
		i+=1;
		
	i = 0;
	# SECONDARY PATHS ROOMS
	while (i != secondary_paths_attempts):
		prevRoom = GetRandomRoomWithFreeDirections();
		var path_size: int = randi_range(secondary_paths_range.x, secondary_paths_range.y);
		var j: int = 0;
		if prevRoom == null:
			break;
		roomRelativePos = prevRoom.room_relative_pos;
		current_pos = prevRoom.room_pos;
		while (j < path_size):
			prevRoom = room_map[current_pos.x][current_pos.y] as MyRoom;
			var directions: Array[Utils.ORIENTATION] = prevRoom.GetFreeDirections();
			directions.shuffle();
			for direction in directions:
				var vec_dir: Vector2i = Utils.OrientationToDir(direction)
				var neighbour: Vector2i = current_pos + vec_dir; 
				if (neighbour.x >= room_map.size() || neighbour.x < 0):
					continue;
				if (neighbour.y >= room_map[neighbour.x].size() || neighbour.y < 0):
					continue;
				var pot_room = room_map[neighbour.x][neighbour.y]
				if pot_room != null:
					continue;
				
				var mask_vec = Vector2(vec_dir.x, -vec_dir.y);
				var random_room = rooms_data.GetRandomRoomWithOrientation(Utils.OppositeOrientation(direction));
				if random_room == null:
					continue;
				
				roomRelativePos += vec_dir;
				var room: MyRoom = random_room.CreateAndSetup();
				
				var curr_bounds = room.get_local_bounds();
				room.position = prevRoom.position + prevRoom.get_local_bounds().size * Vector2(1, -1)/2 + Vector2(grid_size, grid_size) * mask_vec - curr_bounds.size * Vector2(1, -1)/2;
				add_child(room);
				GeneratePath(prevRoom, room, direction);
				
				room_map[neighbour.x][neighbour.y] = room;
				current_pos = neighbour;
				room.room_pos = current_pos;
				room.room_relative_pos = roomRelativePos;
				room.room_type = MyRoom.RoomType.REGULAR;
				print("Moving to: ", current_pos, "  ", Utils.ORIENTATION.find_key(direction))
				await get_tree().create_timer(0.1).timeout
				break
			j+=1
		i+=1;
	
	# BOSS ROOM
	var boss_room: MyRoom = null;
	var boss_attempts: int = 0;
	while boss_room == null:
		boss_attempts += 1;
		if boss_attempts > 100:
			printerr("CANNOT INSTANTIATE BOSS ROOM");
			break;
		var connect_room = GetRandomRoomWithFreeDirections();
		if connect_room == null:
			printerr("CANNOT INSTANTIATE ROOM BOSS: NO FREE ROOMS");
			break;
		current_pos = connect_room.room_pos;
		roomRelativePos = connect_room.room_relative_pos;
		print("Trying to create boss room with connected room at ", current_pos)
		var directions: Array[Utils.ORIENTATION] = connect_room.GetFreeDirections();
		directions.shuffle();
		for direction in directions:
			var vec_dir: Vector2i = Utils.OrientationToDir(direction)
			
			var neighbour: Vector2i = current_pos + vec_dir; 
			if (neighbour.x >= room_map.size() || neighbour.x < 0):
				continue;
			if (neighbour.y >= room_map[neighbour.x].size() || neighbour.y < 0):
				continue;
			var pot_room = room_map[neighbour.x][neighbour.y]
			if pot_room != null:
				continue;
				
			var mask_vec = Vector2(vec_dir.x, -vec_dir.y);
			var random_room = rooms_data.GetRandomBossRoomWithOrientation(Utils.OppositeOrientation(direction));
			if random_room == null:
				continue;
				
			print("Trying to create boss room at ", neighbour)
			
			var temp_current_pos: Vector2i = neighbour;
			var possible_boss_dirs: Array[Utils.ORIENTATION] = Utils.GetOrientations(random_room.openings ^ Utils.OppositeOrientation(direction))
			print("possible_boss_dirs = ", possible_boss_dirs)
			if possible_boss_dirs.size() == 0:
				continue;

			var teleporter_room: MyRoom = null;
			var tp_mask_vec: Vector2;
			var tp_neighbour: Vector2i
			var tp_dir: Utils.ORIENTATION;
			
			for tp_direction in possible_boss_dirs:
				var tp_vec_dir: Vector2i = Utils.OrientationToDir(tp_direction)
				tp_neighbour = temp_current_pos + tp_vec_dir; 
				if (tp_neighbour.x >= room_map.size() || tp_neighbour.x < 0):
					continue;
				if (tp_neighbour.y >= room_map[tp_neighbour.x].size() || tp_neighbour.y < 0):
					continue;
				var tp_pot_room = room_map[tp_neighbour.x][tp_neighbour.y]
				if tp_pot_room != null:
					continue;
				
				tp_mask_vec = Vector2(tp_vec_dir.x, -tp_vec_dir.y);
				print("Trying to get teleporter from boss room exit at ", Utils.ORIENTATION.find_key(direction), " to teleporter with entry at ", Utils.ORIENTATION.find_key(Utils.OppositeOrientation(tp_direction)))
				var tp_random_room = rooms_data.GetRandomTeleporterRoomWithOrientation(Utils.OppositeOrientation(tp_direction));
				if tp_random_room == null:
					continue;
					
				teleporter_room = tp_random_room.CreateAndSetup();
				tp_dir = tp_direction;
				
					
			if (teleporter_room == null):
				continue;
			
			roomRelativePos += vec_dir;
			boss_room = random_room.CreateAndSetup();
			boss_room.room_type = MyRoom.RoomType.BOSS;
			var curr_bounds = boss_room.get_local_bounds();
			boss_room.position = connect_room.position + connect_room.get_local_bounds().size * Vector2(0.5, -0.5) + Vector2(grid_size, grid_size) * mask_vec - curr_bounds.size * Vector2(0.5, -0.5);
			add_child(boss_room);
			GeneratePath(connect_room, boss_room, direction);
			
			room_map[neighbour.x][neighbour.y] = boss_room;
			boss_room.room_pos = neighbour;
			boss_room.room_relative_pos = roomRelativePos;
			
			teleporter_room.room_type = MyRoom.RoomType.TELEPORTER;
			var tp_curr_bounds = teleporter_room.get_local_bounds();
			teleporter_room.position = boss_room.position + boss_room.get_local_bounds().size * Vector2(0.5, -0.5) + Vector2(grid_size, grid_size) * tp_mask_vec - tp_curr_bounds.size * Vector2(0.5, -0.5);
			add_child(teleporter_room);
			GeneratePath(boss_room, teleporter_room, tp_dir);
			
			room_map[tp_neighbour.x][tp_neighbour.y] = teleporter_room;
			teleporter_room.room_pos = tp_neighbour;
			teleporter_room.room_relative_pos = boss_room.room_relative_pos + Utils.OrientationToDir(tp_dir);
			current_pos = tp_neighbour;
			break
			
			
	# Bonus rooms
	if (rooms_data.bonus_rooms.size()>0):
		var bonus_rooms_count: int = randi_range(room_range.x, room_range.y);
		
		var attempt_count: int = 0;
		var max_attempt_count: int = 50;
		i = 0
		while (i != bonus_rooms_count):
			var bonus_room: MyRoom = null;
			attempt_count = 0;
			while (bonus_room == null and attempt_count < max_attempt_count):
				attempt_count += 1;
				var connect_room = GetRandomRoomWithFreeDirections();
				if connect_room == null:
					printerr("CANNOT INSTANTIATE BONUS BOSS");
					break;
				current_pos = connect_room.room_pos;
				var directions: Array[Utils.ORIENTATION] = connect_room.GetFreeDirections();
				directions.shuffle();
				for direction in directions:
					var vec_dir: Vector2i = Utils.OrientationToDir(direction)
					
					var neighbour: Vector2i = current_pos + vec_dir; 
					if (neighbour.x >= room_map.size() || neighbour.x < 0):
						continue;
					if (neighbour.y >= room_map[neighbour.x].size() || neighbour.y < 0):
						continue;
					var pot_room = room_map[neighbour.x][neighbour.y]
					if pot_room != null:
						continue;
						
					var mask_vec = Vector2(vec_dir.x, -vec_dir.y);
					var random_room = rooms_data.GetRandomBonusRoomWithOrientation(Utils.OppositeOrientation(direction));
					if random_room == null:
						continue;
					
					roomRelativePos += vec_dir;
					bonus_room = random_room.CreateAndSetup();
					bonus_room.room_type = MyRoom.RoomType.SPECIAL;
					var curr_bounds = bonus_room.get_local_bounds();
					bonus_room.position = connect_room.position + connect_room.get_local_bounds().size * Vector2(0.5, -0.5) + Vector2(grid_size, grid_size) * mask_vec - curr_bounds.size * Vector2(0.5, -0.5);
					add_child(bonus_room);
					GeneratePath(connect_room, bonus_room, direction);
					
					room_map[neighbour.x][neighbour.y] = bonus_room;
					current_pos = neighbour;
					bonus_room.room_pos = current_pos;
				
			i+=1;

	Fader.SetFadeValueOver(0.75, .2);
	for r in MyRoom.all_rooms:
		r.init();
	await Fader.FadeIn(0.5);
	Player.Instance._set_state(CharacterBase.STATE.IDLE);
	pass
	
func FindRoomAt(pos: Vector2i) -> MyRoom:
	for r in MyRoom.all_rooms:
		if r.room_pos == pos:
			return r;
	return null;
	
func GetRandomRoomWithFreeDirections() -> MyRoom:
	var rooms = MyRoom.all_rooms;
	rooms.shuffle();
	for r: MyRoom in rooms:
		if (r.GetFreeDirections().size() != 0):
		#if (r.room_type == MyRoom.RoomType.REGULAR) and (r.GetFreeDirections().size() != 0):
			return r;
	return null;
	
func GeneratePath(prevRoom: MyRoom, toRoom: MyRoom, direction: Utils.ORIENTATION):
	#if (prevRoom.is_start_room):
		#return
	prevRoom.GenerateExitAndLink(toRoom, direction);;
	toRoom.GenerateExitAndLink(prevRoom, Utils.OppositeOrientation(direction));
	toRoom.teleporters.back().target_teleporter = prevRoom.teleporters.back();
	prevRoom.teleporters.back().target_teleporter = toRoom.teleporters.back();
	
	pass
