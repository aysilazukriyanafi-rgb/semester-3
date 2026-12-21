shader_type canvas_item;
// Kilau emas yang berjalan pelan di bagian emas (topi, rompi) skin Raja Emas.
uniform bool shimmer = false;

vec3 rgb2hsv(vec3 c) {
	vec4 K = vec4(0.0, -1.0 / 3.0, 2.0 / 3.0, -1.0);
	vec4 p = mix(vec4(c.bg, K.wz), vec4(c.gb, K.xy), step(c.b, c.g));
	vec4 q = mix(vec4(p.xyw, c.r), vec4(c.r, p.yzx), step(p.x, c.r));
	float d = q.x - min(q.w, q.y);
	return vec3(abs(q.z + (q.w - q.y) / (6.0 * d + 1e-6)), d / (q.x + 1e-6), q.x);
}

void fragment() {
	if (shimmer) {
		vec3 hsv = rgb2hsv(COLOR.rgb);
		if (hsv.x > 0.09 && hsv.x < 0.18 && hsv.y > 0.35 && hsv.z > 0.65) {
			float k = fract(UV.x * 0.9 + UV.y * 0.6 - TIME * 0.55);
			float band = smoothstep(0.0, 0.06, k) * (1.0 - smoothstep(0.06, 0.16, k));
			COLOR.rgb += vec3(band * 0.55);
		}
	}
}
