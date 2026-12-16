extends StaticBody3D

@export var ButtonName: String = "E"
@export var ActionName: String = "interact"
@export var Anim: AnimationPlayer
@export var Collision: CollisionShape3D
@export var DoorBase: MeshInstance3D
var opened: bool = false

func Use():
	if not opened:
		opened = true
		Anim.play("Open")
	elif opened:
		opened = false
		Anim.play_backwards("Open")
		
func _physics_process(delta: float) -> void:
	Collision.global_transform = DoorBase.global_transform
