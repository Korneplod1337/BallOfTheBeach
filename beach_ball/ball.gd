extends RigidBody2D

const MAX_SPEED := 1200.0


func _ready() -> void:
	gravity_scale = 1.0
	linear_damp = 0.08
	angular_damp = 2.0
	lock_rotation = true
	continuous_cd = RigidBody2D.CCD_MODE_CAST_RAY


func _integrate_forces(state: PhysicsDirectBodyState2D) -> void:
	var speed := state.linear_velocity.length()
	if speed > MAX_SPEED:
		state.linear_velocity = state.linear_velocity * (MAX_SPEED / speed)
