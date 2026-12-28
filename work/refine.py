from pathlib import Path
p=Path('game')
s=p.read_text()
def sub(a,b):
 global s
 assert a in s,a
 s=s.replace(a,b)
sub('i*1.9,s*','(i==0?-1.17:i*2.85),s*')
sub('C.position.set(-4,1.65,17);C.rotation.set(.13,-.008,0)','C.position.set(-1.85,1.47,14.6);C.rotation.set(.11,.18,0)')
sub("Math.floor(ult)+'%'","'F · '+Math.floor(ult)+'%'")
sub('let p=V(a.x,a.y*2+.23',"""if(dist(P,a)>26||blocked(P,a)||a.type==3&&units.some(b=>b.team==a.team&&b.type==2&&b.hp)||a.team>0&&a.hp==a.max||a.type==0&&a.hp==a.max&&dist(P,a)>14)continue
let p=V(a.x,a.y*2+.23""")
sub("if(a.type==3&&units", """if(player&&a.type>=2&&dist(P,a)>18){msg('MOVE WITHIN 18 M');return}
if(a.type==3&&units""")
sub('let b=enemies(a)',"""if(a.team>0&&!a.type){let d=dist(P,a),near=d<3.6&&Math.abs(pos(a).sub(pos(P)).dot(C.getWorldDirection(V())))>d*.86
if(near!==a.faded){a.faded=near;a.p.traverse(m=>{if(!m.isMesh)return;m.original??=m.material
if(!m.fade){m.fade=m.material.clone();m.fade.transparent=true;m.fade.depthWrite=false;m.fade.opacity=.11}
m.material=near?m.fade:m.original})}}
let b=enemies(a)""")
sub('if(a.back<time)','if(a.back&&a.back<time)')
sub('function spawn',"""const blur=paint(g=>{let l=g.createRadialGradient(128,128,0,128,128,128);l.addColorStop(0,'#120c20f5');l.addColorStop(.4,'#120c20af');l.addColorStop(1,'#120c2000');g.fillStyle=l;g.fillRect(0,0,256,256)},256)
let shade=new T.MeshBasicMaterial({map:blur,transparent:true,depthWrite:false}),plane=new T.PlaneGeometry()
function shadow(p,x,z,w,d,y=.044){obj(p,shade,x,y,z,w,d,1,plane).rotation.x=-pi/2}
for(let {x,z} of cover)shadow(S,x,z+.2,6,7)
for(let s of [-1,1])for(let i=-6;i<=6;i++)shadow(S,s*6.86,i*8,2,2,.119)
function spawn""")
sub('units.push(a)','''units.push(a);shadow(p,0,0,type>=2?6:1.9,type>=2?6:1.55)
if(type>=2){
let crown=group(p,0,4.9,0)
for(let j=-4;j<=4;j++){let v=group(crown);v.rotation.z=j*.39;obj(v,gold,0,1.13,0,.24,j%2?.88:1.52,.23,cone)}
obj(crown,c,0,0,0,1,1,1,new T.TorusGeometry(1.05,.049,6,40))
obj(crown,ink,0,0,0,1.26,1.68,1.26,new T.OctahedronGeometry(.63))
for(let k of [-1,1])obj(crown,c,0,0,k*.67,.51,.51,.12).rotation.z=pi/4
}''')
sub('a.y*2+.23','(a.type>=2?7:a.y*2+.23)')
sub('let l=group(p,s*.19','''obj(p,gold,s*.245,1.51,.03,.13,.32,.28,tube)
obj(p,ink,s*.42,1,.62,.27,.25,.25,tube).rotation.x=pi/2
obj(p,c,s*.42,1,.752,.13,.13,.03,ball)
obj(p,gold,s*.22,.91,-.265,.058,.49,.055).rotation.z=-s*.18
let l=group(p,s*.19''')
sub('obj(p,b,0,.97','''obj(p,gold,0,.8,0,.847,.085,.594,tube)
obj(p,ink,0,1,-.28,.32,.32,.11).rotation.z=pi/4
obj(p,c,0,1,-.35,.17,.17,.035).rotation.z=pi/4
obj(p,b,0,.97''')
sub('if(i%2==0){','''if((i+(s>0?1:0))%2==0){
''')
sub('[i/2+3]','[Math.floor((i+6)/2)]')
sub('let a=group(world,s*6.86','''for(let y=6;y<n*3;y+=6){
obj(p,ink,-s*.55,y,0,1.3,.14,6.6)
obj(p,ink,-s*1.18,y+.92,0,.08,.08,6.6)
for(let k=-8;k<=8;k++)obj(p,ink,-s*1.18,y+.48,k*.4,.043,.94,.045)}
if(i%3==0){
let a=group(p,-s*1.42,6.4,2.4)
obj(a,ink,0,0,0,1.35,4.46,.32)
for(let d of [-1,1]){
obj(a,gold,d*.62,0,0,.072,4.52,.4)
for(let j=0;j<4;j++)obj(a,j==1?lit:gold,0,j-1.5,d*.18,.49,.49,.06).rotation.z=pi/4
}}
let a=group(world,s*6.86''')
sub('batch()\nlet heroes','''for(let j=-41;j<42;j++){
for(let s of [-1,1]){
obj(world,stone,s*6.46,.06,j,.22,.11,.978)
if(j%2==0)obj(world,'bf905e',s*3.25,.009,j,.085,.015,.85)
}}
batch()
let heroes''')
sub('-.223+.006','-.201+.006')
sub('flash=obj','''for(let j=0;j<9;j++){
let q=group(gun,0,0,.135);q.rotation.z=j*pi*2/9
obj(q,gold,0,.064,0,.008,.017,.007)}
obj(gun,c,0,0,.143,.019,.019,.007).rotation.z=pi/4
if(i==2){obj(gun,ink,0,.122,-.15,.095,.35,.095,tube).rotation.x=pi/2;obj(gun,lit,0,.122,.03,.077,.077,.017,ball)}
if(i==1)for(let k=0;k<4;k++)obj(gun,c,0,0,-.45+k*.043,.125,.014,.125,tube).rotation.x=pi/2
flash=obj''')
sub('let a=units.find','let a=units.find')
sub('let dir=C','let dir=C')
p.write_text(s)
