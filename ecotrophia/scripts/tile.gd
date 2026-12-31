class_name Tile
extends Node3D
## Un trozo cuadrado del mundo.

const SIZE := 100.0

var color := Color.GRAY  # asignar antes de add_child


func _ready() -> void:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	$Ground.material_override = material
