extends Control

class_name QuestBox

@export var v_flow : VFlowContainer

var slots_list : Array[QuestSlot]

func _ready() -> void:
	for child in v_flow.get_children():
		slots_list.append(child)

func _add_quest(_quest : Quest):
	for _slot in slots_list:
		if not _slot.is_taken:
			_quest.quest_slot = _slot
			_slot.is_taken = true
			_slot.set_visible(true)
			_slot._set_quest(_quest.Type.keys()[_quest.type], _quest.texture, _quest.step, _quest.total_step)
			break

func _remove_quest(_quest : Quest):
	_quest.quest_slot._set_visible = false
	_quest.quest_slot.is_taken = false
