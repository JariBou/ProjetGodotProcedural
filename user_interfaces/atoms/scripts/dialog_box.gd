extends Control

@export var my_text : Label
@export var my_sprite : TextureRect

func _set_text(text : String):
	my_text.set_text(text)

func _set_sprite(tex : Texture2D):
	my_sprite.set_texture(tex)
