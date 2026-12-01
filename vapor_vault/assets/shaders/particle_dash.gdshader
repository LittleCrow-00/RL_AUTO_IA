shader_type particles

uniform float time
uniform vec4 trail_color : source_color

void vertex() {
	VELOCITY = VELOCITY * (1.0 - LIFETIME * 0.8)
	COLOR = trail_color * (1.0 - LIFETIME * 1.2)
	COLOR.a *= (1.0 - LIFETIME) * 0.6
	SIZE = SIZE * (1.0 - LIFETIME * 0.5)
	TRANSFORM[0].x = cos(TIME * 8.0 + INDEX) * 0.3
	TRANSFORM[1].y = sin(TIME * 8.0 + INDEX) * 0.3
}

void fragment() {
}