extends Node3D

var spawn_object = preload("res://world/scenes/chest_item.tscn")
var random = RandomNumberGenerator.new()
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
		spawnItem()
	
func getRandomPosition(size) -> Vector3:
	random.randomize()
	var x = random.randf_range(-abs(size/8), abs(size/6))
	var y = (0)
	var z = random.randf_range(-abs(size/4), abs(size/4))
	return Vector3(x,y,z)
	
func spawnItem():
	var itemNumber = random.randfn(5,10)
	for i in range (itemNumber):
		var obj = spawn_object.instantiate()
		obj.position = getRandomPosition(6)
		add_child(obj)
		print("spawning")
