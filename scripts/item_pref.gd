class_name ItemPref extends Resource


@export var itemName : String
@export var itemTexture : Texture2D
@export var itemPrefab : PackedScene
@export var itemType : item_type
@export var gunCooldown : float
@export var bulletPrefab : PackedScene

enum item_type {
	GUN
}
	
