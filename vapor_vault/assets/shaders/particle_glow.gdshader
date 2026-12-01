shader_type particles

uniform float time

void vertex() {
	VELOCITY = VELOCITY * (1.0 - LIFETIME * 0.3)
	COLOR = COLOR * (1.0 - LIFETIME * 0.4)
	COLOR.a *= (1.0 - LIFETIME) * 0.6
	SIZE = SIZE * (1.0 + sin(TIME * 3.0 + INDEX) * 0.4)
	TRANSFORM[0].x = cos(TIME * 2.0 + INDEX) * 0.3
	TRANSFORM[1].y = sin(TIME * 2.0 + INDEX) * 0.3
}

void fragment() {
}