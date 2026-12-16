extends Node3D
@export var drag_speed: float = 0.008
@export var smooth_speed: float = 12.0
@export var min_pitch: float = -0.35
@export var max_pitch: float = 0.45
var _dragging: bool = false
var _target_yaw: float = 0.0
var _target_pitch: float = 0.0

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_dragging = event.pressed
	elif event is InputEventMouseMotion and _dragging:
		_target_yaw -= event.relative.x * drag_speed
		_target_pitch = clamp(_target_pitch - event.relative.y * drag_speed, min_pitch, max_pitch)

func _process(delta: float) -> void:
	rotation.x = lerp(rotation.x, _target_pitch, smooth_speed * delta)
	rotation.y = lerp_angle(rotation.y, _target_yaw, smooth_speed * delta)
