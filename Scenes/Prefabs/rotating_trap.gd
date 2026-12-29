extends StaticBody2D

@export var rotation_speed: float = 180.0

func _ready():
	add_to_group("Traps")

func _process(delta):
	$Sprite2D.rotation_degrees += rotation_speed * delta
