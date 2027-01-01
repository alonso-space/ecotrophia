extends Control
## Editor de criaturas: arma el diccionario de células y lo entrega al mundo.
const WORLD := preload("res://scenes/world.tscn")
const MAX_CELLS := 100
const NAMES := {
	Creature.CellType.MOUTH: "Boca",
	Creature.CellType.SPIKE: "Púa",
	Creature.CellType.MUSCLE: "Músculo",
	Creature.CellType.FAT: "Grasa",
	Creature.CellType.EYE: "Ojo",
}
var initial_cells := {}  # diseño anterior, al volver tras morir
var _cells := {}
var _erasing := false
var _selected: Creature.CellType = Creature.CellType.MUSCLE
var _part_stats := {}
var _world: Node = WORLD.instantiate()
var _grid := EditorGrid.new()
var _stats_label := Label.new()
var _error_label := Label.new()
var _spawn_button := Button.new()

func _ready() -> void:
	_cells.merge(initial_cells)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var layout := HBoxContainer.new()
	layout.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(layout)
	var parts := VBoxContainer.new()
	var group := ButtonGroup.new()
	for type: Creature.CellType in NAMES:
		_load_part(type)
		var button := Button.new()
		button.text = NAMES[type]
		button.toggle_mode = true
		button.focus_mode = Control.FOCUS_NONE
		button.button_group = group
		button.button_pressed = type == _selected
		button.add_theme_color_override("font_color", _grid.colors[type])
		button.pressed.connect(_select.bind(type))
		parts.add_child(button)
	var erase_button := Button.new()
	erase_button.text = "Borrar"
	erase_button.toggle_mode = true
	erase_button.button_group = group
	erase_button.focus_mode = Control.FOCUS_NONE
	erase_button.pressed.connect(func() -> void: _erasing = true)
	parts.add_child(erase_button)
	var clear_button := Button.new()
	clear_button.text = "Limpiar todo"
	clear_button.focus_mode = Control.FOCUS_NONE
	clear_button.pressed.connect(_clear)
	parts.add_child(clear_button)
	layout.add_child(parts)
	_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_grid.cells = _cells
	_grid.cell_painted.connect(_paint)
	_grid.cell_erased.connect(_erase)
	layout.add_child(_grid)
	var panel := VBoxContainer.new()
	panel.custom_minimum_size.x = 240
	_error_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_spawn_button.text = "Aparecer"
	_spawn_button.focus_mode = Control.FOCUS_NONE
	_spawn_button.pressed.connect(_spawn)
	for node: Control in [_stats_label, _error_label, _spawn_button]:
		panel.add_child(node)
	if OS.is_debug_build():  # el juego exportado no muestra el truco
		var sandbox_toggle := CheckButton.new()
		sandbox_toggle.text = "Sandbox"
		sandbox_toggle.focus_mode = Control.FOCUS_NONE
		sandbox_toggle.button_pressed = Progress.sandbox
		sandbox_toggle.toggled.connect(_set_sandbox)
		panel.add_child(sandbox_toggle)
	layout.add_child(panel)
	_refresh()

func _notification(what: int) -> void:
	# El mundo no usado no está en el árbol y hay que liberarlo a mano
	if what == NOTIFICATION_PREDELETE and is_instance_valid(_world) and not _world.is_inside_tree():
		_world.free()

func _load_part(type: Creature.CellType) -> void:
	var part: Cell = Creature.CELL_SCENES[type].instantiate()
	var values := {}
	for stat in Creature.STATS:
		values[stat] = part.get(stat)
	_part_stats[type] = values
	var mesh := (part.get_node("MeshInstance3D") as MeshInstance3D).mesh as PrimitiveMesh
	var material := mesh.material as StandardMaterial3D if mesh else null
	_grid.colors[type] = material.albedo_color if material else Color.WHITE
	part.free()

func _set_sandbox(enabled: bool) -> void:
	Progress.sandbox = enabled
	_refresh()

func _select(type: Creature.CellType) -> void:
	_selected = type
	_erasing = false

func _clear() -> void:
	_cells.clear()
	_refresh()

func _paint(cell: Vector2i) -> void:
	if _erasing:
		_erase(cell)
		return
	if _cells.size() >= MAX_CELLS and not _cells.has(cell):
		return
	_cells[cell] = _selected
	_refresh()

func _erase(cell: Vector2i) -> void:
	if _cells.erase(cell):
		_refresh()

func _refresh() -> void:
	var player: Creature = _world.get_node("Player")
	var total := player.get_base_stats()
	for type: Creature.CellType in _cells.values():
		for stat in Creature.STATS:
			total[stat] += _part_stats[type][stat]
	Creature.apply_limits(total)
	_stats_label.text = "Células: %d / %d\nVida: %d\nEnergía: %d\nConsumo: %d/s\nVelocidad: %d\nGiro: %d°/s\nAceleración: %d\nDesaceleración: %d\nRegeneración: %d\nVisión: %d\nFuerza: %d\nADN: %d / %d" % [
		_cells.size(), MAX_CELLS, total["hp"], total["energy"], total["consumption"],
		total["speed"], total["turning"] * Creature.DEGREES_PER_TURN, total["acceleration"],
		total["deceleration"], total["regeneration"], total["vision"], total["strength"], total["dna"], Progress.dna,
	]
	_error_label.text = _find_error(total)
	_spawn_button.disabled = not _error_label.text.is_empty()
	_grid.queue_redraw()

func _find_error(total: Dictionary) -> String:
	if _cells.is_empty():
		return "Agrega al menos una célula."
	if not Progress.sandbox and total["dna"] > Progress.dna:
		return "No te alcanza el ADN: quita células."
	if not _is_connected():
		return "Hay células separadas del cuerpo."
	for stat: String in ["speed", "turning", "acceleration", "deceleration"]:
		if total[stat] <= 0:
			return "Velocidad, giro, aceleración y desaceleración deben ser mayores que 0."
	return ""

func _is_connected() -> bool:
	var pending: Array[Vector2i] = [_cells.keys()[0]]
	var visited := {pending[0]: true}
	while not pending.is_empty():
		var cell: Vector2i = pending.pop_back()
		for direction: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var next := cell + direction
			if _cells.has(next) and not visited.has(next):
				visited[next] = true
				pending.append(next)
	return visited.size() == _cells.size()

func _spawn() -> void:
	var player: Creature = _world.get_node("Player")
	player.cells = _cells.duplicate()
	get_tree().root.add_child(_world)
	get_tree().current_scene = _world
	queue_free()
