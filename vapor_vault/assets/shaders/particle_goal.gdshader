shader_type particles

uniform float time
uniform vec4 goal_color : source_color

void vertex() {
	VELOCITY = VELOCITY * (1.0 - LIFETIME * 0.3)
	COLOR = goal_color * (1.0 - LIFETIME * 0.5)
	COLOR.a *= (1.0 - LIFETIME) * 0.7
	SIZE = SIZE * (1.0 + sin(TIME * 4.0 + INDEX * 0.5) * 0.2)
	TRANSFORM[0].x = cos(TIME * 2.0 + INDEX) * 0.15
	TRANSFORM[1].y = sin(TIME * 2.0 + INDEX) * 0.15
}

void fragment() {
}