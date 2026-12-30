shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never;
uniform int biome;
varying float phase;
void vertex(){
 vec3 p=MODEL_MATRIX[3].xyz;
 phase=TIME*1.61+float(INSTANCE_ID)*4.37;
 float size=length(MODEL_MATRIX[0].xyz);
 vec2 corner=VERTEX.xy*size;
 if(biome==0||biome==4){
  float t=phase+p.y*.41;
  corner.x*=.57+.43*cos(t*1.3);
  corner=mat2(vec2(cos(t),sin(t)),vec2(-sin(t),cos(t)))*corner;
  p.xz+=vec2(sin(t),cos(t*.77))*.54;
 }
 if(biome==2)p.y+=sin(phase)*.64;
 MODELVIEW_MATRIX=VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0],INV_VIEW_MATRIX[1],INV_VIEW_MATRIX[2],vec4(p,1.));
 VERTEX.xy=corner;
}
void fragment(){
 vec2 uv=UV-.5;
 float r=length(uv);
 float a=atan(uv.y,uv.x+.00001);
 vec3 c=vec3(1.,.51,.63);
 float edge=.37+.09*cos(a*3.);
 if(biome==1){c=vec3(.52,.8,.93);edge=.39;r=length(uv*vec2(2.,1.));}
 if(biome==2){c=vec3(3.,.74,.07)*(.79+.21*sin(phase*3.));edge=.32;}
 if(biome==3){c=vec3(.91,.97,1.);edge=.28+.13*pow(abs(cos(a*3.)),5.);}
 if(biome==4){c=vec3(1.7,.08,.28);edge=.36+.1*cos(5.*a);}
 ALBEDO=c*(1.17-.6*r);
 ALPHA=(1.-smoothstep(edge-.09,edge,r))*(biome==1?.37:.89);
}