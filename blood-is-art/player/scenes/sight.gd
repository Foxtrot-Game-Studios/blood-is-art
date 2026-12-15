extends RayCast3D
var destination: Vector3
var grappling = false
@onready var player = $"../../.."

func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("grapple"):
		if is_colliding():
			if get_collider().is_in_group("grapplePoints"):
				print("grappled")
				destination = get_collision_point()
				grappling = true

	if grappling:
		var distance_to_target = player.global_position.distance_to(destination)

		if distance_to_target > 0.5:
			var direction = (destination - player.global_position).normalized()
			player.velocity = direction * 10

			player.move_and_slide()

			# Stop grappling if player collides with something
			if player.get_slide_collision_count() > 0:
				grappling = false
				player.velocity = Vector3.ZERO

		else:
			grappling = false
			player.velocity = Vector3.ZERO
