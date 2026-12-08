extends Node3D

var playerInRange = false

func _ready() -> void:
	pass

func _on_area_3d_body_entered(body: Node3D) -> void:
	print("Player detected")
	playerInRange = true
	$Label3D.visible = true

func _on_area_3d_body_exited(body: Node3D) -> void:
	print("Player left")
	playerInRange = false
	$Label3D.visible = false

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and playerInRange == true:
		print("Chest opening")
	
