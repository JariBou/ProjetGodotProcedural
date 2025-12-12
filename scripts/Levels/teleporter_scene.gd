class_name TeleporterScene extends Teleporter

@export var target_scene: PackedScene
@export var auto_fade_in: bool = true;

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Enable();
	pass # Replace with function body.
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	
func DoTeleport(target: Node2D):
	#target_teleporter.enabled = false
	
	Player.Instance._set_state(CharacterBase.STATE.TELEPORTING);
	await (Fader as FadeManager).FadeOut(1.0);
	get_tree().change_scene_to_packed(target_scene);
	#Player.Instance.EnableInputs();
	if (auto_fade_in):
		await (Fader as FadeManager).FadeIn(2.0);
		Player.Instance._set_state(CharacterBase.STATE.IDLE);
	#target_teleporter.enabled = true;
	pass
