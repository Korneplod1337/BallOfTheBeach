extends CharacterBody2D

const SPEED = 500.0
const JUMP_VELOCITY = -700.0
const BOUNCE = 0.95
const PLAYER_TRANSFER = 0.55
const MIN_HIT_SPEED = 420.0
const MAX_HIT_SPEED = 1100.0
const HIT_RADIUS = 145.0

@onready var push_area: Area2D = $PushArea


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

	if Input.is_action_just_pressed("p1w") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	var direction := Input.get_axis("p1a", "p1d")
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	move_and_slide()
	_hit_balls()


func _hit_balls() -> void:
	for body in push_area.get_overlapping_bodies():
		if body is RigidBody2D:
			_bounce_ball(body)


func _bounce_ball(ball: RigidBody2D) -> void:
	var to_ball := ball.global_position - global_position
	var dist := to_ball.length()
	var normal := to_ball / dist if dist > 0.01 else Vector2.UP

	# Раздвигаем, чтобы мяч не «залипал» в игроке
	if dist < HIT_RADIUS:
		ball.global_position = global_position + normal * HIT_RADIUS

	var rel_vel := ball.linear_velocity - velocity
	var approach := rel_vel.dot(normal)
	# Только когда мяч движется на игрока — иначе не мешаем полёту
	if approach >= 0.0:
		return

	ball.linear_velocity -= (1.0 + BOUNCE) * approach * normal
	ball.linear_velocity += velocity * PLAYER_TRANSFER

	var speed := ball.linear_velocity.length()
	if speed < MIN_HIT_SPEED:
		ball.linear_velocity = normal * MIN_HIT_SPEED + velocity * PLAYER_TRANSFER
		speed = ball.linear_velocity.length()
	if speed > MAX_HIT_SPEED:
		ball.linear_velocity *= MAX_HIT_SPEED / speed
