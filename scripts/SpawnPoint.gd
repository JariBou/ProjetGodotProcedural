class_name SpawnPoint extends Sprite2D

@export var default_sprite = preload("res://sprites/tiles/weapons_tiles/weapon_tile (21).png")
var parent_spawner : Spawner
var spawning: bool = false;


var list_of_enemies_to_spawn : Array[PackedScene]

func _init():
	self.texture = default_sprite;
	SetFadeValue(0);

func Spawn():
	if parent_spawner == null or spawning:
		return
	spawning = true;
	for enemy in list_of_enemies_to_spawn:
		await FadeIn(1)
		var ennemy: Enemy = enemy.instantiate() as Enemy
		ennemy.death_callback = parent_spawner.enemy_dead
		#ennemy.global_position = self.global_position
		ennemy.position = Vector2.ZERO
		add_child(ennemy)
		await FadeOut(0.5)
		
		pass
	spawning = false;
	list_of_enemies_to_spawn = [];
	pass
	
func FadeOut(duration: float):
	var timer: float = 0;
	var t: float = self_modulate.a;
	var rate: float = 1.0/30.0;
	
	while timer <= duration && t > 0:
		t = max(t-rate / duration, 0);
		timer += rate;
		SetFadeValue(t);
		await get_tree().create_timer(rate).timeout
	SetFadeValue(0);
	
func FadeIn(duration: float):
	var timer: float = 0;
	var t: float = self_modulate.a;
	var rate: float = 1.0/30.0;
	
	while timer <= duration && t < 1:
		t = min(t+rate / duration, 1);
		timer += rate;
		SetFadeValue(t);
		await get_tree().create_timer(rate).timeout
	SetFadeValue(1);

func SetFadeValue(v: float):
	self_modulate.a = v;
	pass
