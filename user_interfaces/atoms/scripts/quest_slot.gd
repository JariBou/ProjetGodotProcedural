extends Control

class_name QuestSlot

@export var quest_icon : TextureRect
@export var quest_label : Label
@export var goal_icon : TextureRect
@export var goal_label : Label

@export var quest_unfinished_tex : Texture2D = preload("res://sprites/tiles/interface_tiles/interface_tile (60).png")
@export var quest_finished_tex : Texture2D = preload("res://sprites/tiles/interface_tiles/interface_tile (61).png")

var id : int
var is_taken : bool = false

func _check_complete(complete : bool):
	if complete:
		_set_complete()
	else:
		_set_uncomplete()

func _set_complete():
	quest_icon.set_texture(quest_finished_tex)
	
func _set_uncomplete():
	quest_icon.set_texture(quest_unfinished_tex)
		
func _set_quest_text(_text : String):
	quest_label.set_text(_text)
		
func _set_goal_sprite(_sprite : Texture2D):
	goal_icon.set_texture(_sprite)
	
func _set_goal_text(_step : int, _total_step : int):
	goal_label.set_text( "%s / %s" %  [_step, _total_step])
	
func _set_quest(_q_text : String, _goal_sprite : Texture2D, _step : int, _total_step : int):
	_set_quest_text(_q_text)
	_set_goal_sprite(_goal_sprite)
	_set_goal_text(_step, _total_step)
