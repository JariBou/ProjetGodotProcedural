@tool
extends Button

@export var ta : Label

@onready var c : ColorRect = $ColorRect

@export var button_text : String:
	set(new_text):
		button_text = new_text
		if ta != null:
			ta.set_text(button_text)
