extends Control

# Oyunun final ekranı: önce video oynar, sonra üstünde yazı ve buton belirir.

const TOTAL_CUPCAKES := 8
const PANEL_TIME := 11.5   # Videoda son sahnenin bittiği saniye

@export var bold_font: Font
@export var medium_font: Font
@export var cake_texture: Texture2D

var brown = Color("#714338")
var cream = Color("#FFF0DC")
var pink = Color("#E87899")

var video: VideoStreamPlayer
var overlay: ColorRect
var skip_button: Button
var music: AudioStreamPlayer
var panel_shown := false


func _ready():
	music = AudioManager.get_node_or_null("Music")

	if music:
		music.stream_paused = true

	create_interface()

	video.play()


func _process(_delta):
	if not panel_shown and video.stream_position >= PANEL_TIME:
		show_panel()


func create_interface():

	video = $Video
	video.finished.connect(_on_video_finished)

	skip_button = create_button("Geç", false)
	add_child(skip_button)
	skip_button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	skip_button.offset_left = -144
	skip_button.offset_right = -24
	skip_button.offset_top = 24
	skip_button.offset_bottom = 70
	skip_button.pressed.connect(show_panel)

	overlay = ColorRect.new()
	add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.color = Color(0.17, 0.06, 0.05, 0.45)
	overlay.hide()

	var center = CenterContainer.new()
	overlay.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var panel = PanelContainer.new()
	center.add_child(panel)
	panel.custom_minimum_size = Vector2(860, 0)

	var panel_style = create_style(cream, brown, 32, 4)
	panel_style.content_margin_left = 48
	panel_style.content_margin_right = 48
	panel_style.content_margin_top = 32
	panel_style.content_margin_bottom = 36
	panel.add_theme_stylebox_override("panel", panel_style)

	var box = VBoxContainer.new()
	panel.add_child(box)
	box.add_theme_constant_override("separation", 16)

	var defeated = GameManager.cupcakes
	var message = "Oyundaki bütün cupcake'leri alt edersen\nseni bambaşka, çok tatlı bir sürpriz bekliyor.\nTekrar oynamaya ne dersin?"

	var title = "Tebrikler! 100 donut topladın."

	if GameManager.cake_collected:
		title = "Gizli sonu buldun!"
		message = "100 donut topladın, bütün cupcake'leri alt ettin\nve sürpriz pastayı kaptın. Lumi'nin en tatlı günü!"
		add_cake(box)
	elif defeated >= TOTAL_CUPCAKES:
		message = "Bütün cupcake'leri de alt ettin ama 5. bölümde\nbeliren sürpriz pastayı almayı unuttun!\nTekrar oynamaya ne dersin?"

	add_label(box, title, 52, pink, bold_font)
	add_label(box, message, 30, brown, medium_font)
	add_label(
		box,
		"Alt ettiğin cupcake: %d / %d" % [defeated, TOTAL_CUPCAKES],
		32, brown, bold_font
	)

	var again = create_button("Tekrar Oyna", true)
	again.custom_minimum_size = Vector2(320, 68)
	again.add_theme_font_size_override("font_size", 32)
	again.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	again.pressed.connect(return_to_menu)
	box.add_child(again)


func show_panel():

	if panel_shown:
		return

	panel_shown = true
	skip_button.hide()

	# "Geç" denirse videonun son sahnesine atla
	if video.stream_position < PANEL_TIME:
		video.stream_position = PANEL_TIME

	overlay.modulate.a = 0.0
	overlay.show()

	var tween = create_tween()
	tween.tween_property(overlay, "modulate:a", 1.0, 0.5)


func _on_video_finished():

	show_panel()

	if music:
		music.stream_paused = false


func return_to_menu():

	if music:
		music.stream_paused = false

	GameManager.reset_game()
	get_tree().change_scene_to_file("res://Scenes/main_menu.tscn")


func add_cake(box: VBoxContainer):

	var cake = TextureRect.new()
	cake.texture = cake_texture
	cake.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	cake.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	cake.custom_minimum_size = Vector2(0, 190)
	box.add_child(cake)


func add_label(
	box: VBoxContainer, text: String, size: int, color: Color, font: Font
):

	var label = Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)

	if font:
		label.add_theme_font_override("font", font)

	box.add_child(label)


func create_button(button_text: String, primary: bool) -> Button:

	var button = Button.new()
	button.text = button_text
	button.custom_minimum_size = Vector2(120, 46)
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	var fill = pink if primary else cream
	var text_color = cream if primary else brown

	button.add_theme_font_size_override("font_size", 24)

	if bold_font:
		button.add_theme_font_override("font", bold_font)

	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		button.add_theme_color_override(state, text_color)

	button.add_theme_stylebox_override("normal", create_style(fill, brown, 20, 3))
	button.add_theme_stylebox_override("hover", create_style(fill.lightened(0.12), brown, 20, 3))
	button.add_theme_stylebox_override("pressed", create_style(fill.darkened(0.08), brown, 20, 3))
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())

	return button


func create_style(fill: Color, border: Color, radius: int, width: int) -> StyleBoxFlat:

	var style = StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(width)
	style.set_corner_radius_all(radius)
	style.content_margin_left = 16
	style.content_margin_right = 16

	return style
