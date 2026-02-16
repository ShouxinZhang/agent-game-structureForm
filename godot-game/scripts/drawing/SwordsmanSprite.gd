## SwordsmanSprite.gd - 剑客角色程序化绘制
## 替代纯色块, 绘制蓝衣剑客造型 (居中于 0,0)
extends Node2D


func _draw() -> void:
	# 造型大小约 28×42, 中心偏上以匹配碰撞体
	# 颜色方案参照参考图：深蓝&棕色袍子, 深色长发

	# ── 影子 ──────────────────────────────────
	draw_ellipse_approx(Vector2(0, 16), 10.0, 4.0, Color(0, 0, 0, 0.25))

	# ── 靴子 ──────────────────────────────────
	var boot := Color(0.2, 0.14, 0.08)
	draw_rect(Rect2(-7, 12, 6, 4), boot)
	draw_rect(Rect2(1, 12, 6, 4), boot)

	# ── 腿部 ──────────────────────────────────
	var pant := Color(0.22, 0.18, 0.12)
	draw_rect(Rect2(-6, 4, 5, 9), pant)
	draw_rect(Rect2(1, 4, 5, 9), pant)

	# ── 袍身（下摆）──────────────────────────
	var robe := Color(0.32, 0.24, 0.14)
	# 下裾扩展
	var skirt := PackedVector2Array([
		Vector2(-9, 0), Vector2(9, 0),
		Vector2(10, 10), Vector2(-10, 10)
	])
	draw_colored_polygon(skirt, robe)

	# ── 上身袍体 ──────────────────────────────
	draw_rect(Rect2(-8, -10, 16, 12), robe)

	# ── 蓝色外袍 / 襟─────────────────────────
	var blue := Color(0.12, 0.22, 0.48)
	# 左襟
	draw_rect(Rect2(-9, -10, 4, 18), blue)
	# 右襟
	draw_rect(Rect2(5, -10, 4, 18), blue)
	# 衣领 V
	var collar := PackedVector2Array([
		Vector2(-4, -10), Vector2(0, -4), Vector2(4, -10)
	])
	draw_colored_polygon(collar, robe.lightened(0.08))

	# ── 腰带 ──────────────────────────────────
	draw_rect(Rect2(-9, -1, 18, 3), Color(0.52, 0.38, 0.16))
	# 带扣
	draw_rect(Rect2(-2, -1, 4, 3), Color(0.65, 0.50, 0.18))

	# ── 左臂（后方）─────────────────────────
	draw_rect(Rect2(-12, -8, 4, 10), blue.darkened(0.1))
	# 手
	draw_rect(Rect2(-12, 0, 4, 3), Color(0.82, 0.68, 0.52))

	# ── 右臂（持剑）─────────────────────────
	draw_rect(Rect2(8, -8, 4, 10), blue)
	# 手
	draw_rect(Rect2(8, 0, 4, 3), Color(0.82, 0.68, 0.52))

	# ── 剑 ────────────────────────────────────
	# 剑身（从手向上斜）
	var blade := Color(0.82, 0.84, 0.88)
	draw_rect(Rect2(12, -16, 2, 20), blade)
	# 剑尖
	var tip := PackedVector2Array([
		Vector2(12, -16), Vector2(13, -20), Vector2(14, -16)
	])
	draw_colored_polygon(tip, blade.lightened(0.1))
	# 剑刃高光
	draw_rect(Rect2(12, -14, 1, 16), Color(0.92, 0.94, 0.98, 0.5))
	# 护手
	draw_rect(Rect2(9, 0, 8, 2), Color(0.6, 0.48, 0.18))
	# 柄
	draw_rect(Rect2(12, 2, 2, 5), Color(0.3, 0.2, 0.1))
	# 柄缠带
	draw_rect(Rect2(12, 3, 2, 1), Color(0.5, 0.35, 0.12))
	draw_rect(Rect2(12, 5, 2, 1), Color(0.5, 0.35, 0.12))

	# ── 头部 ──────────────────────────────────
	var skin := Color(0.84, 0.70, 0.54)
	# 脸
	draw_rect(Rect2(-5, -20, 10, 10), skin)
	# 下巴
	var chin := PackedVector2Array([
		Vector2(-4, -10), Vector2(4, -10),
		Vector2(3, -8), Vector2(-3, -8)
	])
	draw_colored_polygon(chin, skin.darkened(0.05))

	# ── 头发 ──────────────────────────────────
	var hair := Color(0.08, 0.06, 0.10)
	# 顶发
	draw_rect(Rect2(-6, -24, 12, 6), hair)
	# 两鬓
	draw_rect(Rect2(-6, -20, 2, 5), hair)
	draw_rect(Rect2(4, -20, 2, 5), hair)
	# 发髻
	draw_rect(Rect2(-3, -28, 6, 5), hair)
	draw_rect(Rect2(-2, -30, 4, 3), hair)
	# 发簪
	draw_rect(Rect2(-5, -27, 10, 1), Color(0.55, 0.45, 0.15))
	# 发带
	draw_rect(Rect2(-6, -22, 12, 2), Color(0.18, 0.14, 0.35))

	# ── 五官 ──────────────────────────────────
	# 眼睛
	draw_rect(Rect2(-4, -17, 2, 2), Color(0.1, 0.1, 0.1))
	draw_rect(Rect2(2, -17, 2, 2), Color(0.1, 0.1, 0.1))
	# 瞳孔高光
	draw_rect(Rect2(-4, -17, 1, 1), Color(0.95, 0.95, 1.0))
	draw_rect(Rect2(2, -17, 1, 1), Color(0.95, 0.95, 1.0))
	# 眉毛
	draw_rect(Rect2(-4, -19, 3, 1), hair.lightened(0.15))
	draw_rect(Rect2(2, -19, 3, 1), hair.lightened(0.15))
	# 嘴
	draw_rect(Rect2(-1, -13, 3, 1), Color(0.72, 0.48, 0.42))


## 画椭圆近似（用多段圆弧 polygon 模拟）
func draw_ellipse_approx(center: Vector2, rx: float, ry: float, col: Color) -> void:
	var pts := PackedVector2Array()
	var segments := 16
	for i in range(segments):
		var angle := float(i) / float(segments) * TAU
		pts.append(center + Vector2(cos(angle) * rx, sin(angle) * ry))
	draw_colored_polygon(pts, col)
