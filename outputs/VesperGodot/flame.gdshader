shader_type spatial;
render_mode unshaded,blend_add,cull_disabled,depth_draw_never,shadows_disabled;
varying float seed;
void vertex(){
 seed=dot(MODEL_MATRIX[3].xz,vec2(7.5,2.2));
 MODELVIEW_MATRIX=VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0],INV_VIEW_MATRIX[1],INV_VIEW_MATRIX[2],MODEL_MATRIX[3]);
}
void fragment(){
 float t=TIME*4.8+seed;
 float y=1.-UV.y;
 float x=(UV.x-.5)*2.+.17*sin(y*8.-t)*y;
 float flick=.23*sin(x*14.+y*4.-t)+.19*sin(x*21.-y*6.+t*.73);
 float energy=max(0.,1.-y*1.24-abs(x)+flick);
 ALBEDO=mix(vec3(1.35,.052,.003),vec3(2.4,1.03,.076),energy);
 ALPHA=energy*smoothstep(.75,3.,-VERTEX.z)*smoothstep(.0,.13,y);
}