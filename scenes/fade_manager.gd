class_name FadeManager extends Node

enum FadeState {IDLE = 0, FADE_IN = 1, FADE_OUT = 2, FADE_CUSTOM = 3}

@onready var color_rect: ColorRect = $CanvasLayer/Control/ColorRect

var state : FadeState = FadeState.IDLE;

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	color_rect.color.a = 0;
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func FadeOut(duration: float):
	state = FadeState.FADE_OUT;
	var timer: float = 0;
	var t: float = color_rect.color.a;
	var rate: float = 1.0/30.0;
	
	while timer <= duration && t < 1 && state == FadeState.FADE_OUT:
		t = min(t+rate / duration, 1);
		timer += rate;
		SetFadeValue(t);
		await get_tree().create_timer(rate).timeout
	SetFadeValue(1);
	if (state == FadeState.FADE_OUT):
		state = FadeState.IDLE;
	
func FadeIn(duration: float):
	state = FadeState.FADE_IN;
	var timer: float = 0;
	var t: float = color_rect.color.a;
	var rate: float = 1.0/30.0;
	
	while timer <= duration && t > 0 && state == FadeState.FADE_IN:
		t = max(t-rate / duration, 0);
		timer += rate;
		SetFadeValue(t);
		await get_tree().create_timer(rate).timeout
	SetFadeValue(0);
	if (state == FadeState.FADE_IN):
		state = FadeState.IDLE;
		
func SetFadeValueOver(v: float, duration:float):
	state = FadeState.FADE_CUSTOM;
	var timer: float = 0;
	var t: float = 0;
	var cache: float = color_rect.color.a;
	var rate: float = 1.0/30.0;
	
	while timer <= duration && state == FadeState.FADE_CUSTOM:
		t = lerp(cache, v, timer/duration);
		timer += rate;
		SetFadeValue(t);
		await get_tree().create_timer(rate).timeout
	
	if (state == FadeState.FADE_CUSTOM):
		state = FadeState.IDLE;
	pass
		
func SetFadeValue(v: float):
	color_rect.color.a = v;
	pass

func AwaitFadeAsync() -> void:
	var rate: float = 1.0/10.0;
	while state != FadeState.IDLE:
		await get_tree().create_timer(rate).timeout
	return
