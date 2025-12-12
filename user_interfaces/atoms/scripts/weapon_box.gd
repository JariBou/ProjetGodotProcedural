extends Control

@export var weapon_texture : TextureRect
@export var ammo_text : Label

var _ammo : int
var _max_ammo : int

var ammo : int:
	set(value):
		_ammo = value
		ammo_text.set_text( "%s / %s" %  [_ammo, _max_ammo])
		
var max_ammo : int:
	set(value):
		_max_ammo = value
		ammo_text.set_text( "%s / %s" %  [_ammo, _max_ammo])

func _set_weapon_texture(tex : Texture2D):
	weapon_texture.set_texture(tex)
