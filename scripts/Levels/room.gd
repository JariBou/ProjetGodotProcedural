class_name MyRoom extends Node2D

enum RoomType {REGULAR = 0, START = 1, BOSS = 2, SPECIAL = 3, SUB_ROOM = 4, TELEPORTER = 5}

# Position of the room in index coordinates. Coordinates {0,0} are the coordinates of the central room. Room {1,0} is on the right side of room {0,0}.
@export var room_pos : Vector2i = Vector2i.ZERO
@export var room_relative_pos : Vector2i = Vector2i.ZERO
# Size of the room in index coordinates. By default : {1,1}.
@export var room_size : Vector2i = Vector2i.ONE
@export var tilemap_layers : Array[TileMapLayer]
@onready var _cam : CameraFollow = $/root/MainScene/Camera2D
@onready var cam_bounds_detection: CollisionShape2D = $Area2D/CollisionShape2D
@export var wall_for_doors_layer: TileMapLayer;
@export var override_cam_bounds: bool;
@export var player_default_spawn: Sprite2D;
@export var room_type : RoomType = RoomType.REGULAR;
var player_default_spawn_pos: Vector2 = Vector2.ZERO;

@export var spawner: Spawner;

var room_openings : int;

var doors : Array[Door]
var teleporters: Array[Teleporter]

static var all_rooms : Array[MyRoom]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	all_rooms.push_back(self)
	if player_default_spawn != null:
		player_default_spawn_pos = player_default_spawn.global_position;
		player_default_spawn.queue_free();
	if not override_cam_bounds:
		var world_bounds = get_local_bounds();
		cam_bounds_detection.position = world_bounds.position + world_bounds.size/2
		cam_bounds_detection.shape.extents = world_bounds.size/2;
	#if is_start_room:
		#Player.Instance.enter_room(self)

func EnableTeleporters():
	for tp in teleporters:
		tp.Enable();
		
func DisableTeleporters():
	for tp in teleporters:
		tp.Disable();
		
func LockTeleporters():
	for tp in teleporters:
		tp.Lock();
		
func UnlockTeleporters():
	for tp in teleporters:
		tp.Unlock();

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	
func on_enter_room(from : MyRoom) -> void:
	var camera_bounds: Rect2;
	if override_cam_bounds:
		camera_bounds = Rect2(cam_bounds_detection.global_position - cam_bounds_detection.shape.extents, cam_bounds_detection.shape.extents*2);
	else:
		camera_bounds = get_world_bounds();
	_cam.set_bounds(camera_bounds);
	_cam.snap_to_target();
	
	await get_tree().create_timer(0.5).timeout
	if (spawner != null) and (room_type != RoomType.START):
		spawner.StartSpawner();
	
func get_local_bounds() -> Rect2:
	var room_bounds = Rect2()
	if tilemap_layers == null || tilemap_layers.size() == 0:
		return room_bounds
	## Encapsulate all tilemap_layers
	for tilemap in tilemap_layers:
		var bounds = tilemap.get_used_rect() # Gives rect in nb of tiles not pixels
		var size_pixel = tilemap.tile_set.tile_size
		bounds.position = Vector2i(bounds.position.x * size_pixel.x, bounds.position.y * size_pixel.y)
		bounds.size = Vector2i(bounds.size.x * size_pixel.x, bounds.size.y * size_pixel.y)
		room_bounds = room_bounds.merge(bounds)
	return room_bounds
	
func GetDefaultPlayerSpawnPos() -> Vector2:
	return player_default_spawn_pos;
	
func get_world_bounds() -> Rect2:
	var result = get_local_bounds()
	result.position += global_position
	return result
	
func init():
	for child in get_children():
		if child is Spawner:
			spawner = child;
			break;
	
	if spawner != null:
		if room_type == RoomType.START:
			spawner.Delete();
			spawner = null;
		else:
			spawner.spawner_cleared = UnlockTeleporters;
			LockTeleporters();
	
func _exit_tree() -> void:
	all_rooms.erase(self)
	
func has_door_to_dir(dir : Utils.ORIENTATION):
	for door in doors:
		if door.orientation == dir:
			return true;
	return false;
	
func _on_area_2d_body_entered(body: Node2D) -> void:
	if body is Player:
		on_enter_room(self)
		#body.enter_room(self)
	pass # Replace with function body.
	
