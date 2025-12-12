extends CanvasLayer

class_name UIManager

# UI elements references
@export var player_box : Control
@export var dialog_box : Control
@onready var world_box : Control = $WorldBox
@export var weapon_box : Control

func _ready() -> void:
	DataManager.current_ui_manager = self;
	pass
	
func _exit_tree() -> void:
	DataManager.current_ui_manager = null;
	pass
	
# Player box variables

func _set_player_health(value):
	player_box.player_health = value
	
func _set_player_max_health(value):
	player_box.player_max_health = value
	
func _set_player_armor(value):
	player_box.player_armor = value
	
func _set_player_max_armor(value):
	player_box.player_max_armor = value

func _set_player_coin(value):
	player_box.player_coin = value
	
# Map box function

# Weapon box function

func _set_weapon(_texture : Texture2D, _ammo : int, _max_ammo : int):
	weapon_box._set_weapon_texture(_texture)
	weapon_box.ammo = _ammo
	weapon_box.max_ammo = _max_ammo
	
func _set_ammo(_ammo : int):
	weapon_box.ammo = _ammo
	
func _set_max_ammo(_max_ammo : int):
	weapon_box.max_ammo = _max_ammo

# Dialog box function

func _set_dialog_sprite(sprite : Texture2D):
	dialog_box._set_sprite(sprite)
	
func _set_dialog_text(text: String):
	dialog_box._set_text(text)
	
func _set_dialog(sprite : Texture2D, text : String):
	_set_dialog_sprite(sprite)
	_set_dialog_text(text)

func _show_dialog():
	dialog_box.set_visible(true)
	
func _hide_dialog():
	dialog_box.set_visible(false)
# General func

func _set_transparency(box : Control, f : float):
	box.set_modulate(Color(1,1,1,f))
