from pathlib import Path
s=Path('v1').read_text(encoding='utf8')
def rep(a,b):
 global s
 assert a in s,a
 s=s.replace(a,b)
def cut(a,b,t):
 global s
 i=s.index(a);s=s[:i]+t+s[s.index(b,i):]
rep('0xe9988e,.023','0xe38a8e,.019')
rep('0xffe6ff,0xd18a94,1.65','0xffedff,0x966f99,1.48')
rep('sun.position.set(-6,9,-7)','sun.position.set(-5,7,-6)')
rep("S.add(sun)","""S.add(sun)
let rim=new T.DirectionalLight(0xffbf78,1.55);rim.position.set(1,1,6);S.add(rim)""")
rep('-9,24,-86,17,17,17','-10,32,-86,15,15,15')
rep('g.fillRect(0,0,512,256)','''g.fillRect(0,0,512,256)
for(let i=0;i<320;i++){g.fillStyle='#ffdfaaab';g.fillRect(rnd()*512,rnd()*99,.36,.36)}
for(let j=0;j<90;j++){g.fillStyle='#ffca8620';g.fillRect(rnd()*512,95+rnd()*31,1+rnd()*29,.1+rnd()*.6)}''')
rep('let road=','''let windows=[0,1,2].map(n=>new T.MeshBasicMaterial({map:paint(g=>{
let l=g.createLinearGradient(0,0,0,256)
l.addColorStop(0,['#332d47','#8d4451','#523b55'][n]);l.addColorStop(1,['#58445c','#ffe59b','#e18a5c'][n])
g.fillStyle=l;g.fillRect(0,0,256,256)
for(let i=0;i<12;i++){g.fillStyle='#24192e40';g.fillRect(i*23,0,5,256)}
g.fillStyle='#24192e77';for(let i=0;i<8;i++)g.fillRect(0,i*8,256,4)
g.fillRect(0,0,23,256);g.fillRect(234,0,22,256)
},256)}))
let brick=paint(g=>{g.fillStyle='#827377';g.fillRect(0,0,512,512)
for(let i=0;i<64;i++)for(let j=-1;j<24;j++){let v=155+rnd()*85;g.fillStyle='rgb('+v+','+v+','+v+')';g.fillRect(j*22+11*(i%2),i*8,21,7.3)}},512,512)
brick.wrapS=brick.wrapT=T.RepeatWrapping;brick.anisotropy=8
let road=''')
rep('obj(p,c,s*4,n*1.5','''let tex=brick.clone();tex.repeat.set(1,n*.44);tex.needsUpdate=true
obj(p,new T.MeshStandardMaterial({color:'#'+c,map:tex}),s*4,n*1.5''')
rep("rnd()<.31?lit:'38344b'","windows[rnd()<.48?0:rnd()<.7?1:2]")
rep('obj(p,ink,s*3,n*3+1','''for(let y of [2.91,n*3-.22])obj(p,ink,0,y,0,.62,.16,8)
for(let k of [-3.6,3.6]){obj(p,ink,-s*.35,n*1.5,k,.108,n*3,.108,tube)
for(let j=1;j<n;j++)obj(p,gold,-s*.35,j*3,k,.154,.143,.154,tube)}
obj(p,ink,s*3,n*3+1''')
rep('let cover=[]','''let warm=new T.MeshBasicMaterial({map:glow,transparent:true,blending:T.AdditiveBlending,depthWrite:false}),tile=new T.PlaneGeometry()
for(let side of [-1,1])for(let i=-5;i<=5;i++){
let z=i*8,x=side*6.86
obj(world,warm,x,.12,z,6,6,1,tile).rotation.x=-pi/2
obj(world,warm,x*.8,.041,z,5,7,1,tile).rotation.x=-pi/2
for(let k=0;k<36;k++)obj(world,k%3?'76565a':'ab7452',x*.82+rnd()*1.25-.62,.036,z+rnd()*3-1.5,.04+rnd()*.31,.002,.023)
for(let k of [-1,1]){obj(world,ink,x+.25*k,4.14,z,.045,.85,.042).rotation.z=k*.18;obj(world,gold,x,3.43,z,.24,.14,.24,tube)}
}
let cover=[]''')
rep('cover.push({x,z});','''cover.push({x,z})
for(let d of [-1,1]){
for(let k of [-1,1]){obj(world,gold,x+k*1.15,1,z+d*1.826,.05,1.58,.075)
obj(world,ink,x+d*1.31,1,z+k*1.56,.09,1.63,.18)}
for(let j=0;j<7;j++)obj(world,ink,x, .47+j*.165,z+d*1.86,1.92,.074,.025)
obj(world,ink,x,1,z+d*1.92,.53,.53,.04).rotation.z=pi/4
obj(world,lit,x,1,z+d*1.95,.26,.26,.04).rotation.z=pi/4
}
''')
rep('let heroes=',"""let dustGeo=new T.BufferGeometry(),dustPoints=[]
for(let j=0;j<630;j++)dustPoints.push(20*rnd()-10,rnd()*15,rnd()*90-45)
dustGeo.setAttribute('position',new T.Float32BufferAttribute(dustPoints,3))
let dust=new T.Points(dustGeo,new T.PointsMaterial({color:0xffce84,size:.039,transparent:true,opacity:.76,depthWrite:false}));S.add(dust)
let heroes=""")
rep('R.render(S,C)','dust.position.set(.5*Math.sin(ms*.00062),.44*Math.sin(ms*.00077),.6*Math.cos(ms*.00034));R.render(S,C)')
rep('p.scale.setScalar(type?1.32:1)','''p.scale.setScalar(type?1.32:1)
if(type){
let mantle=obj(p,'581939',0,.95,-.31,1.12,1.62,.45,cone);mantle.rotation.x=.22
for(let j=-2;j<=2;j++){let thorn=group(p,0,1.62,-.13);thorn.rotation.z=j*.41;obj(thorn,c,0,.46,0,.064,.39,.066,cone)}
}
for(let k of [-1,1]){
obj(p,ink,k*.335,1.06,0,.18,.52,.52,cone).rotation.z=k*.28
obj(p,b,k*.46,1.26,0,.49,.23,.55,cone)
obj(p,gold,k*.46,1.17,0,.51,.055,.56,tube)
obj(p,ink,k*.42,1,.43,.32,.32,.225,tube).rotation.x=pi/2
obj(p,gold,k*.42,1,.55,.305,.037,.305,tube).rotation.x=pi/2
obj(p,gold,k*.146,1.42,.235,.034,.25,.034).rotation.z=-k*.48}
obj(p,ink,0,1.66,0,.727,.099,.694,tube)
obj(p,gold,0,1.75,0,.42,.3,.44,cone)
obj(p,c,0,1.83,.21,.103,.103,.043).rotation.z=pi/4''')
rep('obj(p,b,0,1.83,0,.49,.28,.49,cone)','obj(p,b,0,1.83,0,.47,.23,.47,cone)')
rep('a.p.position.z=a.z;',"""a.p.position.z=a.z;a.p.position.y=walking?.036*Math.abs(Math.sin(time*10+a.x)):0;""")
rep('Math.sin(time*10+i*pi)*.6:0','Math.sin(time*10+a.x+i*pi)*.56:0')
rep('let hero=0','let dash=0,dx=0,dz=0,aim=false,focus=0,walk=0,flinch=0,streak=[],hero=0')
rep('time=yaw=pitch','aim=false;dash=focus=walk=flinch=0;streak=[];time=yaw=pitch')
rep('keys={};fire=false;menu','keys={};fire=aim=false;menu')
rep('onmousedown=e=>{if(live&&e.button==0)fire=true};onmouseup=()=>fire=false',"""oncontextmenu=e=>e.preventDefault()
onmousedown=e=>{if(live&&e.button==0)fire=true;if(live&&e.button==2)aim=true};onmouseup=e=>{if(e.button==0)fire=false;if(e.button==2)aim=false}""")
rep('e.movementX*.002','e.movementX*.002*(1-focus*.4)')
rep('e.movementY*.002','e.movementY*.002*(1-focus*.4)')
cut('for(let i=0;i<30;i++)move','sound(168',"""let x=(keys.KeyD||0)-(keys.KeyA||0),z=(keys.KeyS||0)-(keys.KeyW||0)
if(!x&&!z)z=-1
let v=31/Math.hypot(x,z);dx=(x*Math.cos(yaw)+z*Math.sin(yaw))*v;dz=(z*Math.cos(yaw)-x*Math.sin(yaw))*v;dash=.18;""")
rep('vy-=18*dt',"""if(dash>0){let t=Math.min(dt,dash);move(dx*t,dz*t);dash-=t}
walk+=Math.min(1,Math.hypot(x,z))*dt*10
focus+=((aim&&!reload?1:0)-focus)*(1-Math.exp(-dt*17))
flinch+=(dash*45-flinch)*(1-Math.exp(-dt*17))
C.fov=70-focus*22+flinch;C.updateProjectionMatrix()
vy-=18*dt""")
rep('gun.position.set(.248+.008*Math.sin(time*8)*(x||z),-.201+.006*Math.sin(time*4)', 'gun.position.set(.248-focus*.137+.008*Math.sin(walk),-.201+focus*.062+.004*Math.sin(time*4)+.007*Math.cos(walk*2)')
rep('Mouse &nbsp; Aim / Fire','LMB &nbsp; Fire　 RMB &nbsp; Focus')
rep('if(player){hit=.13;',"""if(player){streak.push({v:Math.round(d*(1+level*.13)),at:time,p:pos(a).add(V(.51,a.y*.84,0))});hit=.13;""")
rep('let x=w/2,y=h/2',"""streak=streak.filter(a=>time-a.at<.55)
for(let a of streak){let q=a.p.clone().project(C),t=time-a.at;if(q.z>1||q.z<0)continue;H.globalAlpha=Math.min(1,(.55-t)*5);H.shadowColor='#201722';H.shadowBlur=4;txt(a.v,(1+q.x)*w/2+t*46*u,(1-q.y)*h/2-101*u*t,18,'#fff0bf');H.shadowBlur=0;H.globalAlpha=1}
let x=w/2,y=h/2""")
rep('if(target){damage(target,D[4]',"""if(target){let crit=target.type<2&&o.y+dir.y*nearest>target.y*1.32;damage(target,D[4]*(crit?1.65:1)""")
rep('C.position.set(-1.85','C.fov=70;C.updateProjectionMatrix();C.position.set(-1.85')
def save():Path('game').write_text(s,encoding='utf8')
save()
rep('#161424dd 31%,transparent 77%','#161424dd 28%,transparent 56%')
rep('let mantle=',"""for(let k of [-1,1]){
obj(p,ink,k*.59,1.14,-.26,.32,1.45,.38,cone).rotation.z=-k*.47
obj(p,c,k*.83,1.73,-.26,.085,.89,.1,cone).rotation.z=-k*.47}
obj(p,gold,0,1.77,0,1.38,.064,1.22,tube)
obj(p,ink,0,1.99,0,.62,.49,.62,cone)
obj(p,c,0,1.88,0,.64,.055,.64,tube)
let mantle=""")
rep('-.053,-.031','-.078,-.031')
rep('.075,.117,.045,ball)',""".09,.129,.045,ball)
for(let j of [0,1,2])obj(gun,'996437',-.139-j*.023,-.163-j*.025,-.326,.173,.012,.173,tube).rotation.z=-.75""")
rep('x*.032,.104,.04,.019,.045,.04','x*.032,.104,.04,.023,.042,.034,cone')
rep('-.201+focus','-.227+focus')
rep('MOVE WITHIN 18 M','SPIRE / HEART   ·   MAX RANGE 18 M')
save()
