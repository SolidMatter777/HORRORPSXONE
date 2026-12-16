extends CharacterBody3D

@export var Anim: AnimationPlayer
@export var Camera: Camera3D
@export var StateLabel: Label
@export var Ray: RayCast3D
@export var InteractionLabel: Label
@export var IdleCrosshair: TextureRect
@export var InteractCrosshair: TextureRect
@export var ItemPos: Marker3D
var SPEED: float
var SPRINT_SPEED: float = 6.5
var WALK_SPEED: float = 2.75
var JUMP_VELOCITY: float = 4.5
var SENSITIVITY: float = 0.002
var captured: bool
var StateArray: Array[String] = [
	"Idle",
	"Walking",
	"Sprinting",
	"Air"
]
var State: String


func _ready() -> void:
	Anim.play("headbob")
	State = StateArray[0]
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	captured = true

func _physics_process(delta: float) -> void:
#region movement

	ContinuousStateMachine(delta)
	
	if Input.is_action_pressed("sprint"):
		SPEED = SPRINT_SPEED
	else:
		SPEED = WALK_SPEED
	
	if not is_on_floor():
		velocity += get_gravity() * delta
		State = StateArray[3]

	# Handle jump.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		State = StateArray[3]

	
	var input_dir := Input.get_vector("left", "right", "forward", "backward")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if is_on_floor():
		if direction:
			if SPEED == SPRINT_SPEED:
				State = StateArray[2]
			elif SPEED == WALK_SPEED:
				State = StateArray[1]
			velocity.x = direction.x * SPEED
			velocity.z = direction.z * SPEED
		else:
			State = StateArray[0]
			velocity.x = lerp(velocity.x, direction.x * SPEED, delta * 10)
			velocity.z = lerp(velocity.z, direction.z * SPEED, delta * 10)
	else:
		velocity.x = lerp(velocity.x, direction.x * SPEED, delta * 2)
		velocity.z = lerp(velocity.z, direction.z * SPEED, delta * 2)

	move_and_slide()
#endregion
	
	if Ray.is_colliding():
		var object = Ray.get_collider()
		if object.is_in_group("Interactable"):
			InteractCrosshair.visible = true
			InteractionLabel.text = str("[ ", object.ButtonName, " ]")
			if Input.is_action_just_pressed(object.ActionName):
				object.Use()
		else:
			InteractionLabel.text = ""
			InteractCrosshair.visible = false
	else:
		InteractionLabel.text = ""
		InteractCrosshair.visible = false
		
	ItemPos.global_transform.basis = Camera.global_transform.basis
	
	
	
func _input(event):
	if event is InputEventMouseMotion and captured:
		rotate_y(-event.relative.x * SENSITIVITY)
		Camera.rotate_x(-event.relative.y * SENSITIVITY)
		Camera.rotation.x = clamp(Camera.rotation.x, deg_to_rad(-90), deg_to_rad(90))


func ContinuousStateMachine(delta):
	match State:
		"Idle":
			StateLabel.text = "Idle"
			Anim.speed_scale = 0.5
		"Walking":
			StateLabel.text = "Walking"
			Anim.speed_scale = 1
		"Sprinting":
			StateLabel.text = "Sprinting"
			Anim.speed_scale = 2.5
		"Air":
			StateLabel.text = "Air"
			Anim.speed_scale = 0.25	
