shader_type canvas_item;
render_mode unshaded;

uniform float progress : hint_range(0.0, 1.0) = 0.0;
uniform bool radial = false;
uniform float feather_px = 10.0;

void fragment() {
	vec2 pixel = SCREEN_PIXEL_SIZE;
	float edge = feather_px * pixel.x;
	float distance_from_start = UV.x;
	float start_edge = 1.0;
	if (radial) {
		vec2 p = (UV - vec2(0.5)) / pixel;
		distance_from_start = fract(atan(p.x, -p.y) / TAU + 1.0);
		edge = min(0.025, feather_px / max(TAU * length(p), 1.0));
		start_edge = 1.0 - smoothstep(0.0, edge, distance_from_start);
	}
	float revealed = 1.0 - smoothstep(progress - edge, progress + edge, distance_from_start);
	if (radial) {
		revealed *= 1.0 - start_edge;
	}
	if (progress <= 0.0) {
		revealed = 0.0;
	} else if (progress >= 1.0) {
		revealed = 1.0;
	}
	COLOR = vec4(texture(TEXTURE, UV).rgb, 1.0 - revealed);
}
