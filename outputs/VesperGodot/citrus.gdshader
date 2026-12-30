shader_type spatial;
render_mode cull_disabled;
void vertex(){
 vec3 p=MODEL_MATRIX[3].xyz;
 VERTEX.x+=UV.y*UV.y*.11*sin(1.7*TIME+p.x+p.z*1.4);
}
void fragment(){
 float d=abs(UV.x-.5);
 float veins=exp(-92.*d)+.21*pow(abs(cos((UV.y-d*.48)*23.)),17.);
 ALBEDO=COLOR.rgb*(.43+.64*UV.y+.32*veins);
 if(!FRONT_FACING)NORMAL=-NORMAL;
 BACKLIGHT=ALBEDO*.46;
 ROUGHNESS=.52;
}