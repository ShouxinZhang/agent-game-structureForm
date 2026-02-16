## WolfSprite.gd - 尸狼怪物程序化绘制
## 参考图中的恶狼造型: 灰褐毛色、红眼、利爪、血痕
extends Node2D


func _draw() -> void:
	# 造型大小约 50×32, 居中于 (0,0)
	# 面朝左方（因为怪物在右侧，面向玩家）

	# ── 影子 ──────────────────────────────────
	_draw_ellipse(Vector2(0, 14), 18.0, 5.0, Color(0, 0, 0, 0.22))

	# ── 尾巴 ──────────────────────────────────
	var fur := Color(0.38, 0.32, 0.24)
	var tail := PackedVector2Array([
		Vector2(20, -6),
		Vector2(30, -14),
		Vector2(32, -10),
		Vector2(28, -4),
		Vector2(22, 0)
	])
	draw_colored_polygon(tail, fur.darkened(0.1))

	# ── 后腿 ──────────────────────────────────
	var leg := Color(0.32, 0.26, 0.18)
	# 右后腿
	draw_rect(Rect2(14, 4, 5, 10), leg)
	draw_rect(Rect2(13, 12, 4, 3), leg.darkened(0.15))  # 爪
	# 左后腿（稍前）
	draw_rect(Rect2(8, 5, 5, 9), leg)
	draw_rect(Rect2(7, 12, 4, 3), leg.darkened(0.15))

	# ── 前腿 ──────────────────────────────────
	# 右前腿
	draw_rect(Rect2(-12, 4, 5, 10), leg)
	draw_rect(Rect2(-13, 12, 4, 3), leg.darkened(0.15))
	# 左前腿（稍前）
	draw_rect(Rect2(-18, 3, 5, 11), leg)
	draw_rect(Rect2(-19, 12, 4, 3), leg.darkened(0.15))

	# ── 利爪细节 ──────────────────────────────
	var claw_col := Color(0.8, 0.75, 0.65)
	for cx in [-19, -13, 7, 13]:
		draw_rect(Rect2(cx, 14, 1, 2), claw_col)
		draw_rect(Rect2(cx + 2, 14, 1, 2), claw_col)

	# ── 躯干 ──────────────────────────────────
	var body := PackedVector2Array([
		Vector2(-16, -2),
		Vector2(-10, -10),
		Vector2(0, -12),
		Vector2(12, -10),
		Vector2(20, -4),
		Vector2(20, 4),
		Vector2(10, 6),
		Vector2(0, 6),
		Vector2(-10, 5),
		Vector2(-18, 2)
	])
	draw_colored_polygon(body, fur)

	# ── 腹部浅色 ──────────────────────────────
	var belly := PackedVector2Array([
		Vector2(-10, 2),
		Vector2(0, 0),
		Vector2(10, 2),
		Vector2(8, 6),
		Vector2(-8, 5)
	])
	draw_colored_polygon(belly, fur.lightened(0.12))

	# ── 脊背深色条纹 ──────────────────────────
	var stripe := fur.darkened(0.2)
	draw_line(Vector2(-8, -9), Vector2(16, -8), stripe, 2.0)
	draw_line(Vector2(-4, -10), Vector2(10, -10), stripe, 1.5)

	# ── 头部 ──────────────────────────────────
	var head := PackedVector2Array([
		Vector2(-18, -4),
		Vector2(-24, -8),
		Vector2(-28, -6),
		Vector2(-30, -2),
		Vector2(-28, 2),
		Vector2(-22, 4),
		Vector2(-18, 2)
	])
	draw_colored_polygon(head, fur.lightened(0.05))

	# ── 口鼻 ──────────────────────────────────
	var snout := Color(0.30, 0.24, 0.18)
	var snout_shape := PackedVector2Array([
		Vector2(-28, -4),
		Vector2(-34, -2),
		Vector2(-34, 1),
		Vector2(-28, 2)
	])
	draw_colored_polygon(snout_shape, snout)
	# 鼻子
	draw_rect(Rect2(-34, -2, 3, 2), Color(0.12, 0.08, 0.08))

	# ── 張嘴 / 獠牙 ──────────────────────────
	# 上颚
	var jaw_upper := PackedVector2Array([
		Vector2(-34, 0), Vector2(-26, 0),
		Vector2(-26, 2), Vector2(-34, 2)
	])
	draw_colored_polygon(jaw_upper, Color(0.25, 0.08, 0.08))
	# 下颚
	var jaw_lower := PackedVector2Array([
		Vector2(-33, 2), Vector2(-24, 2),
		Vector2(-22, 5), Vector2(-33, 4)
	])
	draw_colored_polygon(jaw_lower, snout.darkened(0.15))
	# 獠牙
	var fang := Color(0.9, 0.88, 0.8)
	var fang_l := PackedVector2Array([
		Vector2(-32, 0), Vector2(-31, 3), Vector2(-30, 0)
	])
	draw_colored_polygon(fang_l, fang)
	var fang_r := PackedVector2Array([
		Vector2(-28, 0), Vector2(-27, 4), Vector2(-26, 0)
	])
	draw_colored_polygon(fang_r, fang)
	# 口腔暗色
	draw_rect(Rect2(-33, 1, 8, 2), Color(0.35, 0.05, 0.05, 0.6))

	# ── 耳朵 ──────────────────────────────────
	var ear_l := PackedVector2Array([
		Vector2(-22, -8), Vector2(-20, -16), Vector2(-17, -8)
	])
	draw_colored_polygon(ear_l, fur)
	var ear_r := PackedVector2Array([
		Vector2(-25, -7), Vector2(-24, -15), Vector2(-21, -7)
	])
	draw_colored_polygon(ear_r, fur.darkened(0.05))
	# 耳内
	draw_colored_polygon(PackedVector2Array([
		Vector2(-22, -9), Vector2(-20, -14), Vector2(-18, -9)
	]), Color(0.5, 0.3, 0.28))

	# ── 眼睛（红色恶眼）─────────────────────
	var eye_pos := Vector2(-25, -5)
	# 眼白
	draw_rect(Rect2(eye_pos.x - 2, eye_pos.y - 2, 5, 3), Color(0.15, 0.02, 0.02))
	# 红瞳
	draw_rect(Rect2(eye_pos.x - 1, eye_pos.y - 1, 3, 2), Color(0.9, 0.12, 0.08))
	# 瞳孔
	draw_rect(Rect2(eye_pos.x, eye_pos.y - 1, 1, 2), Color(0.2, 0.02, 0.02))
	# 反光
	draw_rect(Rect2(eye_pos.x + 1, eye_pos.y - 2, 1, 1), Color(1.0, 0.7, 0.5, 0.8))
	# 眼睛红光外溢
	for k in range(3):
		var r := 4.0 + float(k) * 5.0
		draw_circle(eye_pos + Vector2(1, 0), r,
			Color(0.9, 0.1, 0.05, 0.06 * float(3 - k)))

	# ── 身上血痕/爪痕 ────────────────────────
	var scar := Color(0.65, 0.12, 0.08, 0.7)
	# 体侧三道爪痕
	draw_line(Vector2(2, -8), Vector2(6, 2), scar, 1.5)
	draw_line(Vector2(5, -8), Vector2(9, 2), scar, 1.5)
	draw_line(Vector2(8, -8), Vector2(12, 2), scar, 1.5)

	# ── 脚下血迹溅射 ──────────────────────────
	var blood := Color(0.6, 0.08, 0.05, 0.4)
	_draw_ellipse(Vector2(-15, 15), 6, 2, blood)
	_draw_ellipse(Vector2(5, 15), 4, 1.5, blood)

	# ── 怒气/妖气效果（红色微粒暗示）─────────
	var aura := Color(0.8, 0.1, 0.05, 0.08)
	draw_circle(Vector2(0, -4), 28, aura)
	draw_circle(Vector2(-10, -2), 20, Color(0.6, 0.08, 0.04, 0.05))


func _draw_ellipse(center: Vector2, rx: float, ry: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in range(16):
		var a := float(i) / 16.0 * TAU
		pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
	draw_colored_polygon(pts, col)
