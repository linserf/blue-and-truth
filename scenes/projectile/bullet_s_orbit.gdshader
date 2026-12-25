shader_type particles;
render_mode disable_velocity;

// Half the width and height of the orbit. Equal values produce a circle.
uniform vec2 orbit_radii = vec2(15.0, 2);
// Positive turns orbit clockwise on screen because 2D Y points down.
uniform float turns_per_second : hint_range(-4.0, 4.0, 0.05) = 0.65;


vec3 _orbit_position(float index) {
	// The golden-ratio step fills the ring for any particle amount without a
	// second count uniform that could drift out of sync with GPUParticles2D.
	float phase = TAU * (index * 0.618033988749895 + TIME * turns_per_second);
	return vec3(orbit_radii.x * cos(phase), orbit_radii.y * sin(phase), 0.0);
}


void start() {
	COLOR = vec4(1.0);
	TRANSFORM = EMISSION_TRANSFORM;
	TRANSFORM[3] = EMISSION_TRANSFORM * vec4(_orbit_position(float(INDEX)), 1.0);
}


void process() {
	// Emit from, and keep the orbit in, the emitter's current coordinate frame.
	COLOR = vec4(1.0);
	TRANSFORM = EMISSION_TRANSFORM;
	TRANSFORM[3] = EMISSION_TRANSFORM * vec4(_orbit_position(float(INDEX)), 1.0);
}
