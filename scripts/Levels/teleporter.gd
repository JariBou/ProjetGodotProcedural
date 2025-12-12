class_name Teleporter extends Area2D

@export var target_teleporter: Teleporter
@export var owner_room: MyRoom;
var enabled: bool = true;
var locked: bool = false;
@export var can_be_locked: bool = true;
@export var is_instant: bool = false;
@export var direction: Utils.ORIENTATION;
@export var paths: Dictionary[Utils.ORIENTATION, TileMapLayer]
@onready var closed: TileMapLayer = $DisabledSignLayer
@onready var teleportation_detection: CollisionShape2D = $CollisionShape2D
@export var boss_indicator: Sprite2D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if boss_indicator != null:
		boss_indicator.visible = false;
	if not paths.is_empty():
		DisableDirection(Utils.ORIENTATION.NORTH)
		DisableDirection(Utils.ORIENTATION.SOUTH)
		DisableDirection(Utils.ORIENTATION.EAST)
		DisableDirection(Utils.ORIENTATION.WEST)
	if owner_room != null:
		owner_room.teleporters.push_back(self);
	SetDirection(direction);
	Enable();
	pass # Replace with function body.
	
func EnableDirection(dir : Utils.ORIENTATION):
	if direction == Utils.ORIENTATION.NONE:
		DisableAll();
		return
	elif not paths.has(dir):
		return
	paths[dir].process_mode = Node.PROCESS_MODE_INHERIT
	paths[dir].enabled = true
	paths[dir].visible = true
	
func DisableDirection(dir : Utils.ORIENTATION):
	if (dir == Utils.ORIENTATION.NONE) || (!paths.has(dir)):
		return
	paths[dir].process_mode = Node.PROCESS_MODE_DISABLED
	paths[dir].enabled = false
	paths[dir].visible = false
	
func DisableAll():
	DisableDirection(Utils.ORIENTATION.NORTH)
	DisableDirection(Utils.ORIENTATION.SOUTH)
	DisableDirection(Utils.ORIENTATION.EAST)
	DisableDirection(Utils.ORIENTATION.WEST)

func SetDirection(newDirection: Utils.ORIENTATION):
	direction = newDirection
	if direction != Utils.ORIENTATION.NONE:
		var dir = Utils.OrientationToDir(direction);
		# 1/2 tile further back
		teleportation_detection.position += Vector2(dir.x, -dir.y) * 8;
	EnableDirection(direction);
	
func EnableBossIndicator():
	if boss_indicator == null:
		return
	boss_indicator.visible = true;
	if direction != Utils.ORIENTATION.NONE:
		var dir = Utils.OrientationToDir(direction);
		# 1/2 tile further back
		boss_indicator.position += Vector2(dir.x, -dir.y) * 8;
	
	
func GetTpPos() -> Vector2:
	var pos = global_position;
	var dir = Utils.OrientationToDir(Utils.OppositeOrientation(direction));
	
	# 1 tile further
	return pos + Vector2(dir.x, -dir.y) * 16;

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	
func Lock():
	if not can_be_locked:
		return;
	locked = true;
	UpdateState();
	
func Unlock():
	locked = false;
	UpdateState();
	
func Enable():
	enabled = true;
	UpdateState();
	
func Disable():
	enabled = false;
	UpdateState();
	
func UpdateState():
	var state: bool = (not enabled) or (locked);
	closed.visible = state;
	closed.collision_enabled = state;
	closed.process_mode = Node.PROCESS_MODE_INHERIT if state else Node.PROCESS_MODE_DISABLED;

func DoTeleport(target: Node2D):
	#target_teleporter.enabled = false
	target_teleporter.Disable();
	#Player.Instance.DisableInputs();
	Player.Instance._set_state(CharacterBase.STATE.TELEPORTING);
	if not is_instant:
		await (Fader as FadeManager).FadeOut(1.0);
	target.global_position = target_teleporter.GetTpPos();
	if is_instant:
		await get_tree().create_timer(.2).timeout 
	#Player.Instance.EnableInputs();
	if not is_instant:
		(Fader as FadeManager).FadeIn(1.0);
	Player.Instance._set_state(CharacterBase.STATE.IDLE);
	
	await get_tree().create_timer(.75).timeout
	target_teleporter.Enable();
	#target_teleporter.enabled = true;
	pass

func _on_body_entered(body: Node2D) -> void:
	if body is not Player or not enabled or locked or body._state == CharacterBase.STATE.DEAD:
		return;
	print("Entered")
	DoTeleport(body);
	pass # Replace with function body.
