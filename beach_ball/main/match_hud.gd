class_name BeachMatchHUD
extends CanvasLayer

signal start_requested
signal pause_requested
signal restart_requested
signal menu_requested

enum Screen { TITLE, PLAY, PAUSE, RESULT }

@onready var _left_score: Label = %LeftScore
@onready var _right_score: Label = %RightScore
@onready var _status: PanelContainer = %Status
@onready var _status_text: Label = %StatusText
@onready var _overlay: ColorRect = %Overlay
@onready var _kicker: Label = %Kicker
@onready var _title: Label = %Title
@onready var _details: Label = %Details
@onready var _primary: Button = %Primary
@onready var _secondary: Button = %Secondary
@onready var _tertiary: Button = %Tertiary

var _screen := Screen.TITLE


func _ready() -> void:
	_primary.pressed.connect(_on_primary)
	_secondary.pressed.connect(_on_secondary)
	_tertiary.pressed.connect(func() -> void: menu_requested.emit())


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if _screen == Screen.PLAY or _screen == Screen.PAUSE:
			get_viewport().set_input_as_handled()
			pause_requested.emit()
	elif event.is_action_pressed("restart") and _screen != Screen.TITLE:
		get_viewport().set_input_as_handled()
		restart_requested.emit()


func set_score(left: int, right: int) -> void:
	_left_score.text = str(left)
	_right_score.text = str(right)


func show_status(message: String) -> void:
	_status_text.text = message
	_status.visible = not message.is_empty()


func show_play() -> void:
	_screen = Screen.PLAY
	_overlay.hide()


func show_title() -> void:
	_show_overlay(
		Screen.TITLE, "ПЛЯЖНЫЙ ВОЛЕЙБОЛ  /  1 НА 1", "Beach Ball",
		"Отбейте мяч через сетку. Касание песка — очко сопернику.\n"
		+ "Игрок 1: A / D и W     Игрок 2: ← / → и ↑ (или J / L и I)\n"
		+ "Два нажатия на прыжок — двойной прыжок.",
		"Играть вдвоём", "Выйти"
	)


func show_pause() -> void:
	_show_overlay(
		Screen.PAUSE, "BEACH BALL", "Пауза",
		"Esc — продолжить  •  R — начать матч заново",
		"Продолжить", "Начать матч заново", "Главное меню"
	)


func show_result(winner: int, left: int, right: int) -> void:
	_show_overlay(
		Screen.RESULT, "МАТЧ ОКОНЧЕН  /  %d : %d" % [left, right],
		"Игрок %d победил!" % (winner + 1), "Enter или R — сыграть ещё раз",
		"Реванш", "Главное меню"
	)


func _show_overlay(
	screen: Screen, kicker: String, title: String, details: String,
	primary: String, secondary: String, tertiary: String = ""
) -> void:
	_screen = screen
	_kicker.text = kicker
	_title.text = title
	_details.text = details
	_primary.text = primary
	_secondary.text = secondary
	_tertiary.text = tertiary
	_tertiary.visible = not tertiary.is_empty()
	_overlay.show()
	_primary.grab_focus()


func _on_primary() -> void:
	match _screen:
		Screen.TITLE:
			start_requested.emit()
		Screen.PAUSE:
			pause_requested.emit()
		Screen.RESULT:
			restart_requested.emit()


func _on_secondary() -> void:
	match _screen:
		Screen.TITLE:
			get_tree().quit()
		Screen.PAUSE:
			restart_requested.emit()
		Screen.RESULT:
			menu_requested.emit()
