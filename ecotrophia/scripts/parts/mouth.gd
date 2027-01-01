class_name Mouth
extends Cell
signal food_eaten(amount: float)


func _ready() -> void:
	$Area3D.area_entered.connect(_on_area_entered)


func _on_area_entered(area: Area3D) -> void:
	# Evita que dos bocas cuenten la misma comida
	if area is Food and not area.is_queued_for_deletion():
		food_eaten.emit(area.energy)
		area.queue_free()  # la elimina de forma segura
