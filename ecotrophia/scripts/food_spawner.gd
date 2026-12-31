extends Node

const NUTRIENT := preload("res://scenes/nutrient.tscn")

@export var MAX_FOOD := 1000
@export var INITIAL_FOOD := 1000
@export var WORLD_SIZE := 1000.0


func _ready() -> void:
	for i in range(INITIAL_FOOD):
		spawn_nutrient()


func _on_timer_timeout() -> void:
	var current_food := get_tree().get_nodes_in_group("nutrients").size()

	if current_food >= MAX_FOOD:
		return

	spawn_nutrient()


func spawn_nutrient() -> void:
	var food := NUTRIENT.instantiate()

	food.position = Vector3(
		randf_range(-WORLD_SIZE / 2.0, WORLD_SIZE / 2.0),
		0,
		randf_range(-WORLD_SIZE / 2.0, WORLD_SIZE / 2.0)
	)

	food.add_to_group("nutrients")
	add_child(food)
