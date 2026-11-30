shader_type canvas_item;
render_mode unshaded;

uniform float darkness : hint_range(0.0, 1.0) = 0.0;
uniform bool closing = true;

void fragment() {
	vec2 offset = abs(UV * 2.0 - 1.0);
	vec2 squared = offset * offset;
	float radius = pow(dot(squared, squared), 0.25) / 1.189207;
	float aperture = mix(1.13, -0.13, darkness);
	float opacity = closing ? smoothstep(aperture - 0.13, aperture + 0.13, radius) : darkness;
	COLOR = vec4(0.0, 0.0, 0.0, opacity);
}
