shader_type canvas_item;
// The dark inside the blanket fort (`FortInside`): `amount` of night over everything, with a round of a flashlight's light
// at `spot` (screen px) when `radius` is more than zero.

uniform vec2 spot = vec2(640.0, 360.0);
uniform float radius = 0.0;
uniform float amount = 0.0;
uniform vec2 view = vec2(1280.0, 720.0);

void fragment() {
	float lit = 0.0;
	if (radius > 1.0) {
		float d = distance(UV * view, spot);
		lit = 1.0 - smoothstep(radius * 0.55, radius, d);
	}
	COLOR = vec4(0.02, 0.015, 0.05, amount * (1.0 - lit * 0.97));
}
