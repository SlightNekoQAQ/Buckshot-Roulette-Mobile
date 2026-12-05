class_name CameraManager extends Node

@export var cam : Camera3D
@export var obj : Node3D

@export var defib : DefibCutter
@export var animator_background : AnimationPlayer
@export var speaker_pan : AudioStreamPlayer2D
@export var socketArray: Array[CameraSocket]

@export var dur : float
@export var isPlayingSound : bool
var moving = false
var elapsed = 0
var currentPos : Vector3
var currentRot : Vector3
var currentFov : float
var activeIndex: int = -1
var activeSocket : String
var pos_previous : Vector3
var rot_previous : Vector3
@export var anim_test : AnimationPlayer

func _ready() -> void:
	set_process(false)

func _process(delta: float) -> void:
	LerpMovement(delta)

func CutOutBackground():
	animator_background.play("cut out")
func FadeInBackground():
	animator_background.play("fade in")

func BeginLerp(lerpName: String) -> void:
	PanSound()
	activeSocket = lerpName
	_start_lerp_by_name(lerpName)

func BeginLerpCutSegment() -> void:
	PanSound()
	activeSocket = "dealer cut shotgun"
	_start_lerp_by_name(activeSocket)

func BeginLerpEnemy() -> void:
	PanSound()
	activeSocket = "enemy"
	_start_lerp_by_name(activeSocket)

func _start_lerp_by_name(socket_name: String) -> void:
	for i in range(socketArray.size()):
		if socket_name == socketArray[i].socketName:
			_start_lerp(i)
			return
	moving = false
	set_process(false)

func _start_lerp(index: int) -> void:
	if cam == null or index < 0 or index >= socketArray.size():
		moving = false
		set_process(false)
		return
	activeIndex = index
	if dur <= 0.0:
		cam.transform.origin = socketArray[index].pos
		cam.rotation_degrees = socketArray[index].rot
		cam.fov = socketArray[index].fov
		moving = false
		set_process(false)
		return
	currentPos = cam.transform.origin
	currentRot = cam.rotation_degrees
	currentFov = cam.fov
	elapsed = 0.0
	moving = true
	set_process(true)

func PanSound():
	var pitch = randf_range(.5, 1)
	speaker_pan.pitch_scale = pitch
	if (isPlayingSound): speaker_pan.play()

func SavePrevious():
	rot_previous = cam.rotation_degrees
	pos_previous = cam.transform.origin

func LerpMovement(delta: float) -> void:
	if not moving or cam == null or activeIndex < 0 or activeIndex >= socketArray.size():
		moving = false
		set_process(false)
		return

	if dur <= 0.0:
		cam.transform.origin = socketArray[activeIndex].pos
		cam.rotation_degrees = socketArray[activeIndex].rot
		cam.fov = socketArray[activeIndex].fov
		moving = false
		set_process(false)
		return

	elapsed += delta
	var progress := clampf(elapsed / dur, 0.0, 1.0)
	var eased_progress := ease(progress, 0.2)
	var socket := socketArray[activeIndex]
	cam.fov = lerpf(currentFov, socket.fov, eased_progress)
	cam.transform.origin = currentPos.lerp(socket.pos, eased_progress)
	cam.rotation_degrees = currentRot.lerp(socket.rot, eased_progress)

	if progress >= 1.0:
		moving = false
		set_process(false)
