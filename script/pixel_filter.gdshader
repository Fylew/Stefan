shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;
uniform float pixel_size = 4.0;

void fragment() {
	vec2 screen_px = 1.0 / SCREEN_PIXEL_SIZE;
	vec2 block = floor(SCREEN_UV * screen_px / pixel_size);
	vec2 uv = (block + vec2(0.5)) * pixel_size * SCREEN_PIXEL_SIZE;
	COLOR = texture(screen_texture, uv);
}
