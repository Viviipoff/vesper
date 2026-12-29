shader_type spatial;
render_mode cull_disabled,depth_draw_never;
void fragment(){
 vec3 n=normalize(cross(dFdx(VERTEX),dFdy(VERTEX)));
 float rim=pow(1.-abs(dot(n,VIEW)),2.);
 float vein=smoothstep(.88,1.,sin(UV.y*24.+UV.x*21.+sin(UV.x*31.)*.4));
 float facet=.45+.45*dot(n,normalize(vec3(.44,.8,.36)));
 ALBEDO=mix(vec3(.018,.19,.32),vec3(.23,.68,.85),facet);
 EMISSION=vec3(.18,.67,.95)*(rim+.31*vein+.39*facet);
 ROUGHNESS=.14;
 ALPHA=(.22+.42*rim+.12*vein)*smoothstep(.75,2.,-VERTEX.z);
}