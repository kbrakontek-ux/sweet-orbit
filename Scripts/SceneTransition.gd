extends CanvasLayer

@onready var scene_transition_anim = $SceneTransitionAnim
@onready var dissolve_rect = $DissolveRect
@onready var video_player = $VideoStreamPlayer

enum state {FADE, SCALE}
@export var transition_type: state

var transitioning := false

func _ready():
	dissolve_rect.hide()
	video_player.hide()
	video_player.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func load_scene(target_scene: PackedScene):
	if transitioning or target_scene == null:
		return

	transitioning = true

	match transition_type:
		state.FADE:
			await transition_animation("fade", target_scene)
		state.SCALE:
			await transition_animation("scale", target_scene)

	transitioning = false

func transition_animation(animation_name: String, scene: PackedScene):
	scene_transition_anim.play(animation_name)
	await scene_transition_anim.animation_finished

	video_player.show()
	video_player.play()
	await video_player.finished

	get_tree().change_scene_to_packed(scene)
	await get_tree().scene_changed

	video_player.hide()

	scene_transition_anim.play_backwards(animation_name)
	await scene_transition_anim.animation_finished
