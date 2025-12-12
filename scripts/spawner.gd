class_name Spawner extends Node2D

@export var enemies_list : Array[PackedScene]
@export var spawn_points: Array[SpawnPoint]
@export var spawn_settings : SpawnData
var completed : bool = false

var current_wave_count : int = -1
var current_wave_ennemies_count : int = -1

var started: bool = false;
var spawning: bool = false;

var spawner_cleared: Callable

func _ready() -> void:
	var path = "res://scenes/prefb/Enemy/"
	var dir = DirAccess.open(path)
	if dir:
		dir.list_dir_begin()
		var file_name = dir.get_next()
		while file_name != "":
			if dir.current_is_dir():
				print("Found directory: " + file_name)
			else:
				if file_name.get_extension() == "tscn":
					var full_path = path.path_join(file_name)
					enemies_list.append(load(full_path))
			file_name = dir.get_next()
	else:
		print("An error occurred when trying to access the path.")
	
	if spawn_points.is_empty():
		for child in get_children():
			if child is SpawnPoint:
				#child.parent_spawner = self;
				spawn_points.push_back(child);
	for sp in spawn_points:
		sp.parent_spawner = self
	pass

func Delete():
	for child in get_children():
		child.queue_free();
	queue_free();

func StartSpawner():
	if started:
		return;
	started = true;
	NextWave();

func spawn_ennemies() -> void:
	spawning = true;
	var current_wave = spawn_settings.waves_of_enemies[current_wave_count].dico_of_wave_info
	var keys = current_wave.keys()
	current_wave_ennemies_count = 0
	for key in keys:
		current_wave_ennemies_count += current_wave[key]
	var enemies_to_spawn = current_wave_ennemies_count
	#Spawn All Enemies
	var current_key_counter : int = 0
	var current_key_enemy_counter : int = current_wave[keys[0]]
	while enemies_to_spawn > 0:
		#On circule entre les waypoints
		for pos in spawn_points:
			if enemies_to_spawn <= 0 or keys[current_key_counter] == null:
				enemies_to_spawn = -1
				break
			if current_key_enemy_counter <= 0:
				current_key_counter +=1
				current_key_enemy_counter = current_wave[keys[current_key_counter]]
			#Spawn Enemy with current key Type
			#CREATE LIST PER SPAWNPOINT
			pos.list_of_enemies_to_spawn.append(enemies_list[keys[current_key_counter]])
			#Enemies Gestion
			enemies_to_spawn -=1
			current_key_enemy_counter -= 1
	#Call spawn in each spawnpoint
	for pos in spawn_points:
		pos.Spawn()
	print("Ennemies Spawned")
	spawning = false;
			
func enemy_dead() -> void:
	current_wave_ennemies_count -= 1;
	print ("enemies still alive: ", current_wave_ennemies_count);
	if(current_wave_ennemies_count <= 0) and not spawning:
		NextWave()

func NextWave():
	current_wave_count += 1
	if current_wave_count >= spawn_settings.waves_of_enemies.size():
		OnSpawnerCleared()
	else:
		print("triggering_next_wave")
		spawn_ennemies()
	pass

func OnSpawnerCleared():
	print("Calling OnSpawnerCleared")
	spawner_cleared.call();
	pass
	
