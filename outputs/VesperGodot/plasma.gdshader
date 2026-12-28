shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never;
instance uniform float strength=1.;
void fragment(){
 float t=abs(2.*UV.x-1.);
 ALBEDO=vec3(.39,.09,.96)*exp(-4.3*t)+vec3(.95,.85,1.)*(1.-smoothstep(.032,.15,t));
 ALPHA=strength*(1.-smoothstep(.74,1.,t));
}
