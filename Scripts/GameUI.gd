
extends Control

var score: Control
var score_label: Label


func _ready():

	score = get_node_or_null("Score") as Control

	if score == null:
		score = find_child("Score", true, false) as Control

	if score == null:
		push_warning("Score node'u bulunamadı.")
		set_process(false)
		return

	score_label = score.get_node_or_null("ScoreLabel") as Label

	if score_label == null:
		score_label = score.find_child(
			"ScoreLabel", true, false
		) as Label

	if score_label == null:
		push_warning("ScoreLabel bulunamadı.")
		set_process(false)
		return

	await get_tree().process_frame

	if not is_instance_valid(score):
		return

	score.set_anchors_and_offsets_preset(
		Control.PRESET_TOP_LEFT,
		Control.PRESET_MODE_KEEP_SIZE
	)

	score.global_position = Vector2(
		24,
		60 - score.size.y / 2.0
	)


func _process(_delta):

	if is_instance_valid(score_label):
		score_label.text = "x %d" % GameManager.score
