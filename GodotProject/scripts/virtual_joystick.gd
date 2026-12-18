extends Control

var finger_id := -1
var value := Vector2.ZERO
var radius := 76.0

func _ready() -> void:
	add_to_group("virtual_joystick")
	mouse_filter = Control.MOUSE_FILTER_STOP

func get_value() -> Vector2:
	return value

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and finger_id == -1:
			finger_id = event.index
			_update_value(event.position)
		elif not event.pressed and event.index == finger_id:
			finger_id = -1
			value = Vector2.ZERO
			queue_redraw()
	elif event is InputEventScreenDrag and event.index == finger_id:
		_update_value(event.position)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			finger_id = 0
			_update_value(event.position)
		else:
			finger_id = -1
			value = Vector2.ZERO
			queue_redraw()
	elif event is InputEventMouseMotion and finger_id == 0:
		_update_value(event.position)

func _update_value(local_position: Vector2) -> void:
	var center = size * 0.5
	value = ((local_position - center) / radius).limit_length(1.0)
	queue_redraw()

func _draw() -> void:
	var center = size * 0.5
	draw_circle(center, radius, Color(0.05, 0.07, 0.06, 0.42))
	draw_arc(center, radius, 0, TAU, 48, Color(0.8, 0.85, 0.8, 0.7), 3)
	draw_circle(center + value * radius, 27, Color(0.8, 0.85, 0.8, 0.72))
