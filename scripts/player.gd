class_name Player extends CharacterBase

static var Instance : Player

@onready var sound_manager: SoundManager = DataManager.sound_manager

@export_group("Input")
@export_range (0.0, 1.0) var controller_dead_zone : float = 0.3

@export_group("Movement")
@export var rollMovement : MovementParameters

@onready var pivotRotation : Node2D = $ShootPivot
@onready var shoot: Sprite2D = $ShootPivot/Shoot
@onready var sprite_pivot: Node2D = $SpritePivot

# Animations
@onready var bob_anim: AnimatedSprite2D = $SpritePivot/BobAnim
@onready var gun_sprite: Sprite2D
@onready var gun_point: Node2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer

# Gun Feature
@export var Gun : PackedScene
var current_gun : ItemPref
@export_group("Ammo")
@export var current_ammo : int = 10
@export var max_ammo : int =10

#Timer 
@onready var timer: Timer = $Timer

# Collectible
var key_count : int
var list_of_interactible : Array[Area2D]
@export var dict_of_blueprint : Dictionary = {}
var array_of_completed_blueprint : Array = []

#Direction
var _lastDirection : Vector2

#RightStickLastDir
var _rightStickLastDirection : Vector2
var _leftStickLastDirection : Vector2

@export_group("Ui")
var ui_manager : UIManager:
	get: return DataManager.current_ui_manager;	
		

func _init() -> void:
	Instance = self


func _ready() -> void:
	setup_gun(Gun)
	_set_state(STATE.IDLE)
	var list_of_blueprint := Utils.get_all_tres_in_folder("res://resources/ItemData/Blueprint/")
	for b in list_of_blueprint:
		dict_of_blueprint[(load(b)).blueprintName] = (load(b)).blueprint_value_needed
	_on_life_changed(0)
	_on_max_life_changed(0)
	
	
func _process(delta: float) -> void:
	super(delta)
	_update_inputs()

func _amo_behaviour() -> void:
	pass

#Base setup for gun, use once
func setup_gun(newGun : PackedScene) -> void:
	var gun = Gun.instantiate()
	sprite_pivot.add_child(gun)
	gun_sprite = sprite_pivot.get_child(1)
	gun_point = gun_sprite.get_child(0)
	attack_spawn_point = gun_point
	ui_manager._set_weapon(gun_sprite.texture, current_ammo, max_ammo)
	pass
	
#Change the current gun
func change_gun(newGun : ItemPref) -> void:
	current_gun = newGun
	gun_sprite.texture = current_gun.itemTexture
	attack_cooldown = current_gun.gunCooldown
	if current_gun.bulletPrefab != null:
		BULLET = current_gun.bulletPrefab
	_on_bullet_maxamo()
	pass

#Decrement One on the counter for blueprint completion
func add_blueprint_value(blueprint_name : String) -> void:
	if dict_of_blueprint.has(blueprint_name) == null:
		print("Cannot find blueprint")
		return
	dict_of_blueprint[blueprint_name] -= 1
	if dict_of_blueprint[blueprint_name] <= 0:
		validateblueprint(blueprint_name)
	pass
	
#Use this to ADD a weapon in the spawning loop
func validateblueprint(blueprint_name : String) -> void:
	array_of_completed_blueprint.append(blueprint_name)
	pass

func enter_room(room : MyRoom) -> void:
	print("Entering room at ", room.room_pos)
	var previous = _room
	_room = room
	_room.on_enter_room(previous)
	
