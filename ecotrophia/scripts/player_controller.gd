extends Node
## Lo propio del jugador: teclado y progreso. Los bots no usan esto.

const XP_PER_FOOD := 10.0
const MIN_VIEW := 4.0  # zoom más cercano: metros visibles de alto
const CAMERA_HEIGHT := 50.0  # en ortográfica no cambia el encuadre
const ZOOM_STEP := 1.15

static var zoom := 1.0  # 1 = visión máxima; se mantiene al evolucionar

@onready var creature: Creature = get_parent() as Creature
@onready var camera: Camera3D = $"../Camera3D"


func _ready() -> void:
	camera.top_level = true  # no gira con la criatura
	# Ortográfica: "size" son exactamente los metros que se ven de alto
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.global_rotation = Vector3(deg_to_rad(-90), 0.0, 0.0)
	creature.ate.connect(func() -> void: Progress.add_xp(XP_PER_FOOD))
	creature.died.connect(_on_died)
	# Los hijos están listos antes que el padre: hay que esperar sus stats
	creature.ready.connect(_restore_vitals)


func _process(_delta: float) -> void:
	camera.size = maxf(_max_view() * zoom, MIN_VIEW)
	camera.global_position = creature.global_position + Vector3(0.0, CAMERA_HEIGHT, 0.0)


## Rueda del ratón: acercar y alejar
func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton and event.pressed):
		return
	if event.button_index == MOUSE_BUTTON_WHEEL_UP:
		_set_zoom(zoom / ZOOM_STEP)
	elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
		_set_zoom(zoom * ZOOM_STEP)


func _set_zoom(value: float) -> void:
	zoom = clampf(value, minf(MIN_VIEW / _max_view(), 1.0), 1.0)


func _max_view() -> float:
	return maxf(creature.stats["vision"], MIN_VIEW)


func _physics_process(delta: float) -> void:
	if not Progress.sandbox:
		Progress.age_seconds += delta
	creature.movement = Input.get_axis("ui_down", "ui_up")
	creature.rotation_input = Input.get_axis("ui_right", "ui_left")


func _restore_vitals() -> void:
	creature.consumes_energy = not Progress.sandbox
	if Progress.sandbox:
		return  # aparece con todo lleno
	creature.hp = creature.stats["hp"] * Progress.hp_ratio
	creature.energy = creature.stats["energy"] * Progress.energy_ratio


func _on_died() -> void:
	set_physics_process(false)
	Progress.die(creature.stats["dna"])
