extends RefCounted
## Original small prop layers on the same logical grid as the existing rooms.
const INK := Color("242a29")
const PAPER := Color("d2c7a6")
const WOOD := Color("725840")
const RED := Color("a46b55")
const GOLD := Color("c5a044")

static func r(c: CanvasItem, x: float, y: float, w: float, h: float, color: Color) -> void:
	c.draw_rect(Rect2(roundf(x), roundf(y), w, h), color)

static func paint(c: CanvasItem, entry: Dictionary, value: int, elapsed: float, motion: bool) -> void:
	var box: Array = entry["rect"]
	var x := float(box[0])
	var y := float(box[1])
	var w := float(box[2])
	var h := float(box[3])
	var shake := roundf(sin(elapsed * 38.0) * maxf(0.0, 1.0 - elapsed * 1.5) * 2.0) if motion else 0.0
	match str(entry["style"]):
		"fridge":
			if value == 1:
				r(c, 42, 100, 82, 102, Color("555c50"))
				r(c, 46, 103, 75, 4, Color("e4ddb3"))
				for yy in [124, 151, 181]:
					r(c, 47, yy, 68, 3, PAPER)
				r(c, 53, 134, 16, 16, Color("9da182"))
				r(c, 86, 169, 20, 11, PAPER)
				r(c, 124, 97, 13, 106, Color("c3bfa8"))
				r(c, 60 + shake, 109, 8, 7, RED)
		"papers":
			var bill_x := x if value == 1 else x+8
			var pay_x := x+29 if value == 1 else x+3
			r(c,bill_x,y+2,29,23,PAPER)
			for yy in [8,12,16,20]: r(c,bill_x+4,y+yy,21,1,INK)
			r(c,pay_x,y,27,17,Color("ded6b5"))
			c.draw_string(ThemeDB.fallback_font,Vector2(pay_x+4,y+11),"PAY",HORIZONTAL_ALIGNMENT_LEFT,-1,8,INK)
		"curtains":
			if value == 1:
				r(c, 285, 27, 175, 111, Color("b9bdb3"))
				r(c, 287, 85, 171, 53, Color("8d9b8a"))
				r(c, 366, 25, 5, 114, PAPER)
				r(c, 280, 25, 20, 119, Color("6e746d"))
				r(c, 446, 25, 20, 119, Color("777d75"))
				c.draw_colored_polygon(PackedVector2Array([Vector2(300,139),Vector2(446,139),Vector2(515,237),Vector2(390,237)]), Color(0.9,0.87,0.67,0.13))
		"bell":
			r(c, x + 3, y + h - 6, w - 6, 4, INK)
			r(c, x + 7, y + h - 15 + shake, w - 14, 10, Color("a3ada4"))
			r(c, x + w/2 - 2, y + h - 19 + shake, 4, 5, GOLD)
			if entry.get("returning",false):
				r(c,x+34,y+8,27,17,PAPER)
				c.draw_string(ThemeDB.fallback_font,Vector2(x+36,y+17),"YES.",HORIZONTAL_ALIGNMENT_LEFT,-1,8,INK)
		"stool":
			if motion and elapsed < 0.35:
				r(c, x + 2 + shake, y + 4, w - 8, 9, RED)
			if value == 1:
				r(c, x + 7, y + h - 5, 22, 3, PAPER)
				r(c, x + 9, y + h - 7, 17, 2, PAPER.darkened(0.2))
		"coasters":
			if value < 3:
				for i in range(value + 1):
					r(c, x + 6 + (shake if i == value else 0.0), y + h - 6 - i*4, w - 12, 3, PAPER if i%2 == 0 else WOOD)
			else:
				for i in range(3):
					r(c, x + 1 + i*7, y + h - 8 + (i%2)*3, w - 18, 3, PAPER)
			if entry.get("returning",false) and int(entry.get("milestone",0)) == 1:
				r(c,x-15,y+h-5,17,3,PAPER)
		"lights":
			# An additional near strand, separate from the unchanged background.
			var points := PackedVector2Array()
			for xx in range(10,520,24):
				var yy := 8.0+sin(float(xx)/522.0*PI)*23.0
				points.append(Vector2(xx,yy))
				if value == 0: r(c,xx-3,yy+1,8,8,Color(0.85,0.62,0.29,0.3))
				r(c,xx,yy+2,3,5,Color("f1d59b") if value == 0 else Color("615749"))
			c.draw_polyline(points,INK,1,false)
			r(c, x + 6, y + 4, 14, 23, WOOD)
			r(c, x + 10, y + (7 if value == 0 else 16), 6, 8, PAPER)
		"label":
			var tilt := 4 if value == 0 else 0
			r(c, x + 8, y + 2, 8, 8, GOLD)
			r(c, x + 5, y + 10, 15, h - 12, Color("506951"))
			c.draw_colored_polygon(PackedVector2Array([Vector2(x+5,y+22),Vector2(x+20,y+22+tilt),Vector2(x+20,y+34+tilt),Vector2(x+5,y+34)]), PAPER)
