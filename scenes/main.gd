extends Node2D
## Main scene: UI flow, stacker rules, and input. Controls use mouse_filter IGNORE so touches reach this node during play.

const STACK_BLOCK := preload("res://scenes/stack_block.gd")
const CRUMBLE_BURST := preload("res://scenes/crumble_burst.gd")

# --- Tunables ---
const BLOCK_HALF_WIDTH_PX := 80.0
const BLOCK_HEIGHT_PX := 50.0
const ALIGN_PERFECT_PX := 15.0
const ALIGN_OK_PX := 30.0
## Game over if overlap with the block below is narrower than this (uses actual block widths).
const MIN_OVERLAP_PX_TO_CONTINUE := 10.0
const SPEED_MIN := 250.0
const SPEED_MAX := 450.0
const BOTTOM_MARGIN_PX := 100.0
## Moving strip Y from top of viewport (below score HUD).
const MOVING_STRIP_TOP_PX := 200.0
const FALL_DURATION_SEC := 0.32

# --- State ---
var _fall_tween: Tween
var _waiting_for_fall: bool = false
var current_score := 0
var max_combo := 0
var current_combo := 0
var game_running := false
var game_started := false
var block_speed := SPEED_MIN
var block_direction := 1
var blocks: Array[float] = []
var _next_half_width: float = BLOCK_HALF_WIDTH_PX

# --- Nodes ---
@onready var background: ColorRect = $Background
@onready var moving_layer: Node2D = $MovingLayer
@onready var score_label: Label = $UI/UIRoot/ScoreBoard
@onready var game_end_screen: ColorRect = $UI/UIRoot/GameEndScreen
@onready var final_score_text: Label = $UI/UIRoot/GameEndScreen/FinalScoreText
@onready var restart_button: Button = $UI/UIRoot/GameEndScreen/RestartButton
@onready var start_screen: ColorRect = $UI/UIRoot/StartScreen
@onready var start_button: Button = $UI/UIRoot/StartScreen/StartButton
@onready var stack_container: Node2D = $StackContainer
var current_block: Node2D

func _ready() -> void:
	current_block = $MovingLayer/CurrentBlock
	restart_button.pressed.connect(_on_restart_pressed)
	start_button.pressed.connect(_on_start_pressed)
	game_end_screen.visible = false
	start_screen.visible = true
	get_viewport().size_changed.connect(_fit_viewport_layout)
	_fit_viewport_layout()


func _fit_viewport_layout() -> void:
	var sz: Vector2 = get_viewport().get_visible_rect().size
	background.position = Vector2.ZERO
	background.offset_left = 0.0
	background.offset_top = 0.0
	background.offset_right = sz.x
	background.offset_bottom = sz.y
	moving_layer.position = Vector2(0.0, MOVING_STRIP_TOP_PX)
	stack_container.position = Vector2(0.0, sz.y - BOTTOM_MARGIN_PX)


func _physics_process(delta: float) -> void:
	if not game_running or not game_started:
		return
	if current_block == null or _waiting_for_fall:
		return
	var screen_width := get_playfield_width()
	var hw: float = current_block.call("get_half_width") as float
	current_block.position.x += block_speed * block_direction * delta
	if current_block.position.x <= hw:
		block_direction = 1
	if current_block.position.x >= screen_width - hw:
		block_direction = -1


func _input(event: InputEvent) -> void:
	if not game_started or not game_running or _waiting_for_fall or current_block == null:
		return
	if event is InputEventScreenTouch and event.pressed:
		drop_block()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		drop_block()


func _on_start_pressed() -> void:
	_kill_fall_tween()
	game_started = true
	game_running = true
	start_screen.visible = false
	current_score = 0
	max_combo = 0
	current_combo = 0
	block_speed = SPEED_MIN
	blocks.clear()
	_next_half_width = BLOCK_HALF_WIDTH_PX
	score_label.text = "SCORE: 0"
	for child in stack_container.get_children():
		child.queue_free()
	for child in moving_layer.get_children():
		child.queue_free()
	current_block = _make_block()
	moving_layer.add_child(current_block)
	_place_new_moving_block()


func _on_restart_pressed() -> void:
	game_started = false
	game_running = false
	start_screen.visible = true
	game_end_screen.visible = false


func drop_block() -> void:
	if _waiting_for_fall or current_block == null:
		return
	var snapped_x: float = roundf(current_block.position.x / 10.0) * 10.0
	current_block.position.x = snapped_x
	blocks.append(current_block.position.x)
	var last_block_pos := blocks[blocks.size() - 2] if blocks.size() > 1 else 0.0
	var alignment_error := absf(current_block.position.x - last_block_pos)
	var was_perfect := alignment_error <= ALIGN_PERFECT_PX
	var is_acceptable := alignment_error <= ALIGN_OK_PX
	if was_perfect:
		current_combo += 1
		if current_combo > max_combo:
			max_combo = current_combo
		current_score += int(100.0 * (1.0 + current_combo * 0.5))
	elif is_acceptable:
		current_combo = 1
		current_score += 50
	else:
		current_combo = 0
		current_score = maxi(0, current_score - 20)
	score_label.text = "SCORE: %d" % current_score
	block_speed = clampf(
		SPEED_MIN + (current_score / 100.0) * 50.0,
		SPEED_MIN,
		SPEED_MAX
	)
	_check_stack_fail()
	if not game_running:
		return
	_settle_current_and_spawn_next()


