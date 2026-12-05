class_name CameraShaker extends Node

@export var camera_to_shake : Camera3D

@export var intensity : float
@export var duration : float
var shake_timer = 0.0
var initial_h_offset = 0.0
var initial_v_offset = 0.0

func _ready() -> void:
	if camera_to_shake:
		initial_h_offset = camera_to_shake.h_offset
		initial_v_offset = camera_to_shake.v_offset
	set_process(false)

func Shake() -> void:
	if camera_to_shake == null or duration <= 0.0:
		return
	shake_timer = duration
	set_process(true)

func _process(delta: float) -> void:
	if camera_to_shake == null:
		set_process(false)
		return

	shake_timer -= delta
	if shake_timer > 0.0:
		camera_to_shake.h_offset = initial_h_offset + randf_range(-intensity * 0.5, intensity * 0.5)
		camera_to_shake.v_offset = initial_v_offset + randf_range(-intensity * 0.5, intensity * 0.5)
	else:
		camera_to_shake.h_offset = initial_h_offset
		camera_to_shake.v_offset = initial_v_offset
		set_process(false)
