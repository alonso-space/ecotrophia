extends Node
## Traduce el teclado en movimiento y giro para la criatura.

@onready var creature: Creature = get_parent() as Creature

func _physics_process(_delta: float) -> void:
	creature.movement = Input.get_axis("ui_down", "ui_up")
	creature.rotation_input = Input.get_axis("ui_right", "ui_left")
