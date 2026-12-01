shader_type particles

uniform float time
uniform vec4 spark_color : source_color

void vertex() {
	VELOCITY = VELOCITY * (1.0 - LIFETIME * 0.9)
	COLOR = spark_color * (1.0 - LIFETIME)
	COLOR.a *= (1.0 - LIFETIME) * 0.9
	SIZE = SIZE * (1.0 - LIFETIME * 0.4)
	TRANSFORM[0].x = cos(TIME * 12.0 + INDEX) * 0.2
	TRANSFORM[1].y = sin(TIME * 12.0 + INDEX) * 0.2
}

void fragment() {
}