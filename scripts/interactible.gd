class_name Interactible extends Area2D

var callback: Callable
var visual_callback_on: Callable
var visual_callback_off: Callable

func interact():
	if callback.is_null():
		return
	else:
		callback.call()
	pass
	
func visual_on():
	if visual_callback_on.is_null():
		return
	else:
		visual_callback_on.call()
	pass
	
func visual_off():
	if visual_callback_off.is_null():
		return
	else:
		visual_callback_off.call()
	pass
	
