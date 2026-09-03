extends CharacterBody2D

const SPEED = 500.0
const JUMP_VELOCITY = -700.0
var push_force = 120.0

@onready var push_area = $PushArea  # Area2D с CollisionShape2D

func _physics_process(delta: float) -> void:
	# Гравитация
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Прыжок
	if Input.is_action_just_pressed("p1w") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Горизонтальное движение
	var direction := Input.get_axis("p1a", "p1d")
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	move_and_slide()

	# Толкаем мячи через Area2D
	for body in push_area.get_overlapping_bodies():
		if body is RigidBody2D:
			var dir = (body.global_position - global_position).normalized()
			# Добавляем скорость игрока для более естественного толчка
			var impulse = dir * push_force + velocity * 0.5
			body.apply_central_impulse(impulse)
