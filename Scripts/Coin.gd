extends Area2D

@export var amplitude := 4
@export var frequency := 5
@export var is_key := false

var time_passed = 0.0
var initial_position := Vector2.ZERO
var collected := false

func _ready():
	initial_position = position
	
	if is_key:
		add_to_group("Keys")
	else:
		add_to_group("Donuts")

func _process(delta):
	coin_hover(delta)
	
	if is_key:
		if get_tree().get_node_count_in_group("Donuts") > 0:
			modulate = Color(1, 1, 1, 0.35)
		else:
			modulate = Color(1, 1, 1, 1)

func coin_hover(delta):
	time_passed += delta
	position.y = initial_position.y + amplitude * sin(frequency * time_passed)

func _on_body_entered(body):
	if not body.is_in_group("Player") or collected:
		return
	
	if is_key:
		if get_tree().get_node_count_in_group("Donuts") > 0:
			return
		remove_from_group("Keys")
	else:
		remove_from_group("Donuts")
		GameManager.add_score()
	
	collected = true
	AudioManager.coin_pickup_sfx.play()
	
	var tween = create_tween()
	tween.tween_property(self, "scale", Vector2.ZERO, 0.1)
	await tween.finished
	queue_free()
