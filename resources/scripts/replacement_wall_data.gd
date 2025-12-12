class_name ReplacementWallData extends Resource

enum WallType {BARRIER = 1, WIRE_MESH = 2}

@export var replacementDic: Dictionary[Vector2i, WallType]

func ContainsAtlasReplacement(atls_pos: Vector2i):
	return replacementDic.has(atls_pos);
	
func GetReplacementType(atls_pos: Vector2i) -> WallType:
	return replacementDic[atls_pos]
