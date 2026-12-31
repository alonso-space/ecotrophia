
class_name Creature
extends CharacterBody3D

@onready var camera: Camera3D = $Camera3D

## Cuerpo compartido por jugador y bots: arma las células y se mueve.

enum CellType { MOUTH, SPIKE, MUSCLE, FAT }

const CELL_SCENES := {
	CellType.MOUTH: preload("res://parts/mouth.tscn"),
	CellType.SPIKE: preload("res://parts/spike.tscn"),
	CellType.MUSCLE: preload("res://parts/muscle.tscn"),
	CellType.FAT: preload("res://parts/fat.tscn"),
}

const STATS: Array[String] = [
	"hp", "speed", "turning", "consumption",
	"energy", "regeneration", "vision", "dna",
]

@export var base_speed: int = 10
@export var base_turning: int = 10

var stats := {}
var movement: float = 0.0
var rotation_input: float = 0.0

var cells := {
	Vector2i(0, 0): CellType.MOUTH,
}


func _ready() -> void:
	motion_mode = CharacterBody3D.MOTION_MODE_FLOATING

	camera.top_level = true
	camera.global_rotation = Vector3(deg_to_rad(-90), 0.0, 0.0)

	for stat in STATS:
		stats[stat] = 0

	for cell: Vector2i in cells:
		add_cell(cell, cells[cell])

	print(stats)


func add_cell(cell: Vector2i, type: CellType) -> void:
	var offset := Vector3(cell.x, 0.0, cell.y)

	var part: Cell = CELL_SCENES[type].instantiate()
	part.position = offset
	add_child(part)

	for stat in STATS:
		stats[stat] += part.get(stat)

	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3.ONE
	collision.shape = shape
	collision.position = offset
	add_child(collision)

func _process(_delta: float) -> void:
	camera.global_position = global_position + Vector3(0, 20, 0)
	
func _physics_process(delta: float) -> void:
	
	var turn_speed: float = (base_turning + int(stats["turning"])) * 9.0

	rotate_y(deg_to_rad(rotation_input * turn_speed * delta))

	var current_speed: float = maxf(base_speed + int(stats["speed"]), 0.0)

	var forward := -global_transform.basis.z
	velocity = forward * movement * current_speed

	move_and_slide()
