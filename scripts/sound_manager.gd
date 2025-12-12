extends AudioStreamPlayer

class_name SoundManager

@onready var hub_sound: AudioStream = preload("res://sounds/Musique/Hub.ogg")

@onready var orange_biome_sound: AudioStream = preload("res://sounds/Musique/biome orange 1.ogg")

@onready var green_biome_sound: Array[AudioStream] = [
	preload("res://sounds/Musique/biome vert 1.ogg"),
	preload("res://sounds/Musique/biome vert 2.ogg")
]

@onready var violet_biome_sound: Array[AudioStream] = [
	preload("res://sounds/Musique/biome violet 1.ogg"),
	preload("res://sounds/Musique/biome violet 2.ogg"),
	preload("res://sounds/Musique/biome violet 3.ogg"),
]

@onready var before_boss_sound: Array[AudioStream] = [
	preload("res://sounds/Musique/Avant-boss 1.ogg"),
	preload("res://sounds/Musique/Avant-boss 2.ogg")
]

@onready var boss_sound: Array[AudioStream] = [
	preload("res://sounds/Musique/boss 1.ogg"),
	preload("res://sounds/Musique/boss 2.ogg"),
	preload("res://sounds/Musique/boss 3.ogg"),
	preload("res://sounds/Musique/boss 4.ogg"),
	preload("res://sounds/Musique/boss 5.ogg"),
	preload("res://sounds/Musique/boss 6.ogg"),
]

@onready var coin_sounds: Array[AudioStream] = [
	preload("res://sounds/coin-a.ogg"),
	preload("res://sounds/coin-b.ogg"),
	preload("res://sounds/coin-c.ogg"),
	preload("res://sounds/coin-d.ogg"),
]

@onready var explosion_sound: Array[AudioStream] = [
	preload("res://sounds/explosion-a.ogg"),
	preload("res://sounds/explosion-b.ogg"),
	preload("res://sounds/explosion-c.ogg")
]

@onready var hurt_sounds: Array[AudioStream] = [
	preload("res://sounds/hurt-a.ogg"),
	preload("res://sounds/hurt-b.ogg"),
	preload("res://sounds/hurt-c.ogg"),
	preload("res://sounds/hurt-d.ogg"),
	preload("res://sounds/hurt-e.ogg")
]

@onready var roll_sounds:Array[AudioStream] = [
	preload("res://sounds/jump-a.ogg"),
	preload("res://sounds/jump-b.ogg"),
	preload("res://sounds/jump-c.ogg"),
	preload("res://sounds/jump-d.ogg"),
	preload("res://sounds/jump-e.ogg"),
	preload("res://sounds/jump-f.ogg")
]

@onready var lose_sounds:Array[AudioStream] = [
	preload("res://sounds/lose-a.ogg"),
	preload("res://sounds/lose-b.ogg"),
	preload("res://sounds/lose-c.ogg"),
	preload("res://sounds/lose-d.ogg"),
]

@onready var move_sounds:Array[AudioStream] = [
	preload("res://sounds/move-a.ogg"),
	preload("res://sounds/move-b.ogg"),
	preload("res://sounds/move-c.ogg"),
	preload("res://sounds/move-d.ogg"),
]

@onready var select_sound: AudioStream = preload("res://sounds/select-a.ogg")

@onready var shoot_sounds:Array[AudioStream] = [
	preload("res://sounds/shoot-a.ogg"),
	preload("res://sounds/shoot-b.ogg"),
	preload("res://sounds/shoot-c.ogg"),
	preload("res://sounds/shoot-d.ogg"),
	preload("res://sounds/shoot-e.ogg"),
	preload("res://sounds/shoot-f.ogg"),
	preload("res://sounds/shoot-g.ogg"),
	preload("res://sounds/shoot-h.ogg"),
]

func _play_sound(_sound : AudioStream):
	var _stream = AudioStreamPlayer.new()
	add_child(_stream)
	_stream.set_stream(_sound)
	_stream.play()
	
	_stream.finished.connect(func(): _stream.queue_free())

func _play_sound_at_position(_sound: AudioStream, _position: Vector2):
	var _stream = AudioStreamPlayer2D.new()
	add_child(_stream)
	_stream.set_stream(_sound)
	_stream.set_position(_position)
	_stream.play()
	
	_stream.finished.connect(func(): _stream.queue_free())

func _random_sound(_sound_list: Array[AudioStream]):
	_play_sound(_sound_list.pick_random())

func _random_sound_at_position(_sound_list: Array[AudioStream], _position: Vector2):
	_play_sound_at_position(_sound_list.pick_random(), _position)

func _play_music(_sound: AudioStream):
	set_stream(_sound)
	play()
