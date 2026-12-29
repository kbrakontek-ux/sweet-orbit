extends Area2D

@export var next_scene: PackedScene

var transitioning := false

func _on_body_entered(body):
	if not body.is_in_group("Player") or transitioning:
		return

	if not body.movement_enabled:
		return

	if get_tree().get_node_count_in_group("Donuts") > 0:
		return

	if get_tree().get_node_count_in_group("Keys") > 0:
		return

	transitioning = true
	body.movement_enabled = false

	AudioManager.level_complete_sfx.play()
	# Sonraki bölüm yoksa oyun bitmiştir, final ekranını aç
	if next_scene == null:
		get_tree().change_scene_to_file("res://Scenes/ending.tscn")
		return

	SceneTransition.load_scene(next_scene)
