extends CharacterBody2D

const SPEED = 500.0
const JUMP_VELOCITY = -700.0
var push_force = 80.0

# Флаг для прыжка
var can_jump = false

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Проверяем, можем ли прыгать (только если действительно на полу)
	can_jump = is_on_floor()
	
	# Handle jump.
	if Input.is_action_just_pressed("p2w") and can_jump:
		velocity.y = JUMP_VELOCITY
		# Небольшая задержка чтобы не прыгнуть сразу после толчка мяча
		await get_tree().create_timer(0.05).timeout

	var direction := Input.get_axis("p2a", "p2d")
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
	
	move_and_slide()
	
	# Толкаем мячи после перемещения
	push_balls()

func push_balls():
	# Получаем все объекты, с которыми столкнулся игрок
	for i in range(get_slide_collision_count()):
		var collision = get_slide_collision(i)
		var collider = collision.get_collider()
		
		# Проверяем, что это RigidBody2D
		if collider is RigidBody2D:
			# Вычисляем нормаль столкновения, чтобы толкать мяч в правильном направлении
			var normal = collision.get_normal()
			
			# Если мяч сверху - толкаем в сторону, а не вверх
			if normal.y < -0.5:  # Столкновение сверху
				# Толкаем в сторону движения игрока
				var horizontal_push = Vector2(velocity.x * 0.5, 0)
				if horizontal_push.length() < 10:
					horizontal_push = Vector2(sign(velocity.x) * 50, 0) if velocity.x != 0 else Vector2(50, 0)
				collider.apply_central_impulse(horizontal_push)
			else:
				# Обычный толчок
				var push_direction = normal
				collider.apply_central_impulse(push_direction * push_force)
