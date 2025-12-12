class_name RoomsData extends Resource

@export var regular_rooms: Array[RoomData] 
@export var start_rooms: Array[RoomData]
@export var boss_rooms: Array[RoomData]
@export var teleporter_rooms: Array[RoomData]
@export var bonus_rooms: Array[RoomData]


func GetRandomTeleporterRoomWithOrientation(orientation: Utils.ORIENTATION) -> RoomData:
	var array: Array[RoomData] = [];
	for data in teleporter_rooms:
		if (data.openings & orientation != 0):
			array.push_back(data)
	if array.size() == 0:
		return null;
	return array.pick_random()

func GetRandomBonusRoomWithOrientation(orientation: Utils.ORIENTATION) -> RoomData:
	var array: Array[RoomData] = [];
	for data in bonus_rooms:
		if (data.openings & orientation != 0):
			array.push_back(data)
	if array.size() == 0:
		return null;
	return array.pick_random()

func GetRandomBossRoomWithOrientation(orientation: Utils.ORIENTATION) -> RoomData:
	var array: Array[RoomData] = [];
	for data in boss_rooms:
		if (data.openings & orientation != 0):
			array.push_back(data)
	if array.size() == 0:
		return null;
	return array.pick_random()

func GetRandomRoomWithOrientation(orientation: Utils.ORIENTATION) -> RoomData:
	var array: Array[RoomData] = [];
	for data in regular_rooms:
		if (data.openings & orientation != 0):
			array.push_back(data)
	return array.pick_random()
	
func GetRandomStartRoom() -> RoomData:
	return start_rooms.pick_random();
