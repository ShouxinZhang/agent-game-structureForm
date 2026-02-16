## LevelBG.gd - 关卡背景绘制基类
## 提供天空、月亮、星星、树木、房屋、栅栏、灯笼等通用绘制方法
extends Node2D
class_name LevelBG

const VW := 800.0   # viewport width
const VH := 480.0   # viewport height


# ── 天空渐变 ─────────────────────────────────────────
func draw_sky_gradient(top: Color, bot: Color, h: float = -1.0) -> void:
	if h < 0:
		h = VH
	var steps := 48
	var sh := h / steps
	for i in range(steps):
		var t := float(i) / steps
		draw_rect(Rect2(0, i * sh, VW, sh + 1.0), top.lerp(bot, t))


# ── 月亮 + 光晕 ─────────────────────────────────────
func draw_moon(center: Vector2, radius: float, col: Color = Color(0.95, 0.93, 0.82)) -> void:
	for i in range(6, 0, -1):
		draw_circle(center, radius + float(i) * 12.0,
			Color(0.92, 0.87, 0.65, 0.025 * float(i)))
	draw_circle(center, radius, col)
	# 环形山
	draw_circle(center + Vector2(-6, -4), radius * 0.16, Color(0.87, 0.85, 0.74))
	draw_circle(center + Vector2(8, 5), radius * 0.12, Color(0.87, 0.85, 0.74))
	draw_circle(center + Vector2(-2, 8), radius * 0.09, Color(0.89, 0.87, 0.77))


# ── 星星 (确定性伪随机) ──────────────────────────────
func draw_stars(count: int = 60, area_h: float = 220.0, seed_v: int = 42) -> void:
	for i in range(count):
		var hv := (seed_v + i * 7919) % 10007
		var px := float(hv % 800)
		hv = (hv * 31 + 5381) % 10007
		var py := float(hv % int(area_h))
		hv = (hv * 17 + 2903) % 10007
		var br := float(hv % 100) / 100.0
		var sz := 1.0 + br
		draw_rect(Rect2(px, py, sz, sz), Color(0.9, 0.9, 1.0, 0.3 + br * 0.5))


# ── 地面 ─────────────────────────────────────────────
func draw_ground(y_start: float, base_color: Color) -> void:
	draw_rect(Rect2(0, y_start, VW, VH - y_start), base_color)
	# 表面高光条
	draw_rect(Rect2(0, y_start, VW, 3), base_color.lightened(0.08))
	# 底部暗部
	draw_rect(Rect2(0, VH - 20, VW, 20), base_color.darkened(0.15))


# ── 地面纹理：散石、泥斑 ────────────────────────────
func draw_ground_detail(y_start: float, seed_v: int = 99) -> void:
	for i in range(30):
		var hv := (seed_v + i * 3571) % 9973
		var px := float(hv % 780) + 10.0
		hv = (hv * 43 + 6571) % 9973
		var py := y_start + 10.0 + float(hv % int(VH - y_start - 25))
		hv = (hv * 13 + 1009) % 9973
		var sz := 2.0 + float(hv % 5)
		var dark := float(hv % 40) / 100.0
		draw_rect(Rect2(px, py, sz, sz * 0.7), Color(0.18, 0.13, 0.07).darkened(dark))


# ── 树木剪影 ─────────────────────────────────────────
func draw_tree(base: Vector2, h: float, w: float, col: Color) -> void:
	# 树干
	var tw := w * 0.12
	draw_rect(Rect2(base.x - tw / 2.0, base.y - h * 0.55, tw, h * 0.55), col)
	# 树冠 — 多层圆叠加产生自然轮廓
	var cy := base.y - h
	draw_circle(Vector2(base.x, cy + h * 0.18), w * 0.48, col)
	draw_circle(Vector2(base.x - w * 0.18, cy + h * 0.28), w * 0.40, col)
	draw_circle(Vector2(base.x + w * 0.20, cy + h * 0.24), w * 0.42, col)
	draw_circle(Vector2(base.x, cy + h * 0.38), w * 0.38, col)


