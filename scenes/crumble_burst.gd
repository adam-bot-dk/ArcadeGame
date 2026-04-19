extends Node2D
## Short-lived debris for overhang strips: chunks fall and fade using the block's color.

const HALF_H: float = 25.0
const DURATION: float = 0.55


func run_and_free(
	parent: Node2D,
	lx: float,
	ly: float,
	h1: float,
	bx: float,
	h2: float,
	piece_color: Color
) -> void:
	var la := lx - h1
	var ra := lx + h1
	var lb := bx - h2
	var rb := bx + h2
	var lo := maxf(la, lb)
	var ro := minf(ra, rb)
	parent.add_child(self)
	z_index = 50
	position = Vector2.ZERO
	var any := false
	if la < lo - 0.5:
		_emit_strip(Rect2(la, ly - HALF_H, lo - la, HALF_H * 2.0), piece_color)
		any = true
	if ro < ra - 0.5:
		_emit_strip(Rect2(ro, ly - HALF_H, ra - ro, HALF_H * 2.0), piece_color)
		any = true
	if not any:
		queue_free()
		return
	await get_tree().create_timer(DURATION).timeout
	queue_free()


func _emit_strip(rect: Rect2, color: Color) -> void:
	var n := maxi(2, ceili(rect.size.x / 16.0))
	var piece_w := rect.size.x / float(n)
	var y_mid := rect.position.y + rect.size.y * 0.5
	for i in n:
		var cx := rect.position.x + (float(i) + 0.5) * piece_w
		var chunk := Node2D.new()
		chunk.position = Vector2(cx, y_mid)
		var cr := ColorRect.new()
		var pw := maxf(2.0, piece_w - 2.0)
		var ph := maxf(4.0, rect.size.y - 3.0)
		cr.size = Vector2(pw, ph)
		cr.position = Vector2(-pw * 0.5, -ph * 0.5)
		cr.color = color
		cr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		chunk.add_child(cr)
		add_child(chunk)
		var tw := chunk.create_tween().set_parallel()
		var fall := 85.0 + randf() * 75.0
		var drift := randf_range(-28.0, 28.0)
		tw.set_ease(Tween.EASE_IN)
		tw.set_trans(Tween.TRANS_QUAD)
		tw.tween_property(chunk, "position:y", chunk.position.y + fall, DURATION * 0.95)
		tw.tween_property(chunk, "position:x", chunk.position.x + drift, DURATION * 0.95)
		tw.tween_property(chunk, "rotation", randf_range(-0.55, 0.55), DURATION)
		tw.tween_property(cr, "modulate:a", 0.0, DURATION * 0.88)
