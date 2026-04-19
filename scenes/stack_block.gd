extends Node2D
## Stack piece: can show overhang vs block below; after trim, only solid main color at current half_w.

const HALF_H: float = 25.0

var half_w: float = 80.0

var _main: Color = Color(0.2, 0.8, 0.2, 1.0)
var _overhang: Color = Color(0.92, 0.18, 0.16, 1.0)
var _below: Node2D = null


func get_half_width() -> float:
	return half_w


func set_half_width(w: float) -> void:
	half_w = maxf(1.0, w)
	queue_redraw()


func set_main_color(c: Color) -> void:
	_main = c
	queue_redraw()


func get_main_color() -> Color:
	return _main


func set_overhang_below(below: Node2D) -> void:
	_below = below
	queue_redraw()


func clear_overhang() -> void:
	_below = null
	queue_redraw()


func _below_half_width() -> float:
	if _below != null and _below.has_method("get_half_width"):
		return _below.call("get_half_width") as float
	return 80.0


func _draw() -> void:
	var ls := -half_w
	var rs := half_w
	var top := -HALF_H
	var full_h := HALF_H * 2.0
	if _below == null:
		draw_rect(Rect2(ls, top, rs - ls, full_h), _main)
		return
	var bhw := _below_half_width()
	var dc := _below.position.x - position.x
	var lb := dc - bhw
	var rb := dc + bhw
	var lo := maxf(ls, lb)
	var ro := minf(rs, rb)
	if lo >= ro:
		draw_rect(Rect2(ls, top, rs - ls, full_h), _overhang)
		return
	if ls < lo:
		draw_rect(Rect2(ls, top, lo - ls, full_h), _overhang)
	draw_rect(Rect2(lo, top, ro - lo, full_h), _main)
	if ro < rs:
		draw_rect(Rect2(ro, top, rs - ro, full_h), _overhang)