func _settle_current_and_spawn_next() -> void:
	var stack_index := stack_container.get_child_count()
	var dropped := current_block
	var start_global: Vector2 = dropped.global_position
	var snapped_x: float = roundf(dropped.position.x / 10.0) * 10.0
	_waiting_for_fall = true
	current_block = null
	moving_layer.remove_child(dropped)
	stack_container.add_child(dropped)
	dropped.position = stack_container.to_local(start_global)
	var target_pos := Vector2(
		snapped_x,
		-float(stack_index) * BLOCK_HEIGHT_PX
	)
	var below: Node2D = stack_container.get_child(stack_index - 1) if stack_index > 0 else null
	if dropped.has_method("set_overhang_below"):
		dropped.call("set_overhang_below", below)
	_kill_fall_tween()
	_fall_tween = create_tween()
	_fall_tween.set_ease(Tween.EASE_IN)
	_fall_tween.set_trans(Tween.TRANS_QUAD)
	_fall_tween.tween_property(dropped, "position", target_pos, FALL_DURATION_SEC)
	_fall_tween.finished.connect(_spawn_next_block_after_fall, CONNECT_ONE_SHOT)


func _spawn_next_block_after_fall() -> void:
	_fall_tween = null
	_waiting_for_fall = false
	if not game_running or not game_started:
		return
	var n: int = stack_container.get_child_count()
	if n >= 2:
		var landed: Node2D = stack_container.get_child(n - 1)
		var below: Node2D = stack_container.get_child(n - 2)
		var h1: float = landed.call("get_half_width") as float
		var bx: float = below.position.x
		var h2: float = below.call("get_half_width") as float
		var col: Color = landed.call("get_main_color") as Color
		var burst = CRUMBLE_BURST.new()
		await burst.run_and_free(
			stack_container,
			landed.position.x,
			landed.position.y,
			h1,
			bx,
			h2,
			col
		)
		if not is_inside_tree() or not game_running or not game_started:
			return
		_trim_landed_block(landed, below)
		if blocks.size() > 0:
			blocks[-1] = landed.position.x
		_next_half_width = landed.call("get_half_width") as float
	elif n == 1:
		_next_half_width = BLOCK_HALF_WIDTH_PX
	current_block = _make_block()
	moving_layer.add_child(current_block)
	_place_new_moving_block()


func _trim_landed_block(landed: Node2D, below: Node2D) -> void:
	var c1: float = landed.position.x
	var h1: float = landed.call("get_half_width") as float
	var c2: float = below.position.x
	var h2: float = below.call("get_half_width") as float
	var la := c1 - h1
	var ra := c1 + h1
	var lb := c2 - h2
	var rb := c2 + h2
	var lo := maxf(la, lb)
	var ro := minf(ra, rb)
	var overlap := maxf(0.0, ro - lo)
	if overlap < MIN_OVERLAP_PX_TO_CONTINUE:
		return
	var new_half: float = overlap * 0.5
	var new_cx: float = (lo + ro) * 0.5
	landed.position.x = new_cx
	landed.call("set_half_width", new_half)
	landed.call("clear_overhang")


func _kill_fall_tween() -> void:
	if _fall_tween != null:
		_fall_tween.kill()
	_fall_tween = null
	_waiting_for_fall = false


func _check_stack_fail() -> void:
	if stack_container.get_child_count() < 1:
		return
	var below: Node2D = stack_container.get_child(stack_container.get_child_count() - 1)
	var overlap_px := _overlap_segment(
		current_block.position.x,
		current_block.call("get_half_width") as float,
		below.position.x,
		below.call("get_half_width") as float
	)
	if overlap_px < MIN_OVERLAP_PX_TO_CONTINUE:
		_end_game()


func _overlap_segment(center_a: float, half_w_a: float, center_b: float, half_w_b: float) -> float:
	var la := center_a - half_w_a
	var ra := center_a + half_w_a
	var lb := center_b - half_w_b
	var rb := center_b + half_w_b
	var lo := maxf(la, lb)
	var ro := minf(ra, rb)
	return maxf(0.0, ro - lo)


func _end_game() -> void:
	game_running = false
	game_end_screen.visible = true
	final_score_text.text = "Score: %d" % current_score


func _get_next_block_color() -> Color:
	var colors: Array[Color] = [
		Color(0.2, 0.8, 0.2, 1),
		Color(0.8, 0.5, 0.2, 1),
		Color(0.2, 0.5, 0.8, 1),
		Color(0.8, 0.2, 0.8, 1),
		Color(0.2, 0.8, 0.8, 1),
	]
	return colors[current_score % colors.size()]


func get_playfield_width() -> float:
	return get_viewport().get_visible_rect().size.x


func _place_new_moving_block() -> void:
	var w := get_playfield_width()
	current_block.position = Vector2(w * 0.5, 0.0)


func _make_block() -> Node2D:
	var b = STACK_BLOCK.new()
	b.set_half_width(_next_half_width)
	b.set_main_color(_get_next_block_color())
	return b
