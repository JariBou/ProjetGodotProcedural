class_name Enemy extends CharacterBase

static var all_enemies : Array[Enemy]

@export var attack_warm_up : float = 0.5
@export var attack_distance : float = 0.5

@onready var ennemy_anim: AnimatedSprite2D = $EnnemyAnim
@onready var gun_sprite: Sprite2D = $GunSprite
@onready var shoot_pivot: Node2D = $ShootPivot
@onready var col_shape: CollisionShape2D = $CollisionShape2D

@export var enemy_data : EnemyData

var _state_timer : float = 0.0

var death_callback : Callable

func _ready() -> void:
	ennemy_anim.scale.x = 0.648
	ennemy_anim.scale.y = 0.648
	(col_shape.shape as CircleShape2D).radius = 7.5
	all_enemies.push_back(self)
	max_life = enemy_data.enemy_max_life_point
	life = enemy_data.enemy_max_life_point
	gun_sprite.texture = enemy_data.gun.itemTexture
	_speed_multiplier = enemy_data.enemy_move_speed_mutiplier
	if enemy_data.gun.bulletPrefab != null:
		BULLET = enemy_data.gun.bulletPrefab
	for room in Room.all_rooms:
		if room.contains(global_position):
			_room = room
			break
	_set_state(STATE.IDLE)


func _process(delta: float) -> void:
	super(delta)
	update_AI()
	
func ennemy_death() -> void:
	if enemy_data.is_boss:
		DataManager.number_of_relics_obtained += 1
		Player.Instance.add_blueprint_value(enemy_data.blueprint_pref.blueprintName)

	if death_callback.is_null():
		return
	else:
		death_callback.call()
	pass


func _exit_tree() -> void:
	all_enemies.erase(self)

func update_AI() -> void:
	if _can_move() && Player.Instance._room == _room:
		var enemy_to_player = Player.Instance.global_position - global_position
		if enemy_to_player.length() < attack_distance:
			_attack()
		else:
			_direction = enemy_to_player.normalized()
			shoot_pivot.rotation = _compute_orientation_angle(_direction)
			gun_sprite.look_at(Player.Instance.global_position) #To Tweak
			ennemy_anim.flip_h = _direction.x < 0
			gun_sprite.flip_v = _direction.x < 0
			if _direction.x < 0:
				gun_sprite.position.x = -abs(gun_sprite.position.x)
			else:
				gun_sprite.position.x = abs(gun_sprite.position.x)
			ennemy_anim.play("Walk")
	else:
		_direction = Vector2.ZERO
		ennemy_anim.play("Idle")



func _set_state(state : STATE) -> void:
	super(state)
	_state_timer = 0.0

	match _state:
		STATE.STUNNED:
			_current_movement = stunned_movemement
		STATE.DEAD:
			ennemy_death()
			ennemy_anim.play("Dead")
			_end_blink()
			queue_free()
		_:
			_current_movement = default_movement


func _update_state(delta : float) -> void:
	_state_timer += delta
	match _state:
		STATE.ATTACKING:
			if _state_timer >= attack_warm_up:
				_spawn_attack_scene()
				_set_state(STATE.IDLE)
