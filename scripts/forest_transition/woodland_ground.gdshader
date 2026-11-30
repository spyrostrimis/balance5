shader_type canvas_item;
render_mode unshaded;

uniform sampler2D grass : source_color, repeat_enable, filter_linear_mipmap;
varying vec2 world_px;

void vertex() {
	world_px = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	vec3 paint = texture(grass, world_px / 512.0).rgb;
	float light = mix(0.72, 1.0, smoothstep(-125.0, 0.0, world_px.x));
	COLOR = vec4(paint * light, 1.0 - smoothstep(-1.0, 24.0, world_px.x));
}
