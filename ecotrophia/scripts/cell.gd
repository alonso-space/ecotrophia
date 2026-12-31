class_name Cell
extends Node3D
## Base de todas las células: cada parte define en el Inspector lo que suma.

@export var hp := 10.0
@export var speed := 0.0               # m/s (puede ser negativo)
@export var agility := 0.0             # grados de giro por segundo
@export var energy_consumption := 0.1  # por segundo
@export var energy := 10.0             # energía máxima
@export var regeneration := 0.0        # HP por segundo
@export var vision_range := 0.0        # metros
@export var dna_cost := 1
