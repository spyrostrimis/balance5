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
		if (radial) {
			vec2 p = (UV - vec2(0.5)) / SCREEN_PIXEL_SIZE;
			float angle = fract(atan(p.x, -p.y) / TAU + 1.0);
			float circumference = max(TAU * length(p), 1.0);
			float distance_px = (angle - progress) * circumference;
			float reveal = 1.0 - smoothstep(-46.0, 46.0, distance_px);
			reveal *= smoothstep(0.0, 13.0, angle * circumference);
			float dark = 1.0 - smoothstep(8.0, 58.0, abs(distance_px));
			float fade = smoothstep(0.0, 0.055, progress) * (1.0 - smoothstep(0.945, 1.0, progress));
			COLOR = vec4(mix(cave, field, reveal) * (1.0 - 0.98 * dark * fade), 1.0);
		} else {
			float band = width * 0.068;
			float edge = mix(-band, width + band, progress);
			float distance_px = UV.x * width - edge;
			float blur = 1.0 - smoothstep(0.0, band, abs(distance_px));
			vec2 dx = vec2(0.019, 0.0) * blur;
			vec3 soft_cave = cave * 0.34
				+ (texture(TEXTURE, UV - dx).rgb + texture(TEXTURE, UV + dx).rgb) * 0.24
				+ (texture(TEXTURE, UV - dx * 2.0).rgb + texture(TEXTURE, UV + dx * 2.0).rgb) * 0.09;
			cave = mix(cave, soft_cave, blur);
			field = mix(field, textureLod(battlefield, SCREEN_UV, 4.8 * blur).rgb, blur);
			vec3 blend = vec3(
				1.0 - smoothstep(-band, band, distance_px + band * 0.12),
				1.0 - smoothstep(-band, band, distance_px),
				1.0 - smoothstep(-band, band, distance_px - band * 0.12));
			COLOR = vec4(mix(cave, field, blend), 1.0);
		}
	} else if (progress >= 1.0) {
		COLOR.a = 0.0;
	}
}
