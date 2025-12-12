extends CanvasLayer

@onready var button: Button = $Control/Button2
@onready var hub_scene: PackedScene = preload("res://resources/Levels/test_hub_scene.tscn")

var loading: bool = false;

func _ready():
	button.grab_focus();
	pass

func _on_button_2_button_down() -> void:
	if loading:
		return;
	loading = true; 
	await Fader.FadeOut(2);
	get_tree().change_scene_to_packed(hub_scene);
	await Fader.FadeIn(1.5);
	pass # Replace with function body.
