shader_type canvas_item;
render_mode unshaded;

uniform vec4 cell_uv;
uniform vec2 left_eye;
uniform vec2 right_eye;
uniform vec2 mouth;
uniform bool blink = false;
uniform int mouth_shape = 0;
uniform bool cigarette = false;
uniform int smoke_stage = 0;
uniform float smoke_progress = 0.0;

// Every actor samples one 64px grid. The same source head is reused in all
// frames; only local eyelid/mouth pixels and a separate smoke effect change.
void fragment() {
	vec2 p = clamp(floor((UV - cell_uv.xy) / cell_uv.zw * 64.0), vec2(0.0), vec2(63.0));
	bool effect_pixel = false;
	vec2 at = cell_uv.xy + ((p + vec2(0.5)) / 64.0) * cell_uv.zw;
	vec4 col = texture(TEXTURE, at);
	if (blink) {
		vec2 eye = abs(p.x - left_eye.x) < abs(p.x - right_eye.x) ? left_eye : right_eye;
		if (abs(p.x - eye.x) <= 2.0 && abs(p.y - eye.y) <= 1.0) {
			col = texture(TEXTURE, cell_uv.xy + ((vec2(p.x, eye.y + 3.0) + vec2(0.5)) / 64.0) * cell_uv.zw);
			if (p.y == eye.y) { col.rgb *= 0.36; }
		}
	}
	if (mouth_shape > 0 && abs(p.x - mouth.x) <= 1.0 + float(mouth_shape) && p.y >= mouth.y && p.y < mouth.y + float(mouth_shape)) {
		col = vec4(0.13, 0.10, 0.10, 1.0);
	}
	if (cigarette) {
		vec2 tip = mouth + vec2(9.0, 0.0);
		if (p.y == mouth.y && p.x >= mouth.x + 3.0 && p.x <= tip.x) {
			col = vec4(0.82, 0.81, 0.68, 1.0);
			if (p.x < mouth.x + 5.0) { col.rgb = vec3(0.60, 0.43, 0.25); }
			if (p.x == tip.x) { col.rgb = smoke_stage == 1 ? vec3(0.96, 0.48, 0.20) : vec3(0.55, 0.29, 0.18); }
		}
		if (smoke_stage == 3) {
			for (int i = 0; i < 3; i++) {
				vec2 puff = tip + vec2(float(i * 2) + floor(smoke_progress * 3.0), -3.0 - float(i * 5) - floor(smoke_progress * 7.0));
				if (abs(p.x - puff.x) <= 1.0 && abs(p.y - puff.y) <= 1.0) {
					col = vec4(vec3(0.60, 0.65, 0.62), 0.60 - float(i) * 0.12);
					effect_pixel = true;
				}
			}
		}
	}
	// Alpha testing removes removal-tool halos and keeps sprite edges crisp.
	if (col.a < 0.90 && !effect_pixel) { discard; }
	COLOR = col;
}