# ── 中式房屋 ─────────────────────────────────────────
func draw_chinese_house(pos: Vector2, w: float, h: float,
		roof_col: Color, wall_col: Color, lit: bool = true) -> void:
	# 墙体
	draw_rect(Rect2(pos.x, pos.y, w, h), wall_col)
	# 横木条纹理
	for i in range(int(h / 12)):
		draw_rect(Rect2(pos.x, pos.y + float(i) * 12, w, 1),
			wall_col.darkened(0.08))
	# 门
	var dw := w * 0.18
	var dh := h * 0.42
	draw_rect(Rect2(pos.x + (w - dw) / 2.0, pos.y + h - dh, dw, dh),
		wall_col.darkened(0.25))
	draw_rect(Rect2(pos.x + (w - dw) / 2.0 + dw * 0.4, pos.y + h - dh * 0.6,
		2, 4), Color(0.6, 0.5, 0.2))  # 门环

	# 屋顶 — 弧形翘角 (用多边形近似)
	var ovh := w * 0.18
	var rh := h * 0.38
	# 主屋顶三角
	var roof := PackedVector2Array([
		Vector2(pos.x - ovh, pos.y),
		Vector2(pos.x + w * 0.5, pos.y - rh),
		Vector2(pos.x + w + ovh, pos.y)
	])
	draw_colored_polygon(roof, roof_col)
	# 翘角尖端
	var eave_l := PackedVector2Array([
		Vector2(pos.x - ovh, pos.y),
		Vector2(pos.x - ovh - 6, pos.y - 4),
		Vector2(pos.x - ovh + 8, pos.y - 2)
	])
	draw_colored_polygon(eave_l, roof_col.lightened(0.05))
	var eave_r := PackedVector2Array([
		Vector2(pos.x + w + ovh, pos.y),
		Vector2(pos.x + w + ovh + 6, pos.y - 4),
		Vector2(pos.x + w + ovh - 8, pos.y - 2)
	])
	draw_colored_polygon(eave_r, roof_col.lightened(0.05))
	# 屋脊横条
	draw_rect(Rect2(pos.x - ovh, pos.y - 2, w + ovh * 2, 3),
		roof_col.darkened(0.15))
	# 瓦片纹理
	for row in range(int(rh / 8)):
		var ry := pos.y - rh + float(row) * 8
		# 该行宽度（根据三角形比例）
		var t := float(row) / (rh / 8.0)
		var lw := (w + ovh * 2) * t
		var lx := pos.x + w / 2.0 - lw / 2.0
		draw_line(Vector2(lx, ry), Vector2(lx + lw, ry),
			roof_col.darkened(0.1), 1.0)

	# 窗户暖光
	if lit:
		var glow := Color(1.0, 0.72, 0.22, 0.88)
		var ww := w * 0.17
		var wh := h * 0.22
		var wy := pos.y + h * 0.22
		# 左窗
		draw_rect(Rect2(pos.x + w * 0.12, wy, ww, wh), glow)
		# 右窗
		draw_rect(Rect2(pos.x + w * 0.71, wy, ww, wh), glow)
		# 窗格十字
		for wx in [pos.x + w * 0.12, pos.x + w * 0.71]:
			draw_line(Vector2(wx + ww / 2, wy),
				Vector2(wx + ww / 2, wy + wh), wall_col.darkened(0.3), 1.0)
			draw_line(Vector2(wx, wy + wh / 2),
				Vector2(wx + ww, wy + wh / 2), wall_col.darkened(0.3), 1.0)
		# 窗户外发光
		for k in range(3):
			var ga := 0.035 * float(3 - k)
			var ex := 8.0 * float(k + 1)
			for wx in [pos.x + w * 0.12, pos.x + w * 0.71]:
				draw_rect(Rect2(wx - ex, wy - ex, ww + ex * 2, wh + ex * 2),
					Color(1.0, 0.6, 0.15, ga))


