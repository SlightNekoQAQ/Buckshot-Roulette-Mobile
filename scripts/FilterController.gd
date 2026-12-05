class_name FilterController extends Node

@export var panDuration : float
@export var lowPassDefaultValue : float
@export var lowPassMaxValue : float

var effect_lowPass
var moving = false
var elapsed = 0
var begin
var dest

func _ready():
	effect_lowPass = AudioServer.get_bus_effect(1, 0)
	if effect_lowPass:
		effect_lowPass.cutoff_hz = lowPassDefaultValue
	set_process(false)

func _process(delta: float) -> void:
	PanLowPass_HighLow(delta)

func BeginSnap(valueTo: float) -> void:
	moving = false
	elapsed = 0.0
	if effect_lowPass:
		effect_lowPass.cutoff_hz = valueTo
	set_process(false)

func BeginPan(valueFrom: float, valueTo: float) -> void:
	if panDuration <= 0.0:
		BeginSnap(valueTo)
		return
	moving = true
	elapsed = 0.0
	begin = valueFrom
	dest = valueTo
	set_process(true)

func PanLowPass_HighLow(delta: float) -> void:
	if not moving or not effect_lowPass:
		set_process(false)
		return

	elapsed += delta
	var linear_progress := clampf(elapsed / panDuration, 0.0, 1.0)
	var progress := ease(linear_progress, 0.4)
	effect_lowPass.cutoff_hz = lerpf(begin, dest, progress)
	if linear_progress >= 1.0:
		effect_lowPass.cutoff_hz = dest
		moving = false
		set_process(false)
