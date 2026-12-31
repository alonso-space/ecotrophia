extends Node
## Traduce el teclado en una dirección para la criatura.

@onready var creature := get_parent() as Creature

func _physics_process(_delta: float) -> void:
	var input := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	creature.direction = Vector3(input.x, 0.0, input.y)
