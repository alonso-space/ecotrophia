class_name Creature
extends CharacterBody3D
## Cuerpo compartido por jugador y bots: arma las células y se mueve.

enum CellType { MOUTH, SPIKE, MUSCLE, FAT }
const CELL_SCENES := {
	CellType.MOUTH: preload("res://parts/mouth.tscn"),
	CellType.SPIKE: preload("res://parts/spike.tscn"),
	CellType.MUSCLE: preload("res://parts/muscle.tscn"),
	CellType.FAT: preload("res://parts/fat.tscn"),
}

const STATS: Array[String] = [
	"hp", "speed", "agility", "energy_consumption",
	"energy", "regeneration", "vision_range", "dna_cost",
]

@export var base_speed := 4.0
var stats := {}  # suma de los stats de todas las células
var direction := Vector3.ZERO  # la decide un controlador
# Cada casilla de la grilla dice qué célula hay en ella
var cells := {
	Vector2i(0, -1): CellType.MOUTH,
	Vector2i(0, 0): CellType.FAT,
	Vector2i(-1, 0): CellType.SPIKE,
	Vector2i(1, 0): CellType.SPIKE,
	Vector2i(0, 1): CellType.MUSCLE,
}


func _ready() -> void:
	motion_mode = CharacterBody3D.MOTION_MODE_FLOATING  # vista desde arriba
	for stat in STATS:
		stats[stat] = 0.0
	for cell: Vector2i in cells:
		add_cell(cell, cells[cell])
	print(stats)  # temporal: para revisar los totales en Output


func add_cell(cell: Vector2i, type: CellType) -> void:
	var offset := Vector3(cell.x, 0.0, cell.y)

	var part: Cell = CELL_SCENES[type].instantiate()
	part.position = offset
	add_child(part)
	for stat in STATS:
		stats[stat] += part.get(stat)

	# La colisión debe ser hija directa del CharacterBody3D
	var collision := CollisionShape3D.new()
	collision.shape = BoxShape3D.new()
	collision.position = offset
	add_child(collision)


func _physics_process(_delta: float) -> void:
	# limit_length: ningún controlador puede superar la velocidad máxima
	velocity = direction.limit_length(1.0) * maxf(base_speed + stats["speed"], 1.0)
	move_and_slide()
