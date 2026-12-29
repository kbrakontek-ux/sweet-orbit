
extends Node

var ui: Control
var pause_button: Button
var overlay: ColorRect

var pause_page: VBoxContainer
var settings_page: VBoxContainer
var confirm_page: VBoxContainer

var music_slider: HSlider
var sfx_slider: HSlider

var paused_by_menu: bool = false
var in_level: bool = false

var cream = Color("#FFF0DF")
var brown = Color("#754436")
var pink = Color("#ED789E")


func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	create_interface()


func _process(_delta):
	var scene = get_tree().current_scene
	var playing = false

	if scene:
		playing = scene.scene_file_path.begins_with(
			"res://Scenes/Levels/"
		)

	if playing != in_level:
		in_level = playing
		ui.visible = playing

		if not playing and paused_by_menu:
			resume_game()


func _input(event):
	if not in_level:
		return

	if event.is_action_pressed("ui_cancel") and not event.is_echo():

		if paused_by_menu:
			if settings_page.visible or confirm_page.visible:
				show_pause_page()
			else:
				resume_game()
		else:
			pause_game()

		get_viewport().set_input_as_handled()


func create_interface():

	var layer = CanvasLayer.new()
	layer.layer = 20
	add_child(layer)

	ui = Control.new()
	layer.add_child(ui)
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.theme = create_candy_theme()

	# Sağ üstteki duraklatma butonu
	pause_button = create_button("II", pause_game)
	ui.add_child(pause_button)

	pause_button.set_anchors_and_offsets_preset(
		Control.PRESET_TOP_RIGHT
	)

	pause_button.offset_left = -70
	pause_button.offset_right = -20
	# Dikeyde donut sayacıyla aynı hizada
	pause_button.offset_top = 27
	pause_button.offset_bottom = 87

	pause_button.add_theme_font_size_override("font_size", 28)
	pause_button.tooltip_text = "Oyunu Duraklat"

	# Karartılmış arka plan
	overlay = ColorRect.new()
	ui.add_child(overlay)

	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.color = Color(0, 0, 0, 0.40)

	var center = CenterContainer.new()
	overlay.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var panel = PanelContainer.new()
	center.add_child(panel)
	panel.custom_minimum_size = Vector2(420, 0)

	var panel_style = candy_style(
		cream, brown, 26, 3
	)

	panel_style.content_margin_left = 24
	panel_style.content_margin_right = 24
	panel_style.content_margin_top = 20
	panel_style.content_margin_bottom = 20

	panel.add_theme_stylebox_override("panel", panel_style)

	var pages = VBoxContainer.new()
	panel.add_child(pages)

	# Duraklatma menüsü
	pause_page = VBoxContainer.new()
	pages.add_child(pause_page)
	pause_page.add_theme_constant_override("separation", 14)

	add_title(pause_page, "Oyun Duraklatıldı")

	pause_page.add_child(
		create_button("Devam Et", resume_game)
	)

	pause_page.add_child(
		create_button("Ayarlar", open_settings)
	)

	pause_page.add_child(
		create_button("Ana Menü", open_confirmation)
	)

	# Ayarlar menüsü
	settings_page = VBoxContainer.new()
	pages.add_child(settings_page)
	settings_page.add_theme_constant_override("separation", 14)

	add_title(settings_page, "Ayarlar")

	music_slider = add_volume_slider(
		settings_page, "Müzik", "Music"
	)

	sfx_slider = add_volume_slider(
		settings_page, "Ses Efektleri", "SFX"
	)

	settings_page.add_child(
		create_button("Geri Dön", show_pause_page)
	)

	# Ana menüye dönme onayı
	confirm_page = VBoxContainer.new()
	pages.add_child(confirm_page)
	confirm_page.add_theme_constant_override("separation", 14)

	add_title(confirm_page, "Emin misin?")

	var warning = Label.new()
	warning.text = "Ana menüye dönersen mevcut ilerlemen sıfırlanacak."
	warning.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	warning.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	warning.custom_minimum_size.x = 350
	warning.add_theme_font_size_override("font_size", 22)
	confirm_page.add_child(warning)

	confirm_page.add_child(
		create_button("Ana Menüye Dön", return_to_menu)
	)

	confirm_page.add_child(
		create_button("Vazgeç", show_pause_page)
	)

	settings_page.hide()
	confirm_page.hide()
	overlay.hide()
	ui.hide()


