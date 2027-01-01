class_name EditorGrid
extends Control
## Cuadrícula del editor: dibuja las células y avisa dónde se hace clic.
signal cell_painted(cell: Vector2i)
signal cell_erased(cell: Vector2i)
const HALF := 50  # 101x101 celdas, con una central
const DEFAULT_VISIBLE := 10
const ZOOM_STEP := 1.15
const PAN_SPEED := 600.0  # píxeles por segundo
var cells := {}
var colors := {}
var _cell_px := 0.0
var _pan := Vector2.ZERO

func _ready() -> void:
	clip_contents = true
	resized.connect(queue_redraw)

func _process(delta: float) -> void:
	var direction := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if direction != Vector2.ZERO:
		_pan -= direction * PAN_SPEED * delta
		queue_redraw()

func _unhandled_key_input(event: InputEvent) -> void:
	# C vuelve a la célula central
	if event.is_pressed() and event.keycode == KEY_C:
		_pan = Vector2.ZERO
		queue_redraw()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		match event.button_index:
			MOUSE_BUTTON_WHEEL_UP: _zoom(ZOOM_STEP, event.position)
			MOUSE_BUTTON_WHEEL_DOWN: _zoom(1.0 / ZOOM_STEP, event.position)
			MOUSE_BUTTON_LEFT: _emit_at(cell_painted, event.position)
			MOUSE_BUTTON_RIGHT: _emit_at(cell_erased, event.position)
	elif event is InputEventMouseMotion:
		if event.button_mask & MOUSE_BUTTON_MASK_MIDDLE:
			_pan += event.relative
			queue_redraw()
		elif event.button_mask & MOUSE_BUTTON_MASK_LEFT:
			_emit_at(cell_painted, event.position)
		elif event.button_mask & MOUSE_BUTTON_MASK_RIGHT:
			_emit_at(cell_erased, event.position)

func _draw() -> void:
	if _cell_px == 0.0:
		_cell_px = minf(size.x, size.y) / DEFAULT_VISIBLE
	var from := _to_cell(Vector2.ZERO).clampi(-HALF, HALF)
	var to := _to_cell(size).clampi(-HALF, HALF)
	for x in range(from.x, to.x + 1):
		for y in range(from.y, to.y + 1):
			var cell := Vector2i(x, y)
			var rect := Rect2(_origin() + (Vector2(cell) - Vector2(0.5, 0.5)) * _cell_px, Vector2.ONE * _cell_px)
			if cells.has(cell):
				draw_rect(rect, colors[cells[cell]])
			draw_rect(rect, Color(1, 1, 1, 0.1), false)
	# Cruz y borde que señalan la célula central, incluso si está ocupada
	var center := _origin()
	var half := _cell_px / 2.0
	draw_rect(Rect2(center - Vector2.ONE * half, Vector2.ONE * _cell_px), Color.YELLOW, false, 2.0)
	draw_line(center - Vector2(half / 2.0, 0), center + Vector2(half / 2.0, 0), Color.YELLOW, 2.0)
	draw_line(center - Vector2(0, half / 2.0), center + Vector2(0, half / 2.0), Color.YELLOW, 2.0)

func _origin() -> Vector2:
	return size / 2.0 + _pan

func _to_cell(point: Vector2) -> Vector2i:
	return Vector2i(((point - _origin()) / _cell_px).round())

func _emit_at(event_signal: Signal, point: Vector2) -> void:
	var cell := _to_cell(point)
	if absi(cell.x) <= HALF and absi(cell.y) <= HALF:
		event_signal.emit(cell)

func _zoom(factor: float, mouse: Vector2) -> void:
	var smallest := minf(size.x, size.y)
	var new_px := clampf(_cell_px * factor, smallest / (HALF * 2 + 1), smallest / 5.0)
	# Mantiene fijo el punto bajo el cursor
	_pan = mouse - size / 2.0 - (mouse - _origin()) * (new_px / _cell_px)
	_cell_px = new_px
	queue_redraw()
