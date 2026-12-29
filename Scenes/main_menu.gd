
extends Control

var settings_overlay: ColorRect
var button_layer: Control


func _ready():
	get_tree().paused = false

	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	# Arka planı ekran boyutuna uyarla
	var menu_background = get_node_or_null("TextureRect")

	if menu_background is TextureRect:
		menu_background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		menu_background.stretch_mode = TextureRect.STRETCH_SCALE

		menu_background.set_anchors_and_offsets_preset(
			Control.PRESET_FULL_RECT
		)

		menu_background.mouse_filter = Control.MOUSE_FILTER_IGNORE

	# Butonlar için ayrı katman
	button_layer = Control.new()
	add_child(button_layer)

	button_layer.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)

	button_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE

	setup_audio()

	create_button(0.45, 0.58, oyuna_basla)
	create_button(0.59, 0.71, hikayeyi_ac)
	create_button(0.73, 0.85, ayarlari_ac)

	create_settings_panel()


func create_button(top: float, bottom: float, action: Callable):

	var button = Button.new()
	button_layer.add_child(button)

	button.anchor_left = 0.34
	button.anchor_right = 0.66
	button.anchor_top = top
	button.anchor_bottom = bottom

	button.offset_left = 0
	button.offset_right = 0
	button.offset_top = 0
	button.offset_bottom = 0

	button.mouse_filter = Control.MOUSE_FILTER_STOP
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	# Görünmez fakat tıklanabilir butonlar
	button.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	button.add_theme_stylebox_override("hover", StyleBoxEmpty.new())
	button.add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())

	button.pressed.connect(action)


func oyuna_basla():
	GameManager.reset_game()
	get_tree().change_scene_to_file("res://Scenes/Levels/Level_01.tscn")


func hikayeyi_ac():
	get_tree().change_scene_to_file("res://Scenes/story.tscn")


func ayarlari_ac():
	settings_overlay.show()


func setup_audio():

	for bus_name in ["Music", "SFX"]:
		if AudioServer.get_bus_index(bus_name) == -1:
			AudioServer.add_bus()
			AudioServer.set_bus_name(
				AudioServer.bus_count - 1,
				bus_name
			)

	for player in AudioManager.get_children():
		if player is AudioStreamPlayer:
			if player.name == "Music":
				player.bus = "Music"
			else:
				player.bus = "SFX"


func create_settings_panel():

	settings_overlay = ColorRect.new()
	add_child(settings_overlay)

	settings_overlay.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)

	settings_overlay.color = Color(0, 0, 0, 0.35)
	settings_overlay.mouse_filter = Control.MOUSE_FILTER_STOP

	var panel = PanelContainer.new()
	settings_overlay.add_child(panel)

	apply_candy_theme(panel)

	panel.anchor_left = 0.27
	panel.anchor_right = 0.73
	panel.anchor_top = 0.23
	panel.anchor_bottom = 0.77

	var style = StyleBoxFlat.new()

	style.bg_color = Color("#FFF0DF")
	style.border_color = Color("#754436")
	style.set_border_width_all(3)
	style.set_corner_radius_all(24)

	style.content_margin_left = 28
	style.content_margin_right = 28
	style.content_margin_top = 20
	style.content_margin_bottom = 20

	panel.add_theme_stylebox_override("panel", style)

	var box = VBoxContainer.new()
	panel.add_child(box)
	box.add_theme_constant_override("separation", 18)

	var title = Label.new()
	title.text = "Ayarlar"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 36)
	title.add_theme_color_override("font_color", Color("#754436"))

	box.add_child(title)

	add_volume_slider(box, "Müzik", "Music")
	add_volume_slider(box, "Ses Efektleri", "SFX")

	var back = Button.new()
	back.text = "Geri Dön"
	back.custom_minimum_size = Vector2(0, 48)
	back.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	box.add_child(back)

	back.pressed.connect(func():
		settings_overlay.hide()
	)

	settings_overlay.hide()


func add_volume_slider(
	box: VBoxContainer,
	title: String,
	bus_name: String
):

	var bus_index = AudioServer.get_bus_index(bus_name)

	var label = Label.new()
	label.text = title

	label.add_theme_color_override(
		"font_color", Color("#754436")
	)

	label.add_theme_font_size_override("font_size", 24)

	box.add_child(label)

	var slider = HSlider.new()

	slider.min_value = 0
	slider.max_value = 100
	slider.step = 1

	if AudioServer.is_bus_mute(bus_index):
		slider.value = 0
	else:
		slider.value = db_to_linear(
			AudioServer.get_bus_volume_db(bus_index)
		) * 100

	box.add_child(slider)

	slider.value_changed.connect(func(value):

		AudioServer.set_bus_mute(
			bus_index,
			value == 0
		)

		AudioServer.set_bus_volume_db(
			bus_index,
			linear_to_db(maxf(value / 100.0, 0.0001))
		)
	)


func apply_candy_theme(panel: PanelContainer):

	var candy_theme = Theme.new()

	candy_theme.default_font = preload(
		"res://Assets/Fonts/BalooDa2-Bold.ttf"
	)

	candy_theme.default_font_size = 24

	candy_theme.set_stylebox(
		"normal", "Button",
		candy_style("#ED789E", "#754436", 16, 3)
	)

	candy_theme.set_stylebox(
		"hover", "Button",
		candy_style("#FF96B5", "#754436", 16, 3)
	)

	candy_theme.set_stylebox(
		"pressed", "Button",
		candy_style("#D95F87", "#754436", 16, 3)
	)

	candy_theme.set_stylebox(
		"focus", "Button", StyleBoxEmpty.new()
	)

	candy_theme.set_color(
		"font_color", "Button", Color("#FFF0DF")
	)

	candy_theme.set_color(
		"font_hover_color", "Button", Color("#FFF0DF")
	)

	candy_theme.set_color(
		"font_pressed_color", "Button", Color("#FFF0DF")
	)

	candy_theme.set_stylebox(
		"slider", "HSlider",
		candy_style("#E7C4B0", "#E7C4B0", 10, 0)
	)

	candy_theme.set_stylebox(
		"grabber_area", "HSlider",
		candy_style("#ED789E", "#ED789E", 10, 0)
	)

	candy_theme.set_stylebox(
		"grabber_area_highlight", "HSlider",
		candy_style("#FF96B5", "#FF96B5", 10, 0)
	)

	panel.theme = candy_theme


func candy_style(
	bg: String,
	border: String,
	radius: int,
	width: int
):

	var style = StyleBoxFlat.new()

	style.bg_color = Color(bg)
	style.border_color = Color(border)

	style.set_corner_radius_all(radius)
	style.set_border_width_all(width)

	style.content_margin_top = 6
	style.content_margin_bottom = 6

	return style
