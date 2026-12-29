extends CharacterBody2D

@export var speed: float = 70.0
@export var gravity: float = 1800.0
@export var bounce_force: float = 450.0

var direction = 1
var is_dead = false

@onready var sprite = $AnimatedSprite2D
@onready var ray = $RayCast2D
@onready var hitbox = $Hitbox

func _ready():
	sprite.play("walk")
	hitbox.body_entered.connect(_on_hitbox_body_entered)

func _physics_process(delta):
	if is_dead:
		return

	if not is_on_floor():
		velocity.y += gravity * delta

	ray.position.x = 32 * direction
	ray.force_raycast_update()

	if is_on_floor():
		if not ray.is_colliding() or is_on_wall():
			direction *= -1

	velocity.x = direction * speed
	sprite.flip_h = direction < 0

	move_and_slide()

func _on_hitbox_body_entered(body):
	if is_dead or not body.is_in_group("Player"):
		return

	if not body.movement_enabled:
		return

	if body.velocity.y >= 0 and body.global_position.y < global_position.y - 5:
		body.velocity.y = -bounce_force
		die()
	else:
		AudioManager.death_sfx.play()
		body.death_particles.emitting = true
		body.death_tween()

func die():
	is_dead = true
	GameManager.add_cupcake()
	velocity = Vector2.ZERO

	$CollisionShape2D.set_deferred("disabled", true)
	hitbox.set_deferred("monitoring", false)

	sprite.play("death")
	await sprite.animation_finished
	queue_free()
