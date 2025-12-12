class_name NPC extends Sprite2D

@onready var interactable: Interactible = $Interactible

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	interactable.callback = OnInteract;
	pass # Replace with function body.

var quest_completed:int = 0

func OnInteract() -> void:
	print("interacting")
	var ui_manager: UIManager = DataManager.current_ui_manager;
	
	var quest_manager: QuestManager = DataManager.quest_manager;
	
	quest_completed += quest_manager._remove_all_completed_quest()
	
	if quest_manager.quest_list.size() < 4:
		var quest = quest_manager._add_quest(quest_manager._generate_quest())
	
		ui_manager._set_dialog(texture, quest.rules);
	else:
		ui_manager._set_dialog(texture, "You have too much quest");
		
	#if ui_manager.dialog_box.is_visible():
		#ui_manager._hide_dialog()
	#else:
		#ui_manager._show_dialog()
	#pass
