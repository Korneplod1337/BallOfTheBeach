class_name BeachPlayer
extends CharacterBody2D

const ACCELERATION := 6900.0
const BRAKING := 8800.0
const GRAVITY := 1660.0
const JUMP_SPEED := 615.0
const AIR_JUMP_SPEED := 545.0
const JUMP_BUFFER := 0.10

@export var left_action: StringName
@export var right_action: StringName
@export var jump_action: StringName
@export_range(0.0, 1000.0, 1.0, "or_greater", "suffix:px/s") var move_speed := 585.0

var controls_enabled := false
var _jump_buffer_left := 0.0
var _air_jump_available := true


func place(at: Vector2) -> void:
	position = at
	velocity = Vector2.ZERO
	_jump_buffer_left = 0.0
	_air_jump_available = true


func _physics_process(delta: float) -> void:
	if not controls_enabled:
		return

	var direction := Input.get_axis(left_action, right_action)
	var acceleration := BRAKING if is_zero_approx(direction) else ACCELERATION
	velocity.x = move_toward(velocity.x, direction * move_speed, acceleration * delta)
	velocity.y += GRAVITY * delta

	var grounded := is_on_floor()
	if grounded:
		_air_jump_available = true
	_jump_buffer_left = maxf(0.0, _jump_buffer_left - delta)
	if Input.is_action_just_pressed(jump_action):
		_jump_buffer_left = JUMP_BUFFER
	if _jump_buffer_left > 0.0 and (grounded or _air_jump_available):
		velocity.y = -JUMP_SPEED if grounded else -AIR_JUMP_SPEED
		if not grounded:
			_air_jump_available = false
		_jump_buffer_left = 0.0

	move_and_slide()
