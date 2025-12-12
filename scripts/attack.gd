class_name Attack extends Node2D

@export var damages : int = 1
@export var has_infinite_lifetime : bool
@export var knockback_speed : float = 3.0
@export var knockback_duration : float = 0.5
@export var speed: int = 600

var attack_owner : Node2D

func _process(delta: float) -> void:
	if has_infinite_lifetime:
		return
	position += transform.x * speed * delta

func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	queue_free()


func _on_rigid_body_2d_body_entered(body: Node2D) -> void:
	if body == attack_owner:
		return
	if body is Enemy && attack_owner is Enemy:
		return
	if body is CharacterBase:
		body.apply_hit(self)
		if body is Player:
			Player.Instance._on_life_changed(10)
		queue_free()
	if body is not Player:
		queue_free()