func pause_game():

	if not in_level or get_tree().paused:
		return

	paused_by_menu = true
	get_tree().paused = true

	pause_button.hide()
	overlay.show()
	show_pause_page()


func resume_game():

	paused_by_menu = false
	overlay.hide()
	pause_button.show()

	get_tree().paused = false


func show_pause_page():

	pause_page.show()
	settings_page.hide()
	confirm_page.hide()


func open_settings():

	pause_page.hide()
	confirm_page.hide()
	settings_page.show()

	refresh_slider(music_slider, "Music")
	refresh_slider(sfx_slider, "SFX")


func open_confirmation():

	pause_page.hide()
	settings_page.hide()
	confirm_page.show()


func return_to_menu():

	resume_game()
	ui.hide()

	GameManager.reset_game()

	get_tree().change_scene_to_file(
		"res://Scenes/main_menu.tscn"
	)


func add_volume_slider(
	box: VBoxContainer,
	title: String,
	bus_name: String
) -> HSlider:

	var label = Label.new()
	label.text = title
	label.add_theme_font_size_override("font_size", 24)
	box.add_child(label)

	var slider = HSlider.new()
	slider.min_value = 0
	slider.max_value = 100
	slider.step = 1

	box.add_child(slider)

	slider.value_changed.connect(func(value):

		var index = AudioServer.get_bus_index(bus_name)

		if index == -1:
			return

		AudioServer.set_bus_mute(index, value == 0)

		AudioServer.set_bus_volume_db(
			index,
			linear_to_db(maxf(value / 100.0, 0.0001))
		)
	)

	return slider


func refresh_slider(slider: HSlider, bus_name: String):

	var index = AudioServer.get_bus_index(bus_name)

	if index == -1:
		slider.editable = false
		return

	slider.editable = true

	if AudioServer.is_bus_mute(index):
		slider.set_value_no_signal(0)
	else:
		slider.set_value_no_signal(
			db_to_linear(
				AudioServer.get_bus_volume_db(index)
			) * 100
		)


func add_title(box: VBoxContainer, title: String):

	var label = Label.new()
	label.text = title
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 32)
	box.add_child(label)


func create_button(button_text: String, action: Callable) -> Button:

	var button = Button.new()
	button.text = button_text
	button.custom_minimum_size = Vector2(0, 46)
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	button.pressed.connect(action)

	return button


func create_candy_theme() -> Theme:

	var candy_theme = Theme.new()

	candy_theme.default_font = preload(
		"res://Assets/Fonts/BalooDa2-Bold.ttf"
	)

	candy_theme.default_font_size = 22

	candy_theme.set_color("font_color", "Label", brown)

	candy_theme.set_stylebox(
		"normal", "Button",
		candy_style(pink, brown, 16, 3)
	)

	candy_theme.set_stylebox(
		"hover", "Button",
		candy_style(Color("#FF96B5"), brown, 16, 3)
	)

	candy_theme.set_stylebox(
		"pressed", "Button",
		candy_style(Color("#D95F87"), brown, 16, 3)
	)

	candy_theme.set_color("font_color", "Button", cream)
	candy_theme.set_color("font_hover_color", "Button", cream)
	candy_theme.set_color("font_pressed_color", "Button", cream)

	candy_theme.set_stylebox(
		"slider", "HSlider",
		candy_style(Color("#E7C4B0"), Color("#E7C4B0"), 10, 0)
	)

	candy_theme.set_stylebox(
		"grabber_area", "HSlider",
		candy_style(pink, pink, 10, 0)
	)

	candy_theme.set_stylebox(
		"grabber_area_highlight", "HSlider",
		candy_style(Color("#FF96B5"), pink, 10, 0)
	)

	return candy_theme


func candy_style(
	bg: Color, border: Color, radius: int, width: int
) -> StyleBoxFlat:

	var style = StyleBoxFlat.new()

	style.bg_color = bg
	style.border_color = border
	style.set_border_width_all(width)
	style.set_corner_radius_all(radius)

	style.content_margin_left = 10
	style.content_margin_right = 10
	style.content_margin_top = 6
	style.content_margin_bottom = 6

	return style
