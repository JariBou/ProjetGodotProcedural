@tool
extends Label

@export var title_label : LabelSettings:
	set(new_label_setting):
		title_label = new_label_setting
		
@export var subtitle_label : LabelSettings:
	set(new_label_setting):
		subtitle_label = new_label_setting
		
@export var default_label : LabelSettings:
	set(new_label_setting):
		default_label = new_label_setting
		
@export var button_label : LabelSettings:
	set(new_label_setting):
		button_label = new_label_setting
		
enum Text_Style {TITLE, SUBTITLE, DEFAULT, BUTTON}
@export var style : Text_Style:
	set(new_style):
		style = new_style
		_update_label_setting()
		
@export var font : Font:
	set(new_font):
		font = new_font
		_update_label_setting()
		get_label_settings().set_font(font)

func _update_label_setting():
	var new_setting : LabelSettings
	match int(style):
		0:
			new_setting = title_label
		1:
			new_setting = subtitle_label
		2:
			new_setting = default_label
		3:
			new_setting = button_label
	set_label_settings(new_setting)
