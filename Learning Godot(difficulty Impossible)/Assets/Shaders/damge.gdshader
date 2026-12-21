shader_type canvas_item;

uniform vec4 hit_color : source_color = vec4(1, 1, 1, 1);
uniform float range : hint_range(0.0, 1.0) = 0.0;

void vertex() {
	// Called for every vertex the material is visible on.
}

void fragment() {
	vec4 tex_color = texture(TEXTURE, UV);
	vec3 final_rgb = mix(tex_color.rgb, hit_color.rgb, range);
	COLOR = vec4(final_rgb, tex_color.a);
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
