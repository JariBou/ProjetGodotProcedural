class_name GunItem extends Node2D

@export var item_pref : ItemPref
@onready var interactible: Interactible = $Area2D

func _ready() -> void:
	interactible.callback = InteractWithGun

func InteractWithGun() -> void:
	Player.Instance.change_gun(item_pref)
	print("Gun Equiped")
	queue_free()
	pass
