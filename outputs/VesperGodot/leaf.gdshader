shader_type spatial;
render_mode cull_disabled,unshaded;
varying float phase;
void vertex(){
 phase=MODEL_MATRIX[3].x*.72+TIME*2.7;
 VERTEX.x+=sin(phase)*.24;
 VERTEX.z+=sin(phase+UV.y*2.)*.065;
}
void fragment(){
 vec2 p=UV*2.-1.;
 if(abs(p.x)+p.y*p.y>.96)discard;
 ALBEDO=mix(vec3(.48,.105,.018),vec3(1.6,.79,.19),.5+.5*sin(phase+p.x));
}