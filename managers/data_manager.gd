extends Node

@export var replacement_data: WallReplacementData = preload("res://resources/Replacements/base_replacement.tres");
@export var current_ui_manager: UIManager;
@export var quest_manager: QuestManager = QuestManager.new();
@export var chest_influence_data : ChestInfluenceData = preload("res://resources/chest_main_influence_data.tres")
@export var sound_manager: SoundManager = SoundManager.new()

func _ready() -> void:
	if chest_influence_data == null:
		push_error("No Chest Influence")
	
@export var number_of_relics_obtained : int = 0
@export var number_of_relics_needed : int = 1
@export var is_rituel_done : bool = false

func _process(delta: float) -> void:
	if number_of_relics_obtained >= number_of_relics_needed:
		is_rituel_done = true
		get_tree().quit()
	pass
