shader_type spatial;
render_mode cull_disabled;
uniform bool lit;
void fragment(){
 float u=abs(UV.x-.5)*2.;
 float rib=pow(abs(cos(u*16.+UV.y*1.6)),9.);
 float seam=1.-smoothstep(.01,.058,u);
 float rim=smoothstep(.86,1.,u);
 vec3 dye=mix(vec3(.18,.005,.033),vec3(.98,.17,.22),UV.y);
 dye=mix(dye,vec3(1.,.72,.29),rim*.81+seam*.54);
 ALBEDO=dye*(.82+.18*rib);
 ROUGHNESS=.39;
 EMISSION=dye*(lit?.62:.12)+vec3(1.,.37,.06)*(rim+seam)*.35;
 if(!FRONT_FACING)NORMAL=-NORMAL;
}