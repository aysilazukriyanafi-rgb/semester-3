shader_type canvas_item;
// Mewarnai ulang HANYA topi, rompi, dan celana (warna cokelat muda).
uniform float hue : hint_range(0.0, 1.0) = 0.6;
uniform float saturation : hint_range(0.0, 1.0) = 0.7;
uniform float brightness : hint_range(0.5, 1.8) = 1.0;
uniform bool active = false;

vec3 rgb2hsv(vec3 c) {
	vec4 K = vec4(0.0, -1.0 / 3.0, 2.0 / 3.0, -1.0);
	vec4 p = mix(vec4(c.bg, K.wz), vec4(c.gb, K.xy), step(c.b, c.g));
	vec4 q = mix(vec4(p.xyw, c.r), vec4(c.r, p.yzx), step(p.x, c.r));
	float d = q.x - min(q.w, q.y);
	return vec3(abs(q.z + (q.w - q.y) / (6.0 * d + 1e-6)), d / (q.x + 1e-6), q.x);
}

vec3 hsv2rgb(vec3 c) {
	vec3 p = abs(fract(c.xxx + vec3(1.0, 2.0 / 3.0, 1.0 / 3.0)) * 6.0 - 3.0);
	return c.z * mix(vec3(1.0), clamp(p - 1.0, 0.0, 1.0), c.y);
}

void fragment() {
	if (active) {
		vec3 hsv = rgb2hsv(COLOR.rgb);
		if (hsv.x > 0.069 && hsv.x < 0.14 && hsv.y < 0.75 && hsv.y > 0.15) {
			COLOR.rgb = hsv2rgb(vec3(hue, saturation, min(hsv.z * brightness, 1.0)));
		}
	}
}