func _update_inputs() -> void:
	if(_state == STATE.ROLLING):
		_direction = _lastDirection
		return
	elif(_state == STATE.TELEPORTING):
		_direction = Vector2.ZERO;
		return
	elif _can_move():
		_direction = Vector2(Input.get_axis("Left", "Right"), Input.get_axis("Up", "Down"))
		if _direction.length() < controller_dead_zone:
			_direction = Vector2.ZERO
			#AnimIdle
			bob_anim.play("Idle")
		else:
			_leftStickLastDirection = _direction.normalized()
			#AnimWalk
			bob_anim.play("Walk")
		if Input.is_action_pressed("Attack"):
			_attack()
		if Input.is_action_pressed("Roll"):
			_roll()
		if Input.is_action_just_pressed("Interact"):
			_interact()
	else:
		_direction = Vector2.ZERO
	var _rightStickDirection : Vector2= Vector2(Input.get_axis("RPLeft", "RPRight"), Input.get_axis("RPUp", "RPDown"))
	if _rightStickDirection.length() < controller_dead_zone:
		pivotRotation.rotation = _compute_orientation_angle(_leftStickLastDirection)
	else:
		_leftStickLastDirection = _rightStickDirection.normalized()
		pivotRotation.rotation = _compute_orientation_angle(_leftStickLastDirection)
		
	bob_anim.flip_h = _leftStickLastDirection.x < 0
	gun_sprite.flip_v = _leftStickLastDirection.x < 0
	if _leftStickLastDirection.x < 0:
		gun_sprite.position.x = -abs(gun_sprite.position.x)
	else:
		gun_sprite.position.x = abs(gun_sprite.position.x)
	gun_sprite.look_at(shoot.global_position)
	
func _interact() -> void:
	if !list_of_interactible.is_empty():
		(list_of_interactible[0] as Interactible).interact()
	pass
	
func _set_state(state : STATE) -> void:
	super(state)
	match _state:
		STATE.STUNNED:
			_current_movement = stunned_movemement
		STATE.DEAD:
			_end_blink()
			_set_color(dead_color)
			bob_anim.play("Dead")
		STATE.ROLLING:
			_current_movement = rollMovement
		_:
			_current_movement = default_movement

	if !_can_move():
		_direction = Vector2.ZERO


func _update_state(_delta : float) -> void:
	match _state:
		STATE.ATTACKING:
			current_ammo -= 1				
			_spawn_attack_scene()
			_set_state(STATE.IDLE)
			_on_bullet_shoot(0)
			if current_ammo == 0:
				current_ammo = max_ammo
				_reload()

func _reload():
	#TODO
	pass


func _roll() -> void:
	var anim : Animation = animation_player.get_animation("Roll")
	timer.wait_time = anim.length / 2
	timer.start()
	_set_state(STATE.ROLLING)
	_lastDirection = _leftStickLastDirection
	anim.track_set_key_value(0, 1, deg_to_rad(-360) if bob_anim.flip_h else deg_to_rad(360))
	animation_player.play("Roll")
	sound_manager._random_sound(sound_manager.roll_sounds)

func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	bob_anim.play("Idle")


func _on_animation_player_animation_started(anim_name: StringName) -> void:
	bob_anim.play("Roll")


func _on_timer_timeout() -> void:
	_set_state(STATE.IDLE)

#For Interactible
func _on_area_2d_area_entered(area: Area2D) -> void:
	list_of_interactible.append(area)
	if area is Interactible:
		(area as Interactible).visual_on()
	pass # Replace with function body.

#For Interactible
func _on_area_2d_area_exited(area: Area2D) -> void:
	if list_of_interactible.has(area):
		list_of_interactible.erase(area)
		if area is Interactible:
			(area as Interactible).visual_off()
	pass # Replace with function body.

#Ui Manager
func _ui_setup():
	ui_manager._set_player_health(life)
	ui_manager._set_player_max_health(max_life)
	ui_manager._set_player_coin(coin)

func _on_life_changed(current_life: int) -> void:
	ui_manager._set_player_health(life)

func _on_max_life_changed(current_max_life: int) -> void:
	ui_manager._set_player_max_health(max_life)

func _on_coin_changed(current_coin: int) -> void:
	ui_manager._set_player_coin(current_coin)
	
func _on_bullet_shoot(_ammo : int):
	ui_manager._set_ammo(current_ammo)
	
func _on_bullet_maxamo() -> void:
	ui_manager._set_max_ammo(max_ammo)
	
