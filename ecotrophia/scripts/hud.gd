extends CanvasLayer
## Barras de vida y energía del jugador, y pantalla de muerte.
const HEALTH_ICON := preload("res://icons/health.svg")
const FOOD_ICON := preload("res://icons/food.svg")
const DNA_ICON := preload("res://icons/dna.svg")
const AGE_ICON := preload("res://icons/age.svg")
const PANEL_COLOR := Color("16181d")  # opaco: fuera del cuadrado no se ve
const MARGIN := 16.0

@onready var _creature: Creature = get_parent() as Creature
var _hp_bar: ProgressBar
var _energy_bar: ProgressBar
var _hp_label := Label.new()
var _energy_label := Label.new()
var _box := VBoxContainer.new()
var _xp_bar: ProgressBar
var _dna_label := Label.new()
var _age_label := Label.new()
var _evolve_button := Button.new()
var _left_panel := ColorRect.new()
var _right_panel := ColorRect.new()

func _ready() -> void:
	for panel: ColorRect in [_left_panel, _right_panel]:
		panel.color = PANEL_COLOR
		panel.mouse_filter = Control.MOUSE_FILTER_IGNORE  # no bloquea el zoom
		add_child(panel)
	_box.position = Vector2(MARGIN, MARGIN)
	_left_panel.add_child(_box)
	get_viewport().size_changed.connect(_layout)
	_layout()
	_hp_bar = _add_bar(HEALTH_ICON, _hp_label, Color(0.85, 0.25, 0.25))
	_energy_bar = _add_bar(FOOD_ICON, _energy_label, Color(0.9, 0.75, 0.2))
	_xp_bar = _add_bar(DNA_ICON, _dna_label, Color(0.3, 0.8, 0.65))
	_add_age_row()
	_evolve_button.text = "Evolucionar"
	_evolve_button.icon = DNA_ICON
	_evolve_button.focus_mode = Control.FOCUS_NONE
	_evolve_button.pressed.connect(_evolve)
	_box.add_child(_evolve_button)
	_creature.died.connect(_on_died)

## Deja libre un cuadrado central, del alto de la pantalla
func _layout() -> void:
	var screen := get_viewport().get_visible_rect().size
	var side := maxf((screen.x - screen.y) / 2.0, 0.0)
	_left_panel.size = Vector2(side, screen.y)
	_right_panel.size = Vector2(side, screen.y)
	_right_panel.position = Vector2(screen.x - side, 0.0)
	_box.size.x = side - MARGIN * 2.0

func _process(_delta: float) -> void:
	_update_bar(_hp_bar, _hp_label, _creature.hp, _creature.stats["hp"])
	_update_bar(_energy_bar, _energy_label, _creature.energy, _creature.stats["energy"])
	_xp_bar.max_value = Progress.XP_PER_DNA
	_xp_bar.value = Progress.xp
	_dna_label.text = str(Progress.dna)
	_age_label.text = str(Progress.age())

func _update_bar(bar: ProgressBar, label: Label, value: float, max_value: float) -> void:
	bar.max_value = max_value
	bar.value = ceilf(value)
	label.text = "%d / %d" % [ceili(value), int(max_value)]

## Fila: icono, barra y número
func _add_bar(icon: Texture2D, label: Label, color: Color) -> ProgressBar:
	var row := HBoxContainer.new()
	var image := TextureRect.new()
	image.texture = icon
	image.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	row.add_child(image)
	var bar := ProgressBar.new()
	bar.custom_minimum_size = Vector2(100, 20)
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bar.show_percentage = false
	var fill := StyleBoxFlat.new()
	fill.bg_color = color
	bar.add_theme_stylebox_override("fill", fill)
	var background := StyleBoxFlat.new()
	background.bg_color = Color("333844")  # visible aunque la barra esté vacía
	bar.add_theme_stylebox_override("background", background)
	row.add_child(bar)
	row.add_child(label)
	_box.add_child(row)
	return bar

func _add_age_row() -> void:
	var row := HBoxContainer.new()
	var image := TextureRect.new()
	image.texture = AGE_ICON
	image.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	row.add_child(image)
	row.add_child(_age_label)
	_box.add_child(row)

func _evolve() -> void:
	if not Progress.sandbox:  # el sandbox no altera la partida normal
		Progress.hp_ratio = _creature.hp / _creature.stats["hp"]
		Progress.energy_ratio = _creature.energy / _creature.stats["energy"]
	_back_to_editor()

func _on_died() -> void:
	_evolve_button.hide()
	var button := Button.new()
	button.text = "Moriste de hambre. Volver al editor"
	button.pressed.connect(_back_to_editor)
	add_child(button)
	button.set_anchors_and_offsets_preset(Control.PRESET_CENTER)

func _back_to_editor() -> void:
	# load y no preload: el editor ya carga el mundo y sería una referencia circular
	var editor: Node = load("res://scenes/creature_editor.tscn").instantiate()
	editor.initial_cells = _creature.cells.duplicate()
	var world := get_tree().current_scene
	get_tree().root.add_child(editor)
	get_tree().current_scene = editor
	world.queue_free()
