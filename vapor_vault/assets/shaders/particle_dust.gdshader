shader_type particles

uniform float time

void vertex() {
	VELOCITY = VELOCITY * (1.0 - LIFETIME * 0.2)
	COLOR = COLOR * (1.0 - LIFETIME * 0.5)
	COLOR.a *= (1.0 - LIFETIME) * 0.5
	SIZE = SIZE * (1.0 + sin(TIME * 2.0 + INDEX) * 0.3)
	TRANSFORM[0].x = cos(TIME * 1.5 + INDEX * 0.5) * 0.2
	TRANSFORM[1].y = sin(TIME * 1.5 + INDEX * 0.5) * 0.2
}

void fragment() {
}