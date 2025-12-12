extends Control

@export var my_progress_bar : TextureProgressBar
@export var my_label : Label

var _bar_value : int
var _bar_max_value : int

var bar_value : int:
	set(value):
		_bar_value = value
		my_progress_bar.set_value(_bar_value)
		my_label.set_text( "%s / %s" %  [_bar_value, _bar_max_value])
		
var bar_max_value : int:
	set(max_value):
		_bar_max_value = max_value
		my_progress_bar.set_max(_bar_max_value)
		my_label.set_text( "%s / %s" %  [_bar_value, _bar_max_value])
