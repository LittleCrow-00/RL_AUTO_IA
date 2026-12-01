shader_type canvas_item

uniform float dissolve_progress : hint_range(0.0, 1.0) = 0.0
uniform vec4 dissolve_color : source_color = vec4(0.2, 0.9, 0.7, 1.0)
uniform sampler2D noise_texture
uniform float time

void fragment() {
	vec4 tex = texture(TEXTURE, UV)
	
	if (tex.a < 0.01) {
		discard
	}
	
	float noise = texture(noise_texture, UV * 4.0 + vec2(time * 0.5, 0.0)).r
	float threshold = dissolve_progress + noise * 0.15
	
	if (threshold > 1.0) {
		discard
	}
	
	vec3 color = mix(tex.rgb, dissolve_color.rgb, smoothstep(0.85, 1.0, threshold))
	COLOR = vec4(color, tex.a * (1.0 - smoothstep(0.9, 1.0, threshold)))
}

void vertex() {
	VERTEX += vec2(sin(TIME * 10.0 + VERTEX.y * 0.1) * 0.5, 0.0) * dissolve_progress
}