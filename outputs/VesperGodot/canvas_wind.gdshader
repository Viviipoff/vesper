shader_type spatial;
render_mode cull_disabled;
uniform vec3 dye:source_color;
void vertex(){
 float fold=sin(UV.y*3.14159);
 VERTEX.y+=fold*(1.15+.28*sin(TIME*1.52+UV.x*7.+MODEL_MATRIX[3].z)+.11*sin(UV.x*38.+TIME));
 VERTEX.x*=1.-.13*fold;
}
void fragment(){
 vec2 q=UV-.5;
 float seam=smoothstep(.467,.478,abs(q.y));
 float sail=step(.49,fract(UV.x*7.));
 vec3 base=mix(dye,vec3(.85,.69,.43),sail*.8);
 base=mix(base,vec3(.095,.037,.021),seam);
 base*=.85+.11*sin(UV.x*39.+TIME)+.05*cos(UV.x*112.);
 ALBEDO=base;
 ROUGHNESS=.95;
 if(!FRONT_FACING)NORMAL=-NORMAL;
}