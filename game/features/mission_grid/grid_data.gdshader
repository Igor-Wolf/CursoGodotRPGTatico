shader_type spatial;
// render_mode depth_test_disabled;

uniform vec3 grid_color: source_color = vec3(1.0);
uniform float grid_alpha = 0.4;
uniform float cell_size = 1;
uniform sampler2D color_data_map: filter_nearest;
uniform vec2 map_size = vec2(20,20);
uniform vec2 map_origin = vec2(0,0);


varying vec3 world_pos;

void vertex() {
	// Called for every vertex the material is visible on.
	
	// Figure out exactly where we are on our grid displaying mesh
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	
}

void fragment() {
	// Called for every pixel the material is visible on.
	
	// Figure out if we re on a cell , or on a edge between cells
	vec2 grid = abs(fract(world_pos.xz / cell_size - 0.5) - 0.5) / fwidth(world_pos.xz / cell_size);
	float line = min(grid.x , grid.y);
	
	// Map world to texture
	vec2 cell_coord = floor(world_pos.xz / cell_size);
	vec2 data_uv = (cell_coord - map_origin + 0.5) / map_size;
	vec4 color_data = texture(color_data_map, data_uv);
	
	float mask = clamp(line, 0.0, 1.0);
	
	// Make color and alpha calculations 
	ALBEDO = color_data.xyz;
	ALPHA = mask * grid_alpha * color_data.a;
}
