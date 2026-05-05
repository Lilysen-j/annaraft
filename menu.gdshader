shader_type canvas_item;
uniform sampler2D screen:hint_screen_texture;
void vertex() {
	// Called for every vertex the material is visible on.
}

void fragment() {
	// Called for every pixel the material is visible on.
	COLOR = vec4(texture(screen,SCREEN_UV ).r,texture(screen,SCREEN_UV).g ,texture(screen,SCREEN_UV - vec2(-0.01,0.01)).b,1.0);
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
