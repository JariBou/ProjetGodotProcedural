extends Node

class_name QuestManager

var quest_generation_rules : Dictionary = _load_rules("res://json/GénérationDeQuête.json")
var boss_names_rules : Dictionary = _load_rules("res://json/GénérationNomsBoss.json")
var quest_in_progress_rules : Dictionary = _load_rules("res://json/quêtes en cours.json")
var quest_finished_rules : Dictionary = _load_rules("res://json/GénérationFinDeQuête.json")

@onready var quest_box : QuestBox:
	get : return DataManager.current_ui_manager.world_box.quest_box;

func _ready() -> void:
	pass
@onready var sound_manager: SoundManager:
	get : return DataManager.sound_manager
var quest_list : Array[Quest]

func _load_rules(path: String) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	var text: String = file.get_as_text()

	var data: Dictionary = JSON.parse_string(text)
	if data == null:
		push_error("⚠️ JSON invalide dans : " + path)
		return {}
	return data
	
func _generate_rules(rules : Dictionary) -> Dictionary:
	var grammar = Tracery.Grammar02.new(rules)
	var result = grammar.flatten("#origin#")
	return result

func _generate_quest() -> Quest:
	var result = _generate_rules(quest_generation_rules)
	var quest := Quest.new()
	quest.rules = result["sentence"]
	quest.hashtags = result["hashtags"]
	quest.hashtags_result = result["hashtags_result"]
	print(quest.hashtags)
	if quest.hashtags.has("Rank"):
		quest.type = Quest.Type.BOSS
	elif quest.hashtags.has("name"):
		quest.type = Quest.Type.KILL
	else:
		quest.type = Quest.Type.SEARCH
	_quest_type(quest)
	return quest
	
func _add_quest(quest : Quest) -> Quest:
	quest_list.push_back(quest)
	quest_box._add_quest(quest)
	return quest
	
func _check_quest(_name :String, _type: Quest.Type):
	for _quest : Quest in quest_list:
		if (not _quest.is_completed):
			match _type:
				Quest.Type.KILL:
					if _name == _quest.hashtags_result["name"]:
						_actualize_quest(_quest)
				Quest.Type.BOSS:
					if _name == _quest.hashtags_result["name"]:
						_actualize_quest(_quest)
				Quest.Type.SEARCH:
					if _name == _quest.hashtags_result["objet"]:
						_actualize_quest(_quest)
	pass
	
func _actualize_quest(_quest: Quest):
	_quest.step += 1
	if _quest.step >= _quest.total_step:
		_quest.is_completed = true
		sound_manager._random_sound(sound_manager.coin_sounds)
	
func _remove_all_completed_quest() -> int:
	var _reward:int = 0
	for _quest : Quest in quest_list:
		if _quest.is_completed:
			_remove_quest(_quest)
			_reward += 1
	return _reward
	
func _remove_quest(_quest : Quest):
		quest_list.erase(_quest)
		quest_box._remove_quest(_quest)
		pass
	
func _quest_type(quest : Quest):
	match quest.type:
		Quest.Type.BOSS:
			var boss_name = quest.hashtags_result["name"]
			quest.texture = _get_texture(boss_name)
			quest.boss_name = _generate_rules(boss_names_rules)["sentence"]
			pass
		Quest.Type.KILL:
			quest.total_step = quest.hashtags_result["nombre ennemi"]
			var enemy_name = quest.hashtags_result["name"]
			quest.texture = _get_texture(enemy_name)
			pass
		Quest.Type.SEARCH:
			quest.total_step = quest.hashtags_result["nombre objet"]
			var objet_name = quest.hashtags_result["objet"]
			quest.texture = _get_texture(objet_name)
			pass
	pass

func _get_texture(_name: String) -> Texture2D:
	var path = "res://sprites/quest_manager/%s.png" % _name.to_lower()
	if ResourceLoader.exists(path):
		return load(path)
	return null

func _split_sentence(sentence : String) -> Array:
	return sentence.split(" ", false)
