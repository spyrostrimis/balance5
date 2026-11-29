shader_type canvas_item;

// Lift the painted enamel and cloth, retaining the light-to-dark modelling in each frame.
instance uniform bool red_faction = false;

void fragment() {
	vec3 paint = COLOR.rgb;
	float blue = smoothstep(0.016, 0.10, paint.b - max(paint.r, paint.g * 0.96));
	float red = smoothstep(0.025, 0.13, paint.r - max(paint.g * 1.48, paint.b * 1.38));
	float value = max(paint.r, max(paint.g, paint.b));
	float enamel = min(1.0, 1.42 * pow(value, 0.85));
	vec3 cobalt = vec3(0.032, 0.37 + 0.18 * value, 1.0) * enamel;
	vec3 scarlet = vec3(1.0, 0.12 + 0.18 * value, 0.065) * enamel;
	COLOR.rgb = red_faction ? mix(paint, scarlet, red * 0.78) : mix(paint, cobalt, blue * 0.84);
}
