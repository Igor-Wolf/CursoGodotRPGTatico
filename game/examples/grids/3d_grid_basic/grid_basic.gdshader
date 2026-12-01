shader_type spatial;

uniform vec3 grid_color: source_color = vec3(1.0);
uniform float grid_alpha = 0.4;
uniform float grid_size = 1;

varying vec3 world_pos;

void vertex() {
	// Called for every vertex the material is visible on.
	
	// Figure out exactly where we are on our grid displaying mesh
	world_pos = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	
}

void fragment() {
	// Called for every pixel the material is visible on.
	
	// Figure out if we re on a cell , or on a edge between cells
	vec2 grid = abs(fract(world_pos.xz / grid_size - 0.5) - 0.5) / fwidth(world_pos.xz / grid_size);
	float line = min(grid.x , grid.y);
	float mask = clamp(line, 0.0, 1.0);
	
	// Make color and alpha calculations 
	ALBEDO = grid_color;
	ALPHA = mask * grid_alpha;
}
