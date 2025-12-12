extends Control

@export var my_label : Label

var _counter : int

var counter : int:
	set(value):
		_counter = value
		my_label.set_text(str(_counter))
