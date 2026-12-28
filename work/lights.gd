func dusk(env):
	var sky_shader=Shader.new()
	sky_shader.code="""shader_type sky;
uniform sampler2D city : source_color, filter_linear_mipmap;
void sky(){
	vec3 ray=normalize(EYEDIR);
	float h=asin(clamp(ray.y,-1.0,1.0));
	float a=atan(ray.x,abs(ray.z)+0.00001);
	vec2 uv=vec2(0.407+a*.49,.844-h*.868);
	vec3 sky=texture(city,clamp(uv,vec2(.001),vec2(.999))).rgb;
	float blend=smoothstep(.35,.48,abs(uv.x-.5))+smoothstep(.88,1.0,uv.y)+1.-smoothstep(.0,.11,uv.y);
	COLOR=mix(sky*1.14,vec3(.014,.019,.066),clamp(blend,0.,1.));
}"""
	var skymat=ShaderMaterial.new()
	skymat.shader=sky_shader
	skymat.set_shader_parameter("city",acquire("skyline"))
	env.sky.sky_material=skymat
	env.glow_enabled=true
	env.glow_intensity=.74
	env.glow_bloom=.058
	env.glow_hdr_threshold=.91
	env.glow_strength=1.05
	env.ssao_enabled=true
	env.ssao_radius=.92
	env.ssao_intensity=2.1
	env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure=1.06
	env.tonemap_white=4.
	env.fog_light_color=Color("805789")
	env.fog_light_energy=.75
	env.fog_density=.011
	env.fog_sky_affect=.0
	env.ambient_light_energy=.52
	env.ambient_light_color=Color("8da3e5")
	for side in [-1,1]:
		for i in range(-5,6):
			var source=OmniLight3D.new()
			add_child(source)
			source.position=Vector3(side*6.86,3.7,i*8)
			source.light_color=Color("ffb454")
			source.light_energy=5.1
			source.omni_range=7.6
			source.omni_attenuation=1.45
			source.distance_fade_enabled=true
			source.distance_fade_begin=27
			source.distance_fade_length=12
		for i in [23,38]:
			var beacon=OmniLight3D.new()
			add_child(beacon)
			beacon.position=Vector3(0,2.77,(i-1.6)*side)
			beacon.light_color=BLUE if side>0 else RED
			beacon.light_energy=4.
			beacon.omni_range=8.
			beacon.omni_attenuation=1.47
	var keylight=OmniLight3D.new()
	cam.add_child(keylight)
	keylight.position=Vector3(-.12,.07,-.12)
	keylight.light_color=Color("ffd4ac")
	keylight.light_energy=.079
	keylight.omni_range=.64
	keylight.omni_attenuation=1.

