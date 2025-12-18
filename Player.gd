extends CharacterBody3D

const SPEED= 5.0
const JUMP_VELOCITY = 4.5

var gravity = ProjectSettings.get_setting("physics/3d/default_gravity")

@onready var spring_arm = $SpringArm3D

var current_state = 0

@onready var anim_player = $Bean/AnimationPlayer

@rpc("call_local")
func attack():
	current_state = 1
	anim_player.play("Attack")
	
	await anim_player.animation_finished
	current_state = 0
	anim_player.play("Idle")

@rpc("any_peer", "call_local")
func receive_damage(amount):
	if multiplayer.is_server():
		$HealthManager.TakeDamage(amount)

func _enter_tree() -> void:
	set_multiplayer_authority(name.to_int())

func _ready() -> void:
	if is_multiplayer_authority():
		$SpringArm3D/Camera3D.make_current()
	else:
		$SpringArm3D/Camera3D.current = false

func _physics_process(delta: float):
	if not is_multiplayer_authority():
		return
	
	if not is_on_floor():
		velocity.y -= gravity * delta
		
	if Input.is_action_just_pressed("attack") and current_state == 0:
		attack.rpc()
		velocity.x = 0
		velocity.z = 0
		return
		
	if current_state == 0:
		
		if Input.is_action_just_pressed("jump") and is_on_floor():
			velocity.y = JUMP_VELOCITY
			
		var input_dir = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
		
		var direction = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
		
		direction = (spring_arm.transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
		
		direction.y = 0
		direction = direction.normalized()
		
		if direction:
			velocity.x = direction.x * SPEED
			velocity.z = direction.z * SPEED
			
			look_at(global_position + direction, Vector3.UP)
		else:
			velocity.x = move_toward(velocity.x, 0, SPEED)
			velocity.z = move_toward(velocity.z, 0, SPEED)
			
	move_and_slide()
	
func _unhandled_input(event: InputEvent):
	if event is InputEventMouseMotion:
		spring_arm.rotate_y(-event.relative.x * 0.005)
		#spring_arm.rotate_x(-event.relative.y * 0.005)
		#spring_arm.rotation.x = clamp(spring_arm.rotation.x, -PI/4, PI/4)


func _on_hitbox_body_entered(body: Node3D) -> void:
	if current_state != 1: return
	if body == self: return
	if not is_multiplayer_authority(): return
	
	print("Hitbox TOUCHED!!!!")
	if body.has_method("receive_damage"):
		print("DAMAGE!!!")
		body.receive_damage.rpc_id(1,10)
	