func GenerateExitAndLink(to: MyRoom, direction: Utils.ORIENTATION):
	print("Generating link towards ", Utils.ORIENTATION.find_key(direction))
	var cells = wall_for_doors_layer.get_used_cells();
	var local_bounds = wall_for_doors_layer.get_used_rect();
	var size_pixel: Vector2i = wall_for_doors_layer.tile_set.tile_size;
	var possible_cells_array: Array[Vector2i]
	var replacement_data = DataManager.replacement_data;
	
	var neighbour_dir : Vector2i;
			
	if ((direction & Utils.ORIENTATION.NORTH) | (direction & Utils.ORIENTATION.SOUTH)) > 0:
		neighbour_dir = Vector2i(1, 0);
	elif ((direction & Utils.ORIENTATION.EAST) | (direction & Utils.ORIENTATION.WEST)) > 0:
		neighbour_dir = Vector2i(0, 1);
	
	for cell in cells:
		if not replacement_data.IsValidCell(direction, wall_for_doors_layer.get_cell_atlas_coords(cell)):
			#print("skipping cell with atlas coords of ", wall_for_doors_layer.get_cell_atlas_coords(cell), "  ||  direction=",  Utils.ORIENTATION.find_key(direction))
			continue;
			
		if ((direction & Utils.ORIENTATION.NORTH) | (direction & Utils.ORIENTATION.SOUTH)) > 0:
			if not replacement_data.IsValidCell(direction, wall_for_doors_layer.get_cell_atlas_coords(cell + neighbour_dir)):
				continue;
			if not replacement_data.IsValidCell(direction, wall_for_doors_layer.get_cell_atlas_coords(cell - neighbour_dir)):
				continue;
		elif ((direction & Utils.ORIENTATION.EAST) | (direction & Utils.ORIENTATION.WEST)) > 0:
			if not replacement_data.IsValidCell(direction, wall_for_doors_layer.get_cell_atlas_coords(cell + neighbour_dir)):
				continue;
			if not replacement_data.IsValidCell(direction, wall_for_doors_layer.get_cell_atlas_coords(cell - neighbour_dir)):
				continue;
			
		var cell_copy = Vector2i(cell.x, cell.y) - Vector2i(local_bounds.position.x, local_bounds.position.y)
		match (direction):
			Utils.ORIENTATION.NORTH:
				if (cell_copy.y > local_bounds.size.y/2): 
					continue
			Utils.ORIENTATION.SOUTH:
				if (cell_copy.y < local_bounds.size.y/2):
					continue
			Utils.ORIENTATION.EAST:
				if (cell_copy.x < local_bounds.size.x/2):
					continue
			Utils.ORIENTATION.WEST:
				if (cell_copy.x > local_bounds.size.x/2):
					continue
		#print("pushing cell with atlas coords of ", wall_for_doors_layer.get_cell_atlas_coords(cell), "  ||  direction=",  Utils.ORIENTATION.find_key(direction))
		possible_cells_array.push_back(cell)
		pass
	
	if possible_cells_array.is_empty():
		printerr("Oh no! no walls to remove for some reason")
		return
	var cell_pos: Vector2i = possible_cells_array.pick_random();
	wall_for_doors_layer.set_cell(cell_pos + neighbour_dir)
	wall_for_doors_layer.set_cell(cell_pos - neighbour_dir)
	var replacement_wall_type = replacement_data.GetReplacementType(direction, wall_for_doors_layer.get_cell_atlas_coords(cell_pos));
	wall_for_doors_layer.set_cell(cell_pos)
	wall_for_doors_layer.set_cell(cell_pos, 8, Vector2i(0, 0), replacement_wall_type)
	wall_for_doors_layer.update_internals();
	var door_pos = wall_for_doors_layer.to_global(wall_for_doors_layer.map_to_local(cell_pos)) - Vector2(size_pixel.x, size_pixel.y)/2
	
	for child in wall_for_doors_layer.get_children():
		if child is Teleporter:
			var fixed_child_pos = child.global_position - Vector2(size_pixel.x, size_pixel.y)/2;
			if fixed_child_pos == door_pos:
				child.SetDirection(direction);
				if to.room_type == RoomType.BOSS:
					child.EnableBossIndicator();
				teleporters.push_back(child);
				
func HasTpInDir(dir: Utils.ORIENTATION) -> bool:
	for tp in teleporters:
		if tp.direction == dir:
			return true;
	return false;
	
func GetFreeDirections() -> Array[Utils.ORIENTATION]:
	var tp_dirs: int = 0;
	for tp in teleporters:
		tp_dirs |= tp.direction;
	
	return Utils.GetOrientations(room_openings ^ tp_dirs)
