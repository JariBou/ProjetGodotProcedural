class_name RoomData extends Resource

@export var prefab: PackedScene;
@export_flags("NORTH", "EAST", "SOUTH", "WEST") var openings: int

func CreateAndSetup() -> MyRoom:
	var room_node = prefab.instantiate() as MyRoom;
	room_node.room_openings = openings;
	return room_node;
