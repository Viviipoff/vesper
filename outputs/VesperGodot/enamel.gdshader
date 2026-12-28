shader_type spatial;
render_mode cull_disabled;
varying vec3 local_pos;
varying vec3 enamel;
float rnd(vec3 a) {
	a=fract(a*vec3(.1031,.11369,.13787));
	a+=dot(a,a.yzx+19.19);
	return fract((a.x+a.y)*a.z);
}
float grain(vec3 p) {
	vec3 i=floor(p),f=fract(p);
	f=f*f*(3.-2.*f);
	vec3 u=vec3(1.,0.,0.);
	return mix(mix(mix(rnd(i),rnd(i+u),f.x),mix(rnd(i+u.yxz),rnd(i+u+u.yxz),f.x),f.y),
	mix(mix(rnd(i+u.yzx),rnd(i+u+u.yzx),f.x),mix(rnd(i+u.yxz+u.yzx),rnd(i+vec3(1.)),f.x),f.y),f.z);
}
void vertex(){
	local_pos=VERTEX;
	enamel=clamp(COLOR.rgb,vec3(.001),vec3(1.));
}
void fragment(){
	vec3 p=local_pos;
	float gold=smoothstep(.42,.68,enamel.r)*smoothstep(.06,.25,enamel.r-enamel.b);
	float patina=grain(p*24.)*.57+grain(p*6.)*.43;
	float detail=1.-smoothstep(.003,.019,length(fwidth(p)));
	float scoring=grain(p*vec3(157.,190.,19.));
	float edge=pow(max(0.001,1.-clamp(abs(dot(NORMAL,VIEW)),0.,1.)),3.);
	vec3 base=pow(max(vec3(.001),enamel),vec3(2.2));
	base*=.75+.46*patina+(scoring-.5)*detail*.41;
	base=mix(base,vec3(.055,.105,.115),gold*smoothstep(.62,.86,patina)*.77);
	ALBEDO=base;
	METALLIC=.095+.61*gold;
	ROUGHNESS=clamp(.65-.37*gold+.21*(patina-.5)+.19*detail*(scoring-.5),.18,.88);
	EMISSION=edge*mix(vec3(.028,.052,.082),vec3(.22,.105,.035),gold)+.025*base;
}

