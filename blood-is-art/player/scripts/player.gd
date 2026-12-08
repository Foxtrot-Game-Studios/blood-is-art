extends CharacterBody3D
@onready var player_camera: Camera3D = $SpringArm3D/Camera3D
@onready var spring_arm: SpringArm3D = $SpringArm3D
@onready var weapon: StaticBody3D = $Weapon
@onready var weaponBladeCollision: CollisionShape3D = $Weapon/BladeCollision
@onready var weaponTipCollision: CollisionShape3D = $Weapon/TipCollision
@onready var marker: Marker3D = $Marker3D
@onready var weaponHitBox: Area3D = $Weapon/AttackHitbox
@onready var ground : StaticBody3D = $"../StaticBody3D"

var player_pos: Vector3
var weapon_scene = preload("../scenes/weapon.tscn")

@onready var collision_shape_3d: CollisionShape3D = $CollisionShape3D
@onready var mesh_instance_3d: MeshInstance3D = $MeshInstance3D

@onready var map := $Map
@onready var map_camera := $Map/SubViewportContainer/SubViewport/MapCamera

#inventory 
@onready var inventory_controller = %InventoryController/CanvasLayer/InventoryUI

const SPEED: float = 10.0
const FRICTION: float = 8.0

const JUMP_VELOCITY: float = 5.0
const VELOCITY_CHANGE: float = 5.0

const SPRINT_VELOCITY: float = 7.0
const SPRINT_ACCEL: float = 17.0
const ROLL_HITBOX_HEIGHT: float = 1.0

const CAM_SENS: float = 0.005

var collision_shape_max_height: float
var sprinting: bool = false
var sprint_boost: Vector3 = Vector3.ZERO
var movement_disabled: bool = false

const START_HEALTH: int = 100

var health: int = 100
var max_health: int = 100


func _enter_tree() -> void:
	globals.player = self

func _exit_tree() -> void:
	if globals.player == self:
		globals.player = null

func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	player_pos = global_position
	collision_shape_max_height = collision_shape_3d.shape.height
	

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("map"):
		toggle_map()
	
	if Input.is_action_just_pressed("ui_cancel") and map.visible:
		movement_disabled = false
		map.visible = false
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
		get_viewport().set_input_as_handled()

func _physics_process(delta: float) -> void:
	var input_dir := Input.get_vector("strafe_left", "strafe_right", "forward", "backward")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	if not sprinting:
		if not movement_disabled and direction:
			velocity.x = globals.lerpcap(velocity.x, direction.x * SPEED, VELOCITY_CHANGE * delta)
			velocity.z = globals.lerpcap(velocity.z, direction.z * SPEED, VELOCITY_CHANGE * delta)
		elif is_on_floor():
			velocity.x = globals.lerpcap(velocity.x, 0.0, VELOCITY_CHANGE * delta)
			velocity.z = globals.lerpcap(velocity.z, 0.0, VELOCITY_CHANGE * delta)

	if not movement_disabled and Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
	
	if not sprinting:
		if not movement_disabled and Input.is_action_just_pressed("left_shift"):
			sprinting = true
			sprint_boost = -global_transform.basis.z.normalized() * SPRINT_VELOCITY
		elif collision_shape_3d.shape.height < collision_shape_max_height:
			collision_shape_3d.shape.height = globals.lerpcap(collision_shape_3d.shape.height, collision_shape_max_height, SPRINT_ACCEL * delta)
	
	if sprinting:
		sprint_boost = globals.lerpcap(sprint_boost, Vector3.ZERO, SPRINT_ACCEL * delta)
		
		var new_collision_height = globals.lerpcap(collision_shape_3d.shape.height, ROLL_HITBOX_HEIGHT, SPRINT_ACCEL * delta)
		global_position.y -= collision_shape_3d.shape.height - new_collision_height
		collision_shape_3d.shape.height = new_collision_height
		
		velocity += sprint_boost
		if sprint_boost.is_zero_approx():
			sprinting = false
			sprint_boost = Vector3.ZERO
	
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	if velocity.is_zero_approx():
		velocity.z = 0.0
	
	mesh_instance_3d.mesh.height = collision_shape_3d.shape.height
	
	move_and_slide()

func _input(event: InputEvent) -> void:
	if not movement_disabled and event is InputEventMouseMotion:
		rotation.y -= event.relative.x * CAM_SENS
		spring_arm.rotation.x -= event.relative.y * CAM_SENS
		spring_arm.rotation.x = clamp(spring_arm.rotation.x, -PI/4, PI/3)
		
	if event.is_action_pressed("ui_cancel"):
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	
	if event.is_action_pressed("left_click"):
		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			if not map.visible:
				Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
				get_viewport().set_input_as_handled()
		else:
			weapon.attack()
	
	if not movement_disabled and event.is_action_pressed("drop"):
		dropItem()
		
	if not movement_disabled and event.is_action_pressed("inventory"):
		if inventory_controller.visible == true:
			inventory_controller.visible = false
			Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
		else: 
			inventory_controller.visible = true
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

func dropItem() -> void: #j key
	var space_state: PhysicsDirectSpaceState3D = spring_arm.get_world_3d().direct_space_state #queries collisions

	var drop_distance: float = 3.5 #how far from player
	var forward_dir: Vector3 = -spring_arm.global_transform.basis.z.normalized() # camera location
	var target_pos: Vector3 = spring_arm.global_transform.origin + forward_dir * drop_distance  #end locationvector
	
	# look for obstacles contacting the ray
	var obstacle_params = PhysicsRayQueryParameters3D.new() 
	obstacle_params.collision_mask = 1
	obstacle_params.from = player_camera.global_transform.origin + forward_dir 
	obstacle_params.to = target_pos
	obstacle_params.exclude = [self.get_rid(), weapon.get_rid(), weaponHitBox.get_rid(), ground.get_rid()]
	var obstacle_hit: Dictionary = space_state.intersect_ray(obstacle_params)
	if not obstacle_hit.is_empty():
		print("Cannot drop: path blocked", obstacle_hit.collider.name)
		return

	#find the ground
	var ground_params = PhysicsRayQueryParameters3D.new()
	ground_params.from = target_pos + Vector3.UP * 1.0 # a ray from here 
	ground_params.to = target_pos + Vector3.DOWN * 5.0 #to here
	ground_params.exclude = [self.get_rid(), weapon.get_rid(), weaponHitBox.get_rid()]
	ground_params.collision_mask = 1
	var ground_hit: Dictionary = space_state.intersect_ray(ground_params) # vector where ground is
	if ground_hit.is_empty(): # if there is no ground don't drop
		print("Cannot drop: no ground")
		return

	var dropped_weapon = weapon_scene.instantiate()
	get_tree().current_scene.add_child(dropped_weapon)
	
	var buffer_height: float = 0.2
	var target_ground_pos: Vector3 = ground_hit.position + Vector3(0, buffer_height, 0) * 2.5
	var spawn_air_pos: Vector3 = target_ground_pos + Vector3(0, 1.5, 0)
	
	dropped_weapon.global_position = spawn_air_pos
	
	var target_scale := Vector3(0.5, 0.5, 0.5)
	
	var tween := create_tween().set_parallel(true)
	
	tween.tween_property(dropped_weapon, "global_position", target_ground_pos, 0.5)\
		.set_trans(Tween.TRANS_BOUNCE)\
		.set_ease(Tween.EASE_OUT)
		
	tween.tween_property(dropped_weapon, "scale", target_scale, 0.5)\
		.set_trans(Tween.TRANS_QUAD)\
		.set_ease(Tween.EASE_OUT)

func toggle_map() -> void: 
	if not map.visible:
		movement_disabled = true
		map.visible = true
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	else:
		movement_disabled = false
		map.visible = false
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
		
func hurt(dmg: int):
	print("ow!")
	health -= dmg
	$SpringArm3D/Camera3D/UI/TempHealth.text = "healt: %d/%d" % [health, max_health]


func _on_area_3d_area_entered(area: Area3D) -> void:
	if(area.collision_layer & 16):
		hurt(2)
