
extends Control

@export var medium_font: Font
@export var bold_font: Font
@export var story_images: Array[Texture2D]

var current_page: int = 0

var stories = [
	"Lumi, gezegenler arasında seyahat etmeyi ve yeni dünyalar keşfetmeyi seven küçük, meraklı bir uzaylıydı.",

	"Lumi'nin keşfetmek kadar sevdiği bir şey daha vardı: tatlılar! Özellikle de rengârenk donutlar...",

	"Bir gün yolculuğu sırasında şekerlerle kaplı, rengârenk bir gezegen keşfetti. Burası Sweet Orbit'ti!",

	"Gezegene ayak bastığında gözlerine inanamadı. Çikolata tepeleri, şeker ağaçları ve lezzetli donutlar her yerdeydi!",

	"Ancak bu gezegen göründüğü kadar masum değildi. Yaramaz cupcake'ler ve tehlikeli tuzaklar Lumi'nin karşısına çıktı.",

	"Lumi'nin tek bir hedefi vardı: 100 donut toplamak ve evine dönmek! Bu tatlı macerada ona yardım etmeye hazır mısın?"
]

var background: TextureRect
var story_text: Label
var page_number: Label
var back_button: Button
var next_button: Button

var text_tween: Tween
var image_tween: Tween

var brown = Color("#714338")
var cream = Color("#FFF0DC")
var pink = Color("#E87899")


func _ready():
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	create_interface()
	show_page()


func create_interface():

	# Arka plan görseli
	background = TextureRect.new()
	add_child(background)

	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE

	# Hikâye kutusu
	var panel = PanelContainer.new()
	add_child(panel)

	panel.anchor_left = 0.05
	panel.anchor_right = 0.95
	panel.anchor_top = 0.75
	panel.anchor_bottom = 0.97

	var panel_style = create_style(cream, brown, 24)

	panel_style.content_margin_left = 24
	panel_style.content_margin_right = 24
	panel_style.content_margin_top = 10
	panel_style.content_margin_bottom = 10

	panel.add_theme_stylebox_override("panel", panel_style)

	var content = VBoxContainer.new()
	panel.add_child(content)
	content.add_theme_constant_override("separation", 8)

	# Hikâye metni
	story_text = Label.new()
	content.add_child(story_text)

	story_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	story_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	story_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	story_text.size_flags_vertical = Control.SIZE_EXPAND_FILL

	story_text.add_theme_font_size_override("font_size", 24)
	story_text.add_theme_color_override("font_color", brown)

	if medium_font:
		story_text.add_theme_font_override("font", medium_font)

	# Alt butonlar
	var navigation = HBoxContainer.new()
	content.add_child(navigation)
	navigation.add_theme_constant_override("separation", 15)

	back_button = create_button("Geri", false)
	navigation.add_child(back_button)
	back_button.pressed.connect(previous_page)

	page_number = Label.new()
	navigation.add_child(page_number)

	page_number.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page_number.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	page_number.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

	page_number.add_theme_font_size_override("font_size", 21)
	page_number.add_theme_color_override("font_color", brown)

	if bold_font:
		page_number.add_theme_font_override("font", bold_font)

	next_button = create_button("İleri", true)
	navigation.add_child(next_button)
	next_button.pressed.connect(next_page)

	# Ana menüye dönüş
	var menu_button = create_button("Ana Menü", false)
	add_child(menu_button)
	menu_button.position = Vector2(24, 20)
	menu_button.pressed.connect(return_to_menu)


func show_page():

	if current_page < story_images.size():
		background.texture = story_images[current_page]
	else:
		background.texture = null

	# Görsel geçiş efekti
	if image_tween and image_tween.is_running():
		image_tween.kill()

	background.modulate.a = 0.65

	image_tween = create_tween()
	image_tween.tween_property(
		background,
		"modulate:a",
		1.0,
		0.35
	)

	# Harf harf beliren metin
	if text_tween and text_tween.is_running():
		text_tween.kill()

	story_text.text = stories[current_page]
	story_text.visible_ratio = 0.0

	text_tween = create_tween()
	text_tween.tween_property(
		story_text,
		"visible_ratio",
		1.0,
		1.8
	)

	# Sayfa numarası
	page_number.text = "%d / %d" % [
		current_page + 1,
		stories.size()
	]

	back_button.disabled = current_page == 0

	if current_page == stories.size() - 1:
		next_button.text = "Maceraya Başla"
	else:
		next_button.text = "İleri"


func next_page():

	if current_page < stories.size() - 1:
		current_page += 1
		show_page()
	else:
		GameManager.reset_game()
		get_tree().change_scene_to_file(
			"res://Scenes/Levels/Level_01.tscn"
		)


func previous_page():

	if current_page > 0:
		current_page -= 1
		show_page()


func return_to_menu():

	get_tree().change_scene_to_file(
		"res://Scenes/main_menu.tscn"
	)


func create_button(button_text: String, primary: bool) -> Button:

	var button = Button.new()
	button.text = button_text
	button.custom_minimum_size = Vector2(190, 42)

	var button_color = pink if primary else cream
	var text_color = cream if primary else brown

	button.add_theme_font_size_override("font_size", 22)

	if bold_font:
		button.add_theme_font_override("font", bold_font)

	button.add_theme_color_override("font_color", text_color)
	button.add_theme_color_override("font_hover_color", text_color)
	button.add_theme_color_override("font_pressed_color", text_color)

	button.add_theme_stylebox_override(
		"normal", create_style(button_color, brown, 18)
	)

	button.add_theme_stylebox_override(
		"hover", create_style(button_color.lightened(0.12), brown, 18)
	)

	button.add_theme_stylebox_override(
		"pressed", create_style(button_color.darkened(0.08), brown, 18)
	)

	button.add_theme_stylebox_override(
		"disabled", create_style(Color("#E7CEBF"), brown, 18)
	)

	return button


func create_style(fill: Color, border: Color, radius: int) -> StyleBoxFlat:

	var style = StyleBoxFlat.new()

	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(3)
	style.set_corner_radius_all(radius)

	style.content_margin_left = 10
	style.content_margin_right = 10

	return style
