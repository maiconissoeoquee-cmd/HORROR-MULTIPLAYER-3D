extends Control
signal value_changed(value: Vector2)

var value := Vector2.ZERO
var active_touch := -1
var knob_radius := 34.0

func _ready() -> void:
    mouse_filter = Control.MOUSE_FILTER_STOP
    queue_redraw()

func _gui_input(event: InputEvent) -> void:
    var local_event := make_input_local(event)
    if local_event is InputEventScreenTouch:
        if local_event.pressed and active_touch == -1:
            active_touch = local_event.index
            _update_value(local_event.position)
            accept_event()
        elif not local_event.pressed and local_event.index == active_touch:
            active_touch = -1
            _set_value(Vector2.ZERO)
            accept_event()
    elif local_event is InputEventScreenDrag and local_event.index == active_touch:
        _update_value(local_event.position)
        accept_event()
    elif local_event is InputEventMouseButton:
        if local_event.button_index == MOUSE_BUTTON_LEFT:
            if local_event.pressed:
                active_touch = -2
                _update_value(local_event.position)
            elif active_touch == -2:
                active_touch = -1
                _set_value(Vector2.ZERO)
            accept_event()
    elif local_event is InputEventMouseMotion and active_touch == -2:
        _update_value(local_event.position)
        accept_event()

func _update_value(point: Vector2) -> void:
    var center: Vector2 = size * 0.5
    var radius: float = minf(size.x, size.y) * 0.36
    var delta: Vector2 = point - center
    _set_value((delta / maxf(radius, 1.0)).limit_length(1.0))

func _set_value(next_value: Vector2) -> void:
    value = next_value
    value_changed.emit(value)
    queue_redraw()

func _draw() -> void:
    var center: Vector2 = size * 0.5
    var radius: float = minf(size.x, size.y) * 0.43
    draw_circle(center, radius, Color(0.02, 0.025, 0.03, 0.52))
    draw_arc(center, radius, 0.0, TAU, 48, Color(0.7, 0.76, 0.78, 0.55), 3.0)
    draw_circle(center + value * radius * 0.68, knob_radius, Color(0.72, 0.78, 0.8, 0.72))
