extends Node3D

const TILE := preload("res://scenes/tile.tscn")
const PALETTE: Array[Color] = [
	Color("#404040"),
	Color("#6b6b6b"),
	Color("#949494"),
	Color("#bfbfbf"),
]
const GRID := 10  # tiles por lado

@export var world_seed := 1  # misma semilla = mismo mapa


func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = world_seed
	var half := (GRID - 1) / 2.0  # centra el mapa en el origen
	for x in GRID:
		for z in GRID:
			var tile: Tile = TILE.instantiate()
			tile.position = Vector3(x - half, 0.0, z - half) * Tile.SIZE
			tile.color = PALETTE[rng.randi_range(0, PALETTE.size() - 1)]
			add_child(tile)
