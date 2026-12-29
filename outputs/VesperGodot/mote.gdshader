shader_type spatial;
render_mode unshaded,blend_add,depth_draw_never,cull_disabled,shadows_disabled;
varying float clarity;
void vertex(){
 vec3 center=MODEL_MATRIX[3].xyz;
 vec3 v=normalize(mat3(VIEW_MATRIX)*MODEL_MATRIX[1].xyz);
 vec2 axis=v.xy/max(.01,length(v.xy));
 vec2 side=vec2(axis.y,-axis.x);
 vec4 eye=VIEW_MATRIX*vec4(center,1.);
 clarity=smoothstep(.86,3.8,-eye.z);
 eye.xy+=(axis*VERTEX.y+side*VERTEX.x)*length(MODEL_MATRIX[0].xyz);
 POSITION=PROJECTION_MATRIX*eye;
}
void fragment(){
 vec2 q=UV*2.-1.;
 float fade=max(0.,1.-dot(q,q));
 ALBEDO=COLOR.rgb*(1.3+2.6*fade*fade);
 ALPHA=COLOR.a*clarity*fade*fade;
}