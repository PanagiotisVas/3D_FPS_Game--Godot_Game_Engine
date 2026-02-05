extends CharacterBody3D

@export var max_health = 100
var current_health = 0

func _ready():
	current_health = max_health

func hit(damage_amount = 20):
	current_health -= damage_amount
	print("Enemy hit! Health: ", current_health)
	
	
	if current_health <= 0:
		die()

func die():
	print("Enemy Destroyed!")
	queue_free()
