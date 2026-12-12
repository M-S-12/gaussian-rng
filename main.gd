extends Node2D

# Blue dots:     Godot's built-in randfn()
# Green squares: own Box-Muller transform

@export var n := 200       # points per method, changed with the slider
@export var sigma := 75.0  # pixels per standard deviation

var builtin_points := PackedVector2Array()
var box_muller_points := PackedVector2Array()


func _ready() -> void:
	RenderingServer.set_default_clear_color(Color.WHITE)

	var slider := HSlider.new()
	slider.min_value = 1
	slider.max_value = 500
	slider.value = n
	slider.position = Vector2(20, 100)
	slider.custom_minimum_size.x = 300
	slider.value_changed.connect(_on_slider_changed)
	add_child(slider)


# slider moved: start drawing again from zero
func _on_slider_changed(value: float) -> void:
	n = int(value)
	builtin_points.clear()
	box_muller_points.clear()


# one new point per frame, alternating between the two methods
func _process(_delta: float) -> void:
	if box_muller_points.size() < n:
		if builtin_points.size() == box_muller_points.size():
			builtin_points.append(Vector2(randfn(0.0, 1.0), randfn(0.0, 1.0)))
		else:
			box_muller_points.append(box_muller())
	queue_redraw()


# Box-Muller transform: two uniform random numbers -> one 2D vector
# whose x and y are independent and standard normal (mean 0, deviation 1)
func box_muller() -> Vector2:
	var u1 := maxf(randf(), 1e-10)  # must not be 0, log(0) is -inf
	var u2 := randf()
	var r := sqrt(-2.0 * log(u1))
	var theta := TAU * u2
	return Vector2(r * cos(theta), r * sin(theta))


func _draw() -> void:
	draw_label("Blue: Godot's built-in randfn()", 30, Color.BLUE)
	draw_label("Green: own Box-Muller transform", 55, Color.WEB_GREEN)
	draw_label("Points per method: %d" % n, 90, Color.BLACK)

	# everything below is drawn around the middle of the window
	draw_set_transform(get_viewport_rect().size / 2)

	# target: red rings at 1 and 2 standard deviations + bullseye
	draw_arc(Vector2.ZERO, 2 * sigma, 0, TAU, 64, Color.RED, 0.4 * sigma)
	draw_arc(Vector2.ZERO, sigma, 0, TAU, 64, Color.RED, 0.3 * sigma)
	draw_circle(Vector2.ZERO, 0.15 * sigma, Color.RED)

	for p in builtin_points:
		draw_circle(p * sigma, 3, Color.BLUE)
	for p in box_muller_points:
		draw_rect(Rect2(p * sigma - Vector2(3, 3), Vector2(6, 6)), Color.WEB_GREEN)


func draw_label(text: String, y: float, color: Color) -> void:
	draw_string(ThemeDB.fallback_font, Vector2(20, y), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, color)
