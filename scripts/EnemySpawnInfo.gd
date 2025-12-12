class_name EnemySpawnInfo 
extends Resource

@export var dico_of_wave_info: Dictionary[TypeOfEnnemies, int]

enum TypeOfEnnemies {
	DEFAULT,
	FLY,
	LARVA,
	LUTIN,
	MORPH
}
