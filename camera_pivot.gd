extends Node3D
@export var drag_speed: float = 0.008
@export var smooth_speed: float = 12.0
@export var min_pitch: float = -0.45
@export var max_pitch: float = 0.55
@export var min_zoom: float = 0.55
@export var max_zoom: float = 1.6
@export var zoom_speed: float = 0.1
@onready var _cam: Camera3D = $Camera3D
var _dragging: bool = false
var _target_yaw: float = 0.0
var _target_pitch: float = 0.0
var _target_zoom: float = 1.0
var base_h_offset: float = 0.0

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton: 
		if event.button_index == MOUSE_BUTTON_LEFT:
			_dragging = event.pressed
		elif event.button_index == MOUSE_BUTTON_WHEEL_UP and event.pressed:
			_target_zoom = clamp(_target_zoom - zoom_speed, min_zoom, max_zoom)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.pressed:
			_target_zoom = clamp(_target_zoom + zoom_speed, min_zoom, max_zoom)
	elif event is InputEventMouseMotion and _dragging:
		_target_yaw -= event.relative.x * drag_speed
		_target_pitch = clamp(_target_pitch - event.relative.y * drag_speed, min_pitch, max_pitch)

func _process(delta: float) -> void:
	rotation.x = lerp(rotation.x, _target_pitch, smooth_speed * delta)
	rotation.y = lerp_angle(rotation.y, _target_yaw, smooth_speed * delta)
	scale = scale.lerp(Vector3.ONE * _target_zoom, smooth_speed * delta)
	if _cam:
		_cam.h_offset = base_h_offset * scale.x
