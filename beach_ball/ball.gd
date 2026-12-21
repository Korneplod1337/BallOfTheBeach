class_name BeachBall
extends CharacterBody2D

signal landed(x: float)
signal stalled
signal struck

const RADIUS := 28.0
const GRAVITY := 950.0
const MAX_SPEED := 1080.0

var in_play := false
var _net_rest_time := 0.0
var _spin := 0.0


func place(at: Vector2) -> void:
	position = at
	velocity = Vector2.ZERO
	in_play = false
	_net_rest_time = 0.0
	_spin = 0.0
	queue_redraw()


func serve(direction: float) -> void:
	velocity = Vector2(350.0 * direction, -325.0)
	in_play = true


func _physics_process(delta: float) -> void:
	if not in_play:
		return

	velocity.y += GRAVITY * delta
	velocity = velocity.limit_length(MAX_SPEED)
	var time_left := delta
	var rests_on_net := false
	for _contact in range(4):
		var motion := velocity * time_left
		if motion.length_squared() < 0.0001:
			break
		var contact := move_and_collide(motion, false, 0.05, true)
		if contact == null:
			break

		var collider := contact.get_collider() as Node
		var normal := contact.get_normal()
		if collider.is_in_group("court_floor"):
			in_play = false
			landed.emit(position.x)
			return
		if collider is BeachPlayer:
			_return_from_player(collider, normal)
		else:
			var approach := velocity.dot(normal)
			var is_net := collider.is_in_group("court_net")
			if approach < 0.0:
				var restitution := 0.46 if is_net else 0.82
				velocity -= (1.0 + restitution) * approach * normal
			if is_net and normal.y < -0.75 and velocity.length() < 80.0:
				rests_on_net = true

		time_left *= clampf(1.0 - contact.get_travel().dot(motion) / motion.length_squared(), 0.0, 1.0)

	if rests_on_net:
		_net_rest_time += delta
		if _net_rest_time >= 0.7:
			in_play = false
			stalled.emit()
	else:
		_net_rest_time = 0.0
	_spin = fposmod(_spin + velocity.x * delta / RADIUS * 0.35, TAU)
	queue_redraw()


func _return_from_player(player: BeachPlayer, normal: Vector2) -> void:
	var player_motion := player.velocity
	var approach := (velocity - player_motion).dot(normal)
	if approach >= -1.0:
		return

	velocity -= 1.58 * approach * normal
	velocity += player_motion * 0.23
	if normal.y < 0.3:
		var loft := 310.0 + maxf(-normal.y, 0.0) * 195.0
		velocity.y = minf(velocity.y, -loft + minf(player_motion.y, 0.0) * 0.18)
		velocity.x += normal.x * 115.0

	# Separate in velocity space even when a jumping player is moving into the ball.
	var clearance := player_motion.dot(normal) + 115.0 - velocity.dot(normal)
	velocity += normal * maxf(clearance, 0.0)
	velocity = velocity.limit_length(MAX_SPEED)
	struck.emit()


func _draw() -> void:
	draw_circle(Vector2.ZERO, RADIUS + 2.0, Color("#102b3c"), true, -1.0, true)
	draw_circle(Vector2.ZERO, RADIUS, Color("#fff9dd"), true, -1.0, true)
	draw_set_transform(Vector2.ZERO, _spin)
	_draw_panel(-0.88, 0.48, Color("#ff785a"))
	_draw_panel(1.21, 2.57, Color("#f9bd43"))
	_draw_panel(3.30, 4.66, Color("#21aead"))
	draw_set_transform(Vector2.ZERO)
	draw_circle(Vector2(-9.0, -11.0), 5.0, Color(1.0, 1.0, 1.0, 0.7), true, -1.0, true)


func _draw_panel(start: float, end: float, color: Color) -> void:
	var points := PackedVector2Array([Vector2(3.0, 1.0)])
	for index in range(13):
		var angle := lerpf(start, end, float(index) / 12.0)
		points.append(Vector2.from_angle(angle) * (RADIUS - 1.0))
	draw_colored_polygon(points, color)
