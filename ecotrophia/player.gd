extends CharacterBody3D
@export var speed := 10.0
func _physics_process(_delta: float) -> void:
	# Las flechas mueven en el plano X-Z
	var input := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	velocity = Vector3(input.x, 0.0, input.y) * speed
	move_and_slide()
