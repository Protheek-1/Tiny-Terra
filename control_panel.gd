extends Panel
@export var sun_light: DirectionalLight3D
@export var world_env: WorldEnvironment
@export var centre_pivot: Node3D
@export var menu_offset: float = 0
@onready var time_slider: HSlider = $TimeSlider
@onready var season_selection: OptionButton = $SeasonSelection
@onready var fog_slider: HSlider = $FogSlider
@onready var bloom_slider: HSlider = $BloomSlider
@onready var wind_slider: HSlider = $WindSlider
var _hours: Array[float] = [0.0, 5.0, 6.5, 12.0, 17.5, 19.5, 24.0]

var _sky_top_colors: Array[Color] = [
	Color("#0b1021"),
	Color("22325eff"),
	Color("5d8fc0ff"),
	Color("#66a3e0"),
	Color("4f629eff"),
	Color("2a3866ff"),
	Color("#0b1021"),
]
var _horizon_colors: Array[Color] = [
	Color("#18223d"),
	Color("#4a4e78"),
	Color("#fad6c8"),
	Color("#dcebf7"),
	Color("#eb7a59"),
	Color("453c3bff"),
	Color("18223d"),
]
var _light_colors: Array[Color] = [
	Color("#4d699e"),
	Color("#7589bf"),
	Color("#fff0e0"),
	Color("#ffffff"),
	Color("#ff9966"),
	Color("78766eff"),
	Color("#4d699e"),
]
var _light_energies: Array[float] = [0.38, 0.75, 0.95, 1.05, 0.95, 0.75, 0.38]


func _ready() -> void:
	time_slider.value = GlobalState.current_time
	$SeasonSelection.selected = GlobalState.selected_season
	time_slider.value_changed.connect(_on_time_changed)
	fog_slider.value_changed.connect(_on_fog_changed)
	bloom_slider.value_changed.connect(_on_bloom_changed)
	wind_slider.value_changed.connect(_on_wind_changed)
	_on_time_changed(time_slider.value)
	_on_fog_changed(fog_slider.value)
	_on_bloom_changed(bloom_slider.value)
	_on_wind_changed(wind_slider.value)

func _on_time_changed(hour: float) -> void:
	GlobalState.current_time = hour
	if sun_light:
		var day_t := clampf((hour - 6.0) / 12.0, 0.0, 1.0)
		var pitch_deg := lerpf(15.0, -38.0, sin(day_t * PI))
		var yaw_deg := lerpf(55.0, -55.0, day_t)
		sun_light.rotation_degrees = Vector3(pitch_deg, yaw_deg, -18.0)
		sun_light.light_color = _sample_gradient(_light_colors, hour)
		sun_light.light_energy = _sample_float(_light_energies, hour)
	if world_env and world_env.environment and world_env.environment.sky:
		var sky_mat := world_env.environment.sky.sky_material as ProceduralSkyMaterial
		if sky_mat:
			var top_col := _sample_gradient(_sky_top_colors, hour)
			var hor_col := _sample_gradient(_horizon_colors, hour)
			sky_mat.sky_top_color = top_col
			sky_mat.sky_horizon_color = hor_col
			sky_mat.ground_horizon_color = hor_col
			sky_mat.ground_bottom_color = top_col.lerp(hor_col, 0.5)
			
func _on_fog_changed(value: float) -> void:
	if world_env and world_env.environment:
		world_env.environment.volumetric_fog_density = value

func _on_bloom_changed(glowy: float) -> void:
	if world_env and world_env.environment:
		world_env.environment.glow_bloom = glowy

func _on_wind_changed(value: float) -> void:
	RenderingServer.global_shader_parameter_set("wind_strength", value)

func _sample_gradient(colors: Array[Color], hour: float) -> Color:
	for i in range(_hours.size() - 1):
		if hour <= _hours[i + 1]:
			var local_t := inverse_lerp(_hours[i], _hours[i + 1], hour)
			return colors[i].lerp(colors[i+1], local_t)
	return colors[-1]

func _sample_float(vals: Array[float], hour: float) -> float:
	for i in range(_hours.size() - 1):
		if hour <= _hours[i+1]:
			var local_t := inverse_lerp(_hours[i], _hours[i + 1], hour)
			return lerpf(vals[i] ,vals[i+1], local_t)
	return vals[-1]

func _on_season_selection_item_selected(index: int) -> void:
	GlobalState.selected_season = index
	match index:
		0: get_tree().change_scene_to_file("res://spring.tscn")
		1: get_tree().change_scene_to_file("res://summer.tscn")
		2: get_tree().change_scene_to_file("res://autumn.tscn")
		3: get_tree().change_scene_to_file("res://winter.tscn")

func _on_menu_toggle_pressed() -> void:
	visible = not visible
	if centre_pivot:
		centre_pivot.base_h_offset = menu_offset if visible else 0.6
