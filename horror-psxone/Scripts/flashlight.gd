extends StaticBody3D

@export var ButtonName: String = "E"
@export var ActionName: String = "interact"
@export var Player: CharacterBody3D

func Use():
	global_transform = Player.ItemPos.global_transform
	reparent(Player.ItemPos)
