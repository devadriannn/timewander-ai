extends CharacterBody3D

@onready var camera_mount: Node3D = $camera_mount
@onready var visuals: Node3D = $Idle
@onready var animation_player: AnimationPlayer = $Idle/AnimationPlayer

const SPEED = 4.0
const JUMP_VELOCITY = 4.5
const SENSITIVITY = 0.003

var camera_x_rotation: float = 0.0


func _unhandled_input(event):
	if event is InputEventScreenDrag:
		rotate_y(-event.relative.x * SENSITIVITY)

		camera_x_rotation -= event.relative.y * SENSITIVITY
		camera_x_rotation = clamp(camera_x_rotation, deg_to_rad(-45), deg_to_rad(45))
		camera_mount.rotation.x = camera_x_rotation


func _physics_process(delta):

	if not is_on_floor():
		velocity += get_gravity() * delta

	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		animation_player.play("Jump", 0.1)

	var input_dir = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")

	# Camera-relative movement (STABLE VERSION)
	var forward = -transform.basis.z
	var right = transform.basis.x
	var direction = (right * input_dir.x + forward * input_dir.y).normalized()

	if direction.length() > 0:

		# ✅ ROTATE VISUALS PROPERLY (NO LOOK_AT)
		var target_rotation = atan2(direction.x, direction.z)
		visuals.rotation.y = target_rotation

		if is_on_floor():
			if animation_player.current_animation != "Walk" and animation_player.current_animation != "Jump":
				animation_player.play("Walk", 0.2)

		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED

	else:
		if is_on_floor():
			if animation_player.current_animation != "Idle" and animation_player.current_animation != "Jump":
				animation_player.play("Idle", 0.2)

		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)

	move_and_slide()
