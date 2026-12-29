extends Area2D

# Gizli sonun ödülü: bütün cupcake'ler alt edilince ortaya çıkan pasta

@export var required_cupcakes := 8
@export var amplitude := 5.0
@export var frequency := 3.0

@onready var sprite = $Sprite2D
@onready var sparkles = $Sparkles

var time_passed := 0.0
var sprite_start := Vector2.ZERO
var revealed := false
var collected := false


func _ready():
	sprite_start = sprite.position
	hide()


func _process(delta):

	if not revealed:
		if GameManager.cupcakes >= required_cupcakes:
			reveal()
		return

	# Donutlar gibi hafifçe yukarı aşağı süzülür
	time_passed += delta
	sprite.position.y = sprite_start.y + amplitude * sin(frequency * time_passed)


func reveal():

	revealed = true
	scale = Vector2.ZERO
	show()
	sparkles.emitting = true

	AudioManager.level_complete_sfx.play()

	var tween = create_tween()
	tween.tween_property(self, "scale", Vector2(1.25, 1.25), 0.25)
	tween.tween_property(self, "scale", Vector2.ONE, 0.15)


func _physics_process(_delta):

	# Pasta, Lumi tam üstündeyken belirse bile alınabilsin
	if not revealed or collected:
		return

	for body in get_overlapping_bodies():
		if body.is_in_group("Player") and body.movement_enabled:
			collect()
			return


func collect():

	collected = true
	GameManager.cake_collected = true
	AudioManager.coin_pickup_sfx.play()

	var tween = create_tween()
	tween.tween_property(self, "scale", Vector2(1.3, 1.3), 0.1)
	tween.tween_property(self, "scale", Vector2.ZERO, 0.15)
	await tween.finished
	queue_free()
