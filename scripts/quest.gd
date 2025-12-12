extends Node

class_name Quest

var rules : String
var hashtags : Array
var hashtags_result : Dictionary
enum Type {KILL, BOSS, SEARCH}
var type : Type

var quest_slot : QuestSlot

var is_completed : bool = false :
	set(value):
		is_completed = value
		if quest_slot != null:
			quest_slot._check_complete(is_completed)
		
var texture : Texture2D : 
	set(value):
		texture = value
		if quest_slot != null:
			quest_slot._set_goal_sprite(texture)
		
var step : int = 0 :
	set(value):
		step = value
		if quest_slot != null:
			quest_slot._set_goal_text(step, total_step)
		
var total_step : int = 1 :
	set(value):
		total_step = value
		if quest_slot != null:
			quest_slot._set_goal_text(step, total_step)

var boss_name : String :
	set(value):
		boss_name = value
