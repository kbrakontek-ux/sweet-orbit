
extends Node

var player: AudioStreamPlayer


func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS

	# Duraklatıldığında müzik devam etsin
	var music = AudioManager.get_node_or_null("Music")

	if music is AudioStreamPlayer:
		music.process_mode = Node.PROCESS_MODE_ALWAYS

	# Buton sesi
	player = AudioStreamPlayer.new()
	add_child(player)

	player.process_mode = Node.PROCESS_MODE_ALWAYS

	player.stream = preload(
		"res://Assets/Sound/button.wav"
	)

	player.volume_db = -5
	player.max_polyphony = 4

	get_tree().node_added.connect(connect_button)

	connect_existing_buttons(get_tree().root)


func connect_existing_buttons(node: Node):

	connect_button(node)

	for child in node.get_children():
		connect_existing_buttons(child)


func connect_button(node: Node):

	if node is BaseButton:

		if not node.button_down.is_connected(play_click):
			node.button_down.connect(play_click)


func play_click():

	if AudioServer.get_bus_index("SFX") != -1:
		player.bus = "SFX"

	player.play()
