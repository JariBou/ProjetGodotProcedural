@tool
extends NinePatchRect

@export var base_tex : Texture2D:
	set(new_base_tex):
		base_tex = new_base_tex
		_update_texture()

@export var step : int:
	set(new_step):
		step = new_step
		_update_texture()
		
@export var step_scale : int:
	set(new_step_scale):
		step_scale = new_step_scale
		_update_texture()
		
@export var y_axis : int:
	set(new_y):
		y_axis = new_y
		_update_texture()

enum Texture_Enum { YELLOW_CIRCLE, YELLOW_RECT, RED_RECT01, GREY_RECT, RED_RECT02, BLUE_RECT}
@export var texture_background : Texture_Enum:
	set(new_texture_background):
		texture_background = new_texture_background
		_update_texture()
		
enum Pivot_Enum { TOP_LEFT, CENTER}
@export var pivot : Pivot_Enum:
	set(new_pivot):
		pivot = new_pivot
		_update_texture()
		
func _update_texture():
	set_texture(base_tex)
	var region: int = int(texture_background)
	var tile_size = step * step_scale
	set_region_rect(Rect2(tile_size * region, tile_size * y_axis, tile_size, tile_size))
	
