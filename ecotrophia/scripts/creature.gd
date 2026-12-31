class_name Creature
extends CharacterBody3D
## Cuerpo compartido por jugador y bots: arma las células y se mueve.

enum CellType { MOUTH }
const CELL_SCENES := { CellType.MOUTH: preload("res://scenes/mouth.tscn") }

@export var speed := 6.0
var direction := Vector3.ZERO  # la decide un controlador
# Cada casilla de la grilla dice qué célula hay en ella
var cells := { Vector2i.ZERO: CellType.MOUTH }

func _ready() -> void:
	motion_mode = CharacterBody3D.MOTION_MODE_FLOATING  # vista desde arriba
	for cell: Vector2i in cells:
		add_cell(cell, cells[cell])

func add_cell(cell: Vector2i, type: CellType) -> void:
	var offset := Vector3(cell.x, 0.0, cell.y)

	var part: Cell = CELL_SCENES[type].instantiate()
	part.position = offset
	add_child(part)

	# La colisión debe ser hija directa del CharacterBody3D
	var collision := CollisionShape3D.new()
	collision.shape = BoxShape3D.new()
	collision.position = offset
	add_child(collision)

func _physics_process(_delta: float) -> void:
	# limit_length: ningún controlador puede superar la velocidad máxima
	velocity = direction.limit_length(1.0) * speed
	move_and_slide()
