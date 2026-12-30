shader_type spatial;
render_mode cull_disabled;
uniform vec3 dye:source_color;
uniform float rays;
void vertex(){
 float t=UV.y;
 float w=TIME*1.65+MODEL_MATRIX[3].x;
 VERTEX.y+=.13*sin(UV.x*26.+w*.26)+t*(.56*sin(6.*t+w)+.24*sin(UV.x*11.+w));
 VERTEX.x+=t*t*(.27+.33*cos(w));
 VERTEX.z-=abs(UV.x-.5)*t*2.1;
}
void fragment(){
 vec2 uv=UV;
 vec2 p=(uv-vec2(.5,.4))*vec2(1.,1.5);
 float r=length(p);
 float a=atan(p.y,p.x+.0001);
 float edges=abs(abs(p.x)-.425);
 float hem=1.-smoothstep(.007,.012,edges);
 float motif=min(abs(r-.31),min(abs(r-.27),abs(r-.165-.071*cos(a*rays))));
 float ink=max(hem,1.-smoothstep(.008,.015,motif));
 ink=max(ink,1.-smoothstep(.036,.041,r));
 float grain=fract(sin(dot(floor(uv*vec2(410.,680.)),vec2(32.174,7.71)))*741.9);
 if(uv.y>.985-.016*grain)discard;
 ALBEDO=mix(dye,vec3(.95,.58,.21),ink)*(.68+.23*grain+.2*sin(uv.x*26.+TIME*.4));
 EMISSION=ink*vec3(.18,.091,.022);
 NORMAL=normalize(cross(dFdx(VERTEX),dFdy(VERTEX)));
 if(NORMAL.z<0.)NORMAL=-NORMAL;
 ROUGHNESS=.79;
}