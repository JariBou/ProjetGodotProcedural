class_name WallReplacementData extends Resource

@export var dictionnary: Dictionary[Utils.ORIENTATION, ReplacementWallData]


func IsValidCell(direction: Utils.ORIENTATION, cell_atlas: Vector2i) -> bool:
	if not dictionnary.has(direction):
		return false;
	var data = dictionnary[direction];
	return data.ContainsAtlasReplacement(cell_atlas);
	
func GetReplacementType(direction: Utils.ORIENTATION, atls_pos: Vector2i) -> ReplacementWallData.WallType:
	var data = dictionnary[direction];
	return data.GetReplacementType(atls_pos);
