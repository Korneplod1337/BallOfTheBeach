extends Node2D

enum Phase { TITLE, COUNTDOWN, RALLY, POINT, RESULT }

const WIN_SCORE := 7
const CENTER_X := 640.0
const PLAYER_Y := 572.0
const SERVE_Y := 324.0
const COUNTDOWN_SECONDS := 1.65
const POINT_SECONDS := 1.0

@onready var _left: BeachPlayer = $P1
@onready var _right: BeachPlayer = $P2
@onready var _ball: BeachBall = $Ball
@onready var _hud: BeachMatchHUD = $HUD
@onready var _effects: AudioStreamPlayer = $Effects

var _phase := Phase.TITLE
var _scores := [0, 0]
var _first_server := -1
var _server := 0
var _remaining := 0.0
var _hit_sound: AudioStreamWAV
var _point_sound: AudioStreamWAV
var _serve_sound: AudioStreamWAV


func _ready() -> void:
	_hit_sound = _make_sound(370.0, 175.0, 0.09)
	_point_sound = _make_sound(480.0, 720.0, 0.23)
	_serve_sound = _make_sound(640.0, 500.0, 0.12)
	_ball.landed.connect(_on_ball_landed)
	_ball.stalled.connect(_on_ball_stalled)
	_ball.struck.connect(func() -> void: _play(_hit_sound))
	_hud.start_requested.connect(_start_match)
	_hud.restart_requested.connect(_start_match)
	_hud.pause_requested.connect(_toggle_pause)
	_hud.menu_requested.connect(_show_title)
	_show_title()


func _physics_process(delta: float) -> void:
	match _phase:
		Phase.COUNTDOWN:
			_remaining -= delta
			if _remaining <= 0.0:
				_phase = Phase.RALLY
				_hud.show_status("")
				_ball.serve(1.0 if _server == 0 else -1.0)
				_play(_serve_sound)
			else:
				_show_countdown()
		Phase.POINT:
			_remaining -= delta
			if _remaining <= 0.0:
				_prepare_serve()


func _show_title() -> void:
	get_tree().paused = false
	_phase = Phase.TITLE
	_scores.fill(0)
	_server = 0
	_place_players_and_ball()
	_set_player_controls(false)
	_hud.set_score(0, 0)
	_hud.show_status("")
	_hud.show_title()


func _start_match() -> void:
	get_tree().paused = false
	if _first_server == -1:
		_first_server = randi_range(0, 1)
	else:
		_first_server = 1 - _first_server
	_server = _first_server
	_scores.fill(0)
	_effects.stop()
	_hud.set_score(0, 0)
	_hud.show_play()
	_prepare_serve()


func _prepare_serve() -> void:
	_phase = Phase.COUNTDOWN
	_remaining = COUNTDOWN_SECONDS
	_place_players_and_ball()
	_set_player_controls(true)
	_show_countdown()


func _place_players_and_ball() -> void:
	_left.place(Vector2(CENTER_X - 310.0, PLAYER_Y))
	_right.place(Vector2(CENTER_X + 310.0, PLAYER_Y))
	var side := -1.0 if _server == 0 else 1.0
	_ball.place(Vector2(CENTER_X + side * 268.0, SERVE_Y))


func _show_countdown() -> void:
	_hud.show_status("Подача игрока %d  ·  %d" % [_server + 1, ceili(_remaining)])


func _on_ball_landed(x: float) -> void:
	if _phase != Phase.RALLY:
		return
	var scorer := 1 if x < CENTER_X else 0
	_scores[scorer] += 1
	_hud.set_score(_scores[0], _scores[1])
	_play(_point_sound)
	if _scores[scorer] >= WIN_SCORE:
		_phase = Phase.RESULT
		_hud.show_status("")
		_hud.show_result(scorer, _scores[0], _scores[1])
		_set_player_controls(false)
		return

	_server = 1 - _server
	_finish_point("Очко игроку %d" % (scorer + 1))


func _on_ball_stalled() -> void:
	if _phase == Phase.RALLY:
		_finish_point("Мяч на сетке  ·  Переигровка")


func _finish_point(message: String) -> void:
	_phase = Phase.POINT
	_remaining = POINT_SECONDS
	_hud.show_status(message)


func _set_player_controls(enabled: bool) -> void:
	_left.controls_enabled = enabled
	_right.controls_enabled = enabled


func _toggle_pause() -> void:
	if _phase == Phase.TITLE or _phase == Phase.RESULT:
		return
	get_tree().paused = not get_tree().paused
	if get_tree().paused:
		_hud.show_pause()
	else:
		_hud.show_play()


func _play(sound: AudioStreamWAV) -> void:
	_effects.stream = sound
	_effects.play()


func _make_sound(start: float, end: float, duration: float) -> AudioStreamWAV:
	const SAMPLE_RATE := 22050
	var sample_count := roundi(duration * SAMPLE_RATE)
	var samples := PackedByteArray()
	samples.resize(sample_count * 2)
	var angle := 0.0
	for index in range(sample_count):
		var progress := float(index) / sample_count
		angle += TAU * lerpf(start, end, progress) / SAMPLE_RATE
		var envelope := minf(progress * 30.0, 1.0) * pow(1.0 - progress, 2.0)
		var wave := sin(angle) + 0.18 * sin(angle * 2.0)
		samples.encode_s16(index * 2, roundi(wave * envelope * 15000.0))

	var sound := AudioStreamWAV.new()
	sound.format = AudioStreamWAV.FORMAT_16_BITS
	sound.mix_rate = SAMPLE_RATE
	sound.data = samples
	return sound
