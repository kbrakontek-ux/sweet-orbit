
extends CharacterBody2D

# --------- VARIABLES ---------- #

@export var move_speed: float = 400
@export var jump_force: float = 650
@export var gravity: float = 30
@export var max_jump_count: int = 2

var jump_count: int = 2

@export_group("Toggle Functions")
@export var double_jump := true

var is_grounded: bool = false
var movement_enabled: bool = true

@onready var player_sprite = $AnimatedSprite2D
@onready var spawn_point = %SpawnPoint
@onready var particle_trails = $ParticleTrails
@onready var death_particles = $DeathParticles


# --------- BUILT-IN FUNCTIONS ---------- #

func _ready():

	# Bölüme başladığımızdaki donut sayısını kaydet
	GameManager.save_level_score()


func _physics_process(_delta):
	movement()


func _process(_delta):
	player_animations()
	flip_player()


# --------- CUSTOM FUNCTIONS ---------- #

func movement():

	# Gravity
	if !is_on_floor():
		velocity.y += gravity
	elif is_on_floor():
		jump_count = max_jump_count

	handle_jumping()

	# Move Player
	var inputAxis = 0.0

	if movement_enabled:
		inputAxis = Input.get_axis("Left", "Right")

	velocity.x = inputAxis * move_speed

	move_and_slide()


func handle_jumping():

	if Input.is_action_just_pressed("Jump") and movement_enabled:

		if is_on_floor() and !double_jump:
			jump()

		elif double_jump and jump_count > 0:
			jump()
			jump_count -= 1


func jump():

	jump_tween()
	AudioManager.jump_sfx.play()
	velocity.y = -jump_force


func player_animations():

	particle_trails.emitting = false

	if is_on_floor():

		if abs(velocity.x) > 0:
			particle_trails.emitting = true
			player_sprite.play("Walk", 1.5)

		else:
			player_sprite.play("Idle")

	else:
		player_sprite.play("Jump")


func flip_player():

	if velocity.x < 0:
		player_sprite.flip_h = true

	elif velocity.x > 0:
		player_sprite.flip_h = false


# --------- TWEEN ANIMATIONS ---------- #

func death_tween():

	if not movement_enabled:
		return

	movement_enabled = false
	velocity = Vector2.ZERO

	set_physics_process(false)

	player_sprite.hide()

	await get_tree().create_timer(0.1).timeout

	# Bu bölümde toplanan donutları sil
	GameManager.restore_level_score()

	# Bölümü yeniden başlat
	get_tree().reload_current_scene()


func respawn_tween():

	var tween = create_tween()

	tween.stop()
	tween.play()

	tween.parallel().tween_property(
		player_sprite,
		"position",
		Vector2(0, -33),
		0.15
	)


func jump_tween():

	var tween = create_tween()

	tween.tween_property(
		self,
		"scale",
		Vector2(0.7, 1.4),
		0.1
	)

	tween.tween_property(
		self,
		"scale",
		Vector2.ONE,
		0.1
	)


# --------- SIGNALS ---------- #

func _on_collision_body_entered(body):

	if body.is_in_group("Traps"):

		AudioManager.death_sfx.play()

		death_particles.emitting = true

		death_tween()
