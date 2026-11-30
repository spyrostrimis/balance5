shader_type canvas_item;
render_mode unshaded;

uniform sampler2D battlefield : hint_screen_texture, filter_linear_mipmap;
uniform float progress : hint_range(0.0, 1.0) = 0.0;
uniform float scene_alpha = 1.0;
uniform bool radial = false;

void fragment() {
	vec3 cave = texture(TEXTURE, UV).rgb;
	COLOR = vec4(cave, scene_alpha);
	if (progress > 0.0 && progress < 1.0) {
		float width = 1.0 / SCREEN_PIXEL_SIZE.x;
		vec3 field = texture(battlefield, SCREEN_UV).rgb;
		float band = width * 0.068;
		float edge = mix(-band, width + band, progress);
		float distance_px = UV.x * width - edge;
		vec2 blur_axis = vec2(1.0, 0.0);
		float start_fade = 1.0;
		float finish_fade = 0.0;
		if (radial) {
			vec2 p = (UV - vec2(0.5)) / SCREEN_PIXEL_SIZE;
			float angle = fract(atan(p.x, -p.y) / TAU + 1.0);
			float circumference = max(TAU * length(p), 1.0);
			// Measure from the nearest side of the swept sector, including
			// the fixed seam at twelve o'clock.
			float from_midpoint = fract(angle - progress * 0.5 + 0.5) - 0.5;
			distance_px = (abs(from_midpoint) - progress * 0.5) * circumference;
			band = min(band, max(1.0, circumference * 0.18));
			float edge_angle = from_midpoint < 0.0 ? 0.0 : TAU * progress;
			blur_axis = vec2(cos(edge_angle), sin(edge_angle));
			start_fade = smoothstep(0.0, 0.055, progress);
			finish_fade = smoothstep(0.945, 1.0, progress);
		}
		float blur = (1.0 - smoothstep(0.0, band, abs(distance_px))) * start_fade * (1.0 - finish_fade);
		vec2 dx = blur_axis * SCREEN_PIXEL_SIZE * (width * 0.019 * blur);
		vec3 soft_cave = cave * 0.34
			+ (texture(TEXTURE, UV - dx).rgb + texture(TEXTURE, UV + dx).rgb) * 0.24
			+ (texture(TEXTURE, UV - dx * 2.0).rgb + texture(TEXTURE, UV + dx * 2.0).rgb) * 0.09;
		cave = mix(cave, soft_cave, blur);
		field = mix(field, textureLod(battlefield, SCREEN_UV, 4.8 * blur).rgb, blur);
		vec3 blend = 1.0 - smoothstep(vec3(-band), vec3(band),
			vec3(distance_px) + band * vec3(0.12, 0.0, -0.12));
		COLOR = vec4(mix(cave, field, mix(blend * start_fade, vec3(1.0), finish_fade)), 1.0);
	} else if (progress >= 1.0) {
		COLOR.a = 0.0;
	}
}
