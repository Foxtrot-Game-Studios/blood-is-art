extends CharacterBody3D

@onready var invincibility_timer = $InvincibilityTimer
@onready var self_mesh = $SelfMesh

@onready var attack = $Attack
@onready var attackArea = $Attack/Area3D
@onready var attackTimer = $Attack/AttackCooldown

signal hurt


#func _on_hitbox_body_entered(body: Node3D) -> void:
	#print(body.collision_layer)
	#if(body.collision_layer&3):
		#print("OW OW OW OW")
		#invincibility_timer.start()
		#self_mesh.mesh.material.albedo_color = Color(1.0, 0.0, 0.0, 1.0)



func _on_invincibility_timer_timeout() -> void:
	invincibility_timer.stop()
	self_mesh.mesh.material.albedo_color = Color(1.0, 1.0, 1.0, 1.0)


func _on_hitbox_body_exited(body: Node3D) -> void:
	print("Out")
	print(body.collision_layer)


func _on_hitbox_area_shape_entered(area_rid: RID, area: Area3D, area_shape_index: int, local_shape_index: int) -> void:
	print(area.collision_layer)
	if(area.collision_layer & 4):
		print("OW OW OW OW")
		invincibility_timer.start()
		self_mesh.mesh.material.albedo_color = Color(1.0, 0.0, 0.0, 1.0)
		hurt.emit()
		
func follow(body: CharacterBody3D):
	rotation.y = atan2(position.x-body.global_position.x, position.z-body.global_position.z)
	velocity.x = (body.global_position - global_position).normalized().x
	velocity.z = (body.global_position - global_position).normalized().z
		
func _physics_process(delta: float) -> void:
	move_and_slide()
	if not is_on_floor():
		velocity += get_gravity() * delta
		
#func _process(delta: float) -> void:
	#print(velocity)	

var attackState = "ready"

func _on_area_3d_area_shape_entered(area_rid: RID, area: Area3D, area_shape_index: int, local_shape_index: int) -> void:
		if(area.collision_layer & 8 && attackState == "ready"):
			(attackArea.set_collision_layer_value(5, true))
			attackState = "attacking"
			attackTimer.start()
			attack.mesh.material.albedo_color = Color(1.0, 0.0, 0.0, 1.0)
			

func _on_attack_cooldown_timeout() -> void:
	if(attackState == "attacking"):
		attackState = "cooldown"
		attack.mesh.material.albedo_color = Color(0.0, 0.0, 0.0, 1.0)
		return
	
	if(attackState == "cooldown"):
		attackState = "ready"
		attack.mesh.material.albedo_color = Color(0.215, 0.639, 0.0, 1.0)
		attackTimer.stop()
	
