shader_type particles

uniform float time
uniform vec4 base_color : source_color

void vertex() {
	TRANSFORM[0].x = cos(TIME * 3.0 + INDEX * 0.1) * 0.5
	TRANSFORM[1].y = sin(TIME * 3.0 + INDEX * 0.1) * 0.5
	VELOCITY = VELOCITY * (1.0 - LIFETIME * 0.5)
	COLOR = base_color * (1.0 - LIFETIME)
	COLOR.a *= (1.0 - LIFETIME) * 0.8
	SIZE = SIZE * (1.0 - LIFETIME * 0.3)
}

void fragment() {
}