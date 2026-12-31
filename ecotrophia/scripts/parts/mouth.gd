class_name Mouth
extends Cell


func _ready() -> void:
	$Area3D.area_entered.connect(_on_area_entered)


func _on_area_entered(area: Area3D) -> void:
	if area is Food:
		area.queue_free()  # la elimina de forma segura
