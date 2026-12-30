shader_type spatial;
render_mode cull_disabled;
uniform vec3 tint:source_color;
uniform float power;
void fragment(){
 vec3 n=normalize(NORMAL);
 float edge=pow(1.-abs(dot(n,VIEW)),2.);
 float gleam=pow(max(0.,dot(reflect(-VIEW,n),normalize(vec3(.4,.6,.7)))),5.);
 vec3 aqua=mix(vec3(.006,.22,.31),vec3(.23,1.,.88),clamp(.58+n.y*.74+n.x*.31,0.,1.));
 ALBEDO=aqua*.44;
 EMISSION=mix(aqua,tint,.27*power)*(.81+.86*power+.17*sin(TIME*4.))+gleam*1.6+edge*.43;
 METALLIC=.48;
 ROUGHNESS=.14;
}