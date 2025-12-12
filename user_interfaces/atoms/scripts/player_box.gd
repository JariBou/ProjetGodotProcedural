extends Control

@export var player_health_bar : Control
@export var player_armor_bar : Control
@export var coin_slot : Control

var _player_health : int
var _player_max_health : int
var _player_armor : int
var _player_max_armor : int
var _player_coin : int
	
var player_health : int:
	set(value):
		_player_health = value
		player_health_bar.bar_value = _player_health
		
var player_max_health : int:
	set(value):
		_player_max_health = value
		player_health_bar.bar_max_value = _player_max_health

var player_armor : int:
	set(value):
		_player_armor = value
		player_armor_bar.bar_value = _player_armor
		
var player_max_armor : int:
	set(value):
		_player_max_armor = value
		player_armor_bar.bar_max_value = _player_max_armor

var player_coin : int:
	set(value):
		_player_coin = value
		coin_slot.counter = _player_coin
