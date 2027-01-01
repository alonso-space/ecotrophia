
class_name Creature
extends CharacterBody3D

## Cuerpo compartido por jugador y bots: arma las células y se mueve.

signal died
signal ate
enum CellType { MOUTH, SPIKE, MUSCLE, FAT, EYE }

const CELL_SCENES := {
	CellType.MOUTH: preload("res://parts/mouth.tscn"),
	CellType.SPIKE: preload("res://parts/spike.tscn"),
	CellType.MUSCLE: preload("res://parts/muscle.tscn"),
	CellType.FAT: preload("res://parts/fat.tscn"),
	CellType.EYE: preload("res://parts/eye.tscn"),
}

const STATS: Array[String] = [
	"hp", "speed", "turning", "acceleration", "deceleration", "consumption",
	"energy", "regeneration", "vision", "strength", "dna",
]

const DEGREES_PER_TURN := 9.0
const MIN_CONSUMPTION := 1  # por segundo
@export var base_hp: int = 100
@export var base_energy: int = 100
@export var base_consumption: int = 0
@export var base_speed: int = 10
@export var base_turning: int = 10  # 10 unidades = 90°/s
@export var base_acceleration: int = 5
@export var base_deceleration: int = 5
@export var base_regeneration: int = 1
@export var base_vision: int = 10
@export var base_strength: int = 0

var stats := {}
var hp: float = 0.0
var energy: float = 0.0
var consumes_energy := true
var _starving_time: float = 0.0  # segundos seguidos sin energía
var _body: Area3D  # detecta la comida que toca el cuerpo
var movement: float = 0.0
var rotation_input: float = 0.0

var cells := {
	Vector2i(0, 0): CellType.MOUTH,
}


func _ready() -> void:
	motion_mode = CharacterBody3D.MOTION_MODE_FLOATING

	stats = get_base_stats()
	_body = Area3D.new()
	_body.collision_layer = 0
	_body.monitorable = false
	add_child(_body)

	for cell: Vector2i in cells:
		add_cell(cell, cells[cell])
	apply_limits(stats)
	hp = stats["hp"]
	energy = stats["energy"]

## Límites que se aplican después de sumar las células
static func apply_limits(total: Dictionary) -> void:
	total["consumption"] = maxi(total["consumption"], MIN_CONSUMPTION)

## Stats de partida, antes de sumar las células
func get_base_stats() -> Dictionary:
	var base := {}
	for stat in STATS:
		# El ADN no tiene valor base: es el costo de las células
		base[stat] = 0 if stat == "dna" else get("base_" + stat)
	return base

func add_cell(cell: Vector2i, type: CellType) -> void:
	var offset := Vector3(cell.x, 0.0, cell.y)

	var part: Cell = CELL_SCENES[type].instantiate()
	part.position = offset
	add_child(part)
	if part is Mouth:
		part.food_eaten.connect(eat)

	for stat in STATS:
		stats[stat] += part.get(stat)

	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3.ONE
	collision.shape = shape
	collision.position = offset
	add_child(collision)
	_body.add_child(collision.duplicate())

func eat(amount: float) -> void:
	energy = minf(energy + amount, stats["energy"])
	ate.emit()

func _physics_process(delta: float) -> void:
	# Consumo y regeneración son por segundo
	if consumes_energy:
		energy = maxf(energy - stats["consumption"] * delta, 0.0)
	if energy > 0.0:
		_starving_time = 0.0
		hp = minf(hp + stats["regeneration"] * delta, stats["hp"])
	else:
		# Sin energía no hay regeneración y el daño crece mientras no comas
		_starving_time += delta
		hp = maxf(hp - stats["consumption"] * _starving_time * delta, 0.0)
	if hp <= 0.0:
		set_physics_process(false)
		died.emit()
		return
	
	var turn_speed: float = maxi(stats["turning"], 0) * DEGREES_PER_TURN

	rotate_y(deg_to_rad(rotation_input * turn_speed * delta))

	var current_speed: float = maxi(stats["speed"], 0)

	var forward := -global_transform.basis.z
	# Sin tecla presionada se usa la desaceleración
	var rate: int = stats["acceleration"]
	if is_zero_approx(movement):
		rate = stats["deceleration"]
	velocity = velocity.move_toward(forward * movement * current_speed, maxi(rate, 0) * delta)

	move_and_slide()
	for area in _body.get_overlapping_areas():
		if area is Food:
			_push_food(area)

## Saca de las células la comida que no toca ninguna boca
func _push_food(food: Food) -> void:
	var local := to_local(food.global_position)
	var point := Vector2(local.x, local.z)
	var touched: Array[Vector2i] = []
	for cell: Vector2i in cells:
		if point.distance_to(_closest_in_cell(cell, point)) < Food.RADIUS:
			if cells[cell] == CellType.MOUTH:
				return
			touched.append(cell)
	for cell in touched:
		point = _push_out(cell, point)
	food.global_position = to_global(Vector3(point.x, local.y, point.y))

func _closest_in_cell(cell: Vector2i, point: Vector2) -> Vector2:
	var half := Vector2(0.5, 0.5)
	return point.clamp(Vector2(cell) - half, Vector2(cell) + half)

func _push_out(cell: Vector2i, point: Vector2) -> Vector2:
	var margin := Food.RADIUS + 0.01
	var closest := _closest_in_cell(cell, point)
	if not point.is_equal_approx(closest):
		return closest + closest.direction_to(point) * maxf(point.distance_to(closest), margin)
	# Quedó dentro de la célula: sale por la cara libre más cercana
	var best := point
	var best_distance := INF
	for direction: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
		if cells.has(cell + direction):
			continue
		var side := Vector2(direction)
		var exit := point + side * (0.5 + margin - (point - Vector2(cell)).dot(side))
		if point.distance_to(exit) < best_distance:
			best = exit
			best_distance = point.distance_to(exit)
	return best
