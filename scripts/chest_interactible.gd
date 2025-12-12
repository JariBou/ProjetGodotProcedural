class_name Chest_Interactible extends Node2D


@export var item_pref : ItemPref
@export var blueprint_pref : BlueprintPref
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

@onready var interactible: Interactible = $Area2D
@onready var gedagedi_gedageda_oh_i_ve_been_waiting_a_long_time_ago_ready_to_come_from_ready_togo_ready_to_come_from_coton_eye_joe: AnimationPlayer = $"GedagediGedagedaOhI'veBeenWaitingALongTimeAgoReadyToComeFromReadyTOGOReadyToComeFromCotonEyeJoe"

var is_blueprint_chest : bool = false #temp
var is_chest_open : bool = false

func _ready() -> void:
	interactible.callback = SpawnItem
	interactible.visual_callback_on = VisualOn
	interactible.visual_callback_off = VisualOff
	#TODO faire une fonction qui décide aléatoirement selon une ressource d'influence
	if randi_range(0,1) == 0:
		is_blueprint_chest = true
	var item_in_chest = SelectAndSetItem(1,1)
	if is_blueprint_chest:
		blueprint_pref = item_in_chest[0]
	else:
		item_pref = item_in_chest[0]
	
func SelectAndSetItem(dico_to_use,min_drops := 1, max_drops := 1):
	var items : Dictionary
	if is_blueprint_chest:
		items = DataManager.chest_influence_data.blueprint_percentage  # Dictionnaire
	else:
		items = DataManager.chest_influence_data.gun_percentage  # Dictionnaire
	var rolled: Array = []

	# --- 1. Jets indépendants ---
	for gun in items.keys():
		if randf() <= items[gun] / 100.0:
			rolled.append(gun)

	# --- 2. Limite max ---
	if rolled.size() > max_drops:
		rolled.shuffle()
		rolled = rolled.slice(0, max_drops)

	# --- 3. Minimum garanti ---
	if rolled.size() < min_drops:
		# On transforme le dictionnaire en liste de clés triées par chance décroissante
		var sorted_items := items.keys()
		sorted_items.sort_custom(
			func(a, b):
				return items[a] > items[b]   # ✔️ on compare les valeurs du dictionnaire
		)

		var i := 0
		while rolled.size() < min_drops and i < sorted_items.size():
			if not rolled.has(sorted_items[i]):
				rolled.append(sorted_items[i])
			i += 1

	return rolled

func VisualOn() -> void:
	if is_chest_open:
		VisualOff()
		return
	gedagedi_gedageda_oh_i_ve_been_waiting_a_long_time_ago_ready_to_come_from_ready_togo_ready_to_come_from_coton_eye_joe.play("Giggle")
	pass

func VisualOff() -> void:
	gedagedi_gedageda_oh_i_ve_been_waiting_a_long_time_ago_ready_to_come_from_ready_togo_ready_to_come_from_coton_eye_joe.animation_set_next("Giggle", "Idle")
	pass

func SpawnItem() -> void:
	if is_chest_open:
		return
	if is_blueprint_chest:
		return
	ChestInteraction()
	var gunItem = item_pref.itemPrefab.instantiate()
	self.add_child(gunItem)
	gunItem.global_position = self.global_position
	(gunItem.get_child(0) as Sprite2D).texture = item_pref.itemTexture
	(gunItem as GunItem).item_pref = item_pref
	pass
	
func ChestInteraction() -> void:
	is_chest_open = true
	animated_sprite_2d.play("Open")
	interactible.queue_free()
	pass
