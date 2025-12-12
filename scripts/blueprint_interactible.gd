class_name BlueprintInteractable extends Node2D

@export var blueprint_pref : BlueprintPref
@onready var interactible: Interactible = $Area2D

func _ready() -> void:
	interactible.callback = InteractWithBlueprint

func InteractWithBlueprint() -> void:
	Player.Instance.add_blueprint_value(blueprint_pref.blueprintName)
	print("Blueprint Aquired")
	pass
