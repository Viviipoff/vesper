shader_type spatial;
render_mode unshaded,cull_disabled;
void vertex(){
 float i=float(INSTANCE_ID);
 float phase=TIME*.126+i*.071+sin(i*4.)*.18+MODEL_MATRIX[3].x*.036;
 float radius=46.+sin(i*7.)*8.;
 float beats=sin(TIME*5.7+i)*smoothstep(-.4,.6,sin(TIME*.86+i*.73));
 VERTEX.y+=UV.x*(.47*beats+.09)+19.+3.6*cos(i*4.8)+1.2*sin(phase*3.+i);
 vec2 forward=vec2(-sin(phase),cos(phase));
 vec2 radial=vec2(cos(phase),sin(phase));
 VERTEX.xz=forward*VERTEX.x+radial*(radius+VERTEX.z);
}
void fragment(){
 ALBEDO=mix(vec3(.32,.33,.31),vec3(.021,.032,.049),smoothstep(.59,.84,UV.x));
}