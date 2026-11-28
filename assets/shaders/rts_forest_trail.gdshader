shader_type canvas_item;

// The road and its branches share the clearing's painted earth in world coordinates.
// UV still follows each road so its own painted verge defines the outer edge.
uniform sampler2D clearing : source_color, repeat_disable;
instance uniform bool pixel_art = false;
varying vec2 world_position;

void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	vec2 p = pixel_art ? floor(world_position) : world_position;
	// Mirror a patch inside the clearing, keeping its original brush scale at any road width.
	vec2 patch = abs(fract(p / vec2(173.0, 129.0)) * 2.0 - 1.0);
	vec2 earth_uv = vec2(0.35, 0.35) + patch * vec2(0.23, 0.22);
	vec3 earth = texture(clearing, earth_uv).rgb;
	if (pixel_art) {
		earth = floor(earth * 32.0 + 0.5) / 32.0;
	}
	float edge = min(UV.y, 1.0 - UV.y);
	float wear = sin(dot(p, vec2(0.071, 0.113))) * 0.026
			+ sin(dot(p, vec2(-0.25, 0.19))) * 0.018;
	float margin = smoothstep(0.012 + wear, 0.08 + wear, edge);
	// Incoming COLOR already carries both the road strip alpha and the line's end fade.
	COLOR = vec4(earth * (0.91 + 0.12 * smoothstep(0.04, 0.27, edge)), COLOR.a * margin);
}
