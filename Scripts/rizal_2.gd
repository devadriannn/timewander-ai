extends CharacterBody3D

const SPEED := 0.5
const MAX_DISTANCE := 1.5 # 5 feet
const CHANGE_TIME := 2.5

var start_position: Vector3
var move_direction := Vector3.ZERO
var timer := 0.0
var gravity = ProjectSettings.get_setting("physics/3d/default_gravity")

func _ready():
	start_position = global_transform.origin
	_pick_random_direction()

func _physics_process(delta):
	# gravity (required)
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = 0

	timer += delta
	if timer >= CHANGE_TIME:
		_pick_random_direction()
		timer = 0.0

	velocity.x = move_direction.x * SPEED
	velocity.z = move_direction.z * SPEED

	move_and_slide()
	_limit_area()

func _pick_random_direction():
	move_direction = Vector3(
		randf_range(-1.0, 1.0),
		0,
		randf_range(-1.0, 1.0)
	).normalized()

func _limit_area():
	var pos = global_transform.origin
	if pos.distance_to(start_position) > MAX_DISTANCE:
		move_direction = (start_position - pos).normalized()