# ── 竹栅栏 ───────────────────────────────────────────
func draw_fence(sx: float, ex: float, y: float, h: float,
		col: Color = Color(0.45, 0.38, 0.22)) -> void:
	var spacing := 18.0
	var pw := 3.0
	var x := sx
	while x <= ex:
		# 竖桩
		draw_rect(Rect2(x - pw / 2, y - h, pw, h), col)
		# 尖顶
		var tp := PackedVector2Array([
			Vector2(x - pw / 2, y - h),
			Vector2(x, y - h - 5),
			Vector2(x + pw / 2, y - h)
		])
		draw_colored_polygon(tp, col.lightened(0.08))
		x += spacing
	# 横栏 ×2
	draw_rect(Rect2(sx, y - h * 0.72, ex - sx, 2), col.darkened(0.08))
	draw_rect(Rect2(sx, y - h * 0.36, ex - sx, 2), col.darkened(0.08))


# ── 残破栅栏 ─────────────────────────────────────────
func draw_broken_fence(sx: float, ex: float, y: float, h: float,
		col: Color = Color(0.45, 0.38, 0.22)) -> void:
	var spacing := 18.0
	var pw := 3.0
	var x := sx
	var idx := 0
	while x <= ex:
		var hv := (idx * 3917 + 127) % 100
		if hv < 35:
			# 缺失桩
			x += spacing
			idx += 1
			continue
		var actual_h := h
		if hv < 60:
			actual_h = h * 0.5  # 断桩
		# 倾斜桩
		var lean := 0.0
		if hv > 75:
			lean = float((hv % 7) - 3) * 0.8
		draw_rect(Rect2(x - pw / 2 + lean, y - actual_h, pw, actual_h), col)
		x += spacing
		idx += 1
	# 残破横栏（部分）
	var mid := (sx + ex) / 2.0
	draw_rect(Rect2(sx, y - h * 0.7, mid - sx, 2), col.darkened(0.08))
	# 残迹：血爪印
	var claw_col := Color(0.7, 0.15, 0.1, 0.7)
	var cx := (sx + ex) / 2.0 + 10
	var cy := y - h * 0.5
	for ci in range(3):
		var offset := float(ci) * 6.0
		draw_line(Vector2(cx + offset, cy - 8), Vector2(cx + offset + 4, cy + 10),
			claw_col, 2.0)


# ── 灯笼 ─────────────────────────────────────────────
func draw_lantern(pos: Vector2, body_col: Color = Color(0.82, 0.18, 0.1)) -> void:
	# 灯杆
	draw_rect(Rect2(pos.x - 1.5, pos.y - 22, 3, 22), Color(0.32, 0.22, 0.12))
	# 灯体
	var lw := 10.0
	var lh := 14.0
	var ly := pos.y - 22 - lh
	draw_rect(Rect2(pos.x - lw / 2, ly, lw, lh), body_col)
	# 上下箍
	draw_rect(Rect2(pos.x - lw / 2 - 1, ly - 2, lw + 2, 3),
		Color(0.28, 0.18, 0.08))
	draw_rect(Rect2(pos.x - lw / 2 - 1, ly + lh - 1, lw + 2, 3),
		Color(0.28, 0.18, 0.08))
	# 灯穗
	draw_line(Vector2(pos.x, ly + lh + 2), Vector2(pos.x, ly + lh + 8),
		Color(0.7, 0.15, 0.08), 1.5)
	# 光晕
	var gc := Vector2(pos.x, ly + lh / 2.0)
	for k in range(4):
		var r := 16.0 + float(k) * 14.0
		draw_circle(gc, r, Color(1.0, 0.6, 0.15, 0.05 * float(4 - k)))


# ── 水井 ─────────────────────────────────────────────
func draw_well(center: Vector2) -> void:
	var ww := 32.0
	var wh := 22.0
	var sc := Color(0.38, 0.36, 0.34)
	# 井壁（椭圆近似）
	draw_rect(Rect2(center.x - ww / 2, center.y - wh / 2, ww, wh), sc)
	# 上沿
	draw_rect(Rect2(center.x - ww / 2 - 3, center.y - wh / 2 - 2, ww + 6, 4),
		sc.lightened(0.1))
	# 暗洞
	draw_rect(Rect2(center.x - ww / 4, center.y - wh / 4, ww / 2, wh / 2),
		Color(0.04, 0.04, 0.06))
	# 支柱
	draw_rect(Rect2(center.x - ww / 2 - 2, center.y - wh / 2 - 28, 3, 28),
		Color(0.3, 0.2, 0.12))
	draw_rect(Rect2(center.x + ww / 2 - 1, center.y - wh / 2 - 28, 3, 28),
		Color(0.3, 0.2, 0.12))
	# 横梁
	draw_rect(Rect2(center.x - ww / 2 - 2, center.y - wh / 2 - 30, ww + 4, 3),
		Color(0.3, 0.2, 0.12))
	# 绳
	draw_line(Vector2(center.x + 2, center.y - wh / 2 - 28),
		Vector2(center.x + 2, center.y - 3), Color(0.42, 0.36, 0.22), 1.0)


# ── 稻草堆 ───────────────────────────────────────────
func draw_hay(center: Vector2, w: float = 24.0, h: float = 18.0) -> void:
	var hc := Color(0.62, 0.52, 0.22)
	# 底部方体
	draw_rect(Rect2(center.x - w / 2, center.y - h / 2, w, h), hc)
	# 顶部弧形
	draw_circle(Vector2(center.x, center.y - h / 2), w * 0.42, hc.lightened(0.04))
	# 捆绳
	draw_rect(Rect2(center.x - w / 2, center.y - 1, w, 2),
		Color(0.5, 0.35, 0.12))
	# 纹理线
	for si in range(4):
		var lx := center.x - w / 3.0 + float(si) * w / 4.0
		draw_line(Vector2(lx, center.y - h / 2 + 3),
			Vector2(lx, center.y + h / 2 - 2), hc.darkened(0.12), 1.0)


# ── 石径 ─────────────────────────────────────────────
func draw_stone_path(pts: Array, width: float = 26.0) -> void:
	if pts.size() < 2:
		return
	var path_col := Color(0.33, 0.31, 0.28)
	var stone_col := Color(0.28, 0.26, 0.23)
	# 路基
	for i in range(pts.size() - 1):
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[i + 1]
		var d := (b - a).normalized()
		var n := Vector2(-d.y, d.x) * width / 2.0
		var quad := PackedVector2Array([a + n, b + n, b - n, a - n])
		draw_colored_polygon(quad, path_col)
	# 铺石
	for i in range(pts.size() - 1):
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[i + 1]
		var dist := a.distance_to(b)
		var cnt := int(dist / 14.0)
		for j in range(cnt):
			var t := float(j) / float(cnt)
			var p := a.lerp(b, t)
			var hv := (i * 1000 + j * 3571 + 77) % 997
			var ox := float(hv % 10) - 5.0
			hv = (hv * 31 + 101) % 997
			var oy := float(hv % 8) - 4.0
			var sw := 5.0 + float(hv % 4)
			var sh := 4.0 + float(hv % 3)
			draw_rect(Rect2(p.x + ox - sw / 2, p.y + oy - sh / 2, sw, sh),
				stone_col)


# ── 草丛 ─────────────────────────────────────────────
func draw_grass(pos: Vector2, col: Color = Color(0.14, 0.25, 0.08)) -> void:
	for i in range(5):
		var bx := pos.x - 6.0 + float(i) * 3.0
		var bh := 5.0 + float((i * 7 + 3) % 5)
		var tip_off := float((i * 3 + 1) % 5) - 2.0
		draw_line(Vector2(bx, pos.y), Vector2(bx + tip_off, pos.y - bh),
			col, 1.5)
