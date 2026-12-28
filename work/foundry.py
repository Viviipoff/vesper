import bpy,bmesh,math,os
from math import *
from mathutils import Vector as V,Matrix
from pathlib import Path
out=Path('../outputs').resolve()
models=out/'VesperGodot'/'models'
models.mkdir(exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.context.preferences.filepaths.save_version=0
pi=math.pi
def linear(x):return ((x/255+.055)/1.055)**2.4
def mat(name,c,metal=0.,rough=.5,lit=0.):
 m=bpy.data.materials.new(name)
 m.use_nodes=True
 b=m.node_tree.nodes.get('Principled BSDF')
 rgba=tuple(linear(i) for i in bytes.fromhex(c))+(1.,)
 b.inputs['Base Color'].default_value=m.diffuse_color=rgba
 b.inputs['Roughness'].default_value=rough
 b.inputs['Metallic'].default_value=metal
 if lit:
  b.inputs['Emission Color'].default_value=rgba
  b.inputs['Emission Strength'].default_value=lit
 return m
bronze=mat("Antique brass","ae6635",.65,.3)
gold=mat("Gold leaf","f3bc61",.74,.243)
black=mat("Blued steel","282334",.66,.35)
iron=mat("Brushed iron","504655",.73,.315)
hide=mat("Cordovan leather","6d3930",.0,.62)
bone=mat("Ivory","e4cbaa",.07,.4)
rubber=mat("Black calfskin","291f29",0,.56)
coal=mat("Obsidian","0e0b15",.16,.41)
red=mat("Crimson velvet","9d192c")
faction=mat("Uniform","9e203d")
spark=mat("Signal","ff3040",0,.29,2.1)
light=[mat("Ether","53ffdd",0,.2,2.),mat("Amethyst","cf82ff",0,.25,2.2),mat("Amber","ffab44",0,.24,2.5)]
cloth=[mat("Turquoise twill","115158"),mat("Violet silk","5c2d86"),red]
def start(n):
 global verts,faces,ids,name
 verts=[];faces=[];ids=[];name=n
def patch(loops,m,wrap=True,cap=True):
 n=len(loops[0]);base=len(verts)
 for loop in loops:verts.extend(loop)
 for k in range(len(loops)-1):
  for j in range(n if wrap else n-1):
   a=base+k*n+j;b=base+k*n+(j+1)%n
   faces.append((a,b,b+n,a+n));ids.append(m)
 if cap:
  faces.extend([tuple(range(base+n-1,base-1,-1)),tuple(range(len(verts)-n,len(verts)))]);ids.extend([m,m])
def finish(origin=(0,0,0)):
 o=V(origin)
 def to(v):return (v[0],-v[2],v[1])
 mesh=bpy.data.meshes.new(name)
 mesh.from_pydata([to(V(v)-o) for v in verts],[],faces)
 materials=list(dict.fromkeys(ids))
 for m in materials:mesh.materials.append(m)
 for p,m in zip(mesh.polygons,ids):p.material_index=materials.index(m)
 bm=bmesh.new();bm.from_mesh(mesh)
 bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
 for f in bm.faces:f.smooth=True
 uv=bm.loops.layers.uv.new("Craft")
 for e in bm.edges:e.smooth=e.is_manifold and e.calc_face_angle()<.77
 for f in bm.faces:
  axis=max(range(3),key=lambda j:abs(f.normal[j]))
  for l in f.loops:
   v=l.vert.co;l[uv].uv=(v[(axis+1)%3]*2.8,v[(axis+2)%3]*2.8)
 bm.to_mesh(mesh);bm.free();mesh.update()
 ob=bpy.data.objects.new(name,mesh)
 bpy.context.collection.objects.link(ob)
 ob.location=to(o)
 return ob
def sweep(a,b,profile,m,n=16,squash=1.):
 a,b=V(a),V(b);d=(b-a).normalized()
 x=d.orthogonal().normalized();z=d.cross(x).normalized()
 patch([[a.lerp(b,p)+r*(x*cos(t*tau/n)+z*sin(t*tau/n)*squash) for t in range(n)] for p,r in profile],m)
def rod(a,b,r,m,n=12,end=None):
 e=r if end==None else end
 sweep(a,b,[(0,r), (1,e)],m,n)
def band(a,b,r,m,n=28):
 sweep(a,b,[(0,r*.94),(.13,r),(.87,r),(1,r*.94)],m,n)
def oval(p,r,m,n=16,rot=0):
 c=V(p);w,h,d=r
 patch([[c+Matrix.Rotation(rot,3,'Z')@V((w*cos(i*tau/n)*cos(t),h*sin(t),d*sin(i*tau/n)*cos(t))) for i in range(n)] for t in [pi*((k+.03)/(n//2+.06)-.5) for k in range(n//2+1)]],m)
def block(p,size,m,bevel=.004,rot=0):
 c=V(p);x,y,z=[v*.5 for v in size];r=min(x*.7,y*.7,z*.7,bevel)
 loops=[]
 for t,s in [(-z,r*.6),(-z+r,0),(z-r,0),(z,r*.6)]:
  w=x-s;h=y-s;d=r*.85
  loops.append([c+Matrix.Rotation(rot,3,'Z')@V((a,b,t)) for a,b in [(-w+d,-h),(w-d,-h),(w,-h+d),(w,h-d),(w-d,h),(-w+d,h),(-w,h-d),(-w,-h+d)]])
 patch(loops,m)
def curve(points,r,m,n=7):
 pts=list(map(V,points));loops=[]
 x=(pts[1]-pts[0]).orthogonal().normalized()
 for k,p in enumerate(pts):
  d=(pts[min(k+1,len(pts)-1)]-pts[max(0,k-1)]).normalized()
  z=d.cross(x).normalized();x=z.cross(d)
  loops.append([p+r*(cos(i*tau/n)*x+sin(i*tau/n)*z) for i in range(n)])
 patch(loops,m)
def export(n):
 path=str(models/(n+'.glb'))
 bpy.ops.export_scene.gltf(filepath=path,export_format='GLB',export_animations=False,export_yup=True,export_cameras=False,export_lights=False)
 bpy.ops.wm.save_as_mainfile(filepath=str(out/'Blender'/(n+'.blend')))
 bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete()
(out/'Blender').mkdir(exist_ok=True)
def weapon(hero):
 c=light[hero];paint=cloth[hero]
 start('Receiver')
 R=[.062,.044,.05][hero];tip=[-.71,-.68,-.91][hero]
 def cylinder(z1,z2,r,m,x=0,y=0):
  band((x,y,z1),(x,y,z2),r,m,32)
 def filigree(z,x,y,r,n=13):
  for i in range(n):
   a=tau*i/n
   def p(t,d):return (x+d*cos(t),y+d*sin(t),z)
   curve([p(a-.12,r*.61),p(a,r),p(a+.12,r*.61)],.00125,gold,5)
   rod(p(a,r*.4),p(a,r*.77),.0014,bronze,5)
 cylinder(tip,.073,R*.64,black)
 cylinder(-.54,-.27,R*.99,paint)
 cylinder(-.29,.115,R,black)
 block((0,-.041,-.115),(.112,.089,.455),iron,.012)
 block((0,.052,-.15),(.067,.029,.47),black)
 for z in [tip,tip+.043,-.533,-.498,-.317,-.278,-.246,-.023,.04,.063,.078]:
  cylinder(z,z+.014,R*(.845 if z<-.54 else 1.21),bronze)
  cylinder(z+.004,z+.008,R*(.887 if z<-.54 else 1.24),gold)
 for k in range(13):
  cylinder(-.493+k*.012,-.487+k*.012,R*1.065,iron if k%4 else gold)
 for k in [-1,1]:
  block((.036*k,.078,.018),(.012,.036,.048),bronze,.003,-k*.19)
  block((.038*k,.089,.043),(.006,.009,.003),c)
  for i in range(7):
   z=-.257+i*.035
   block((.033*k,.058,z),(.009,.014,.026),gold,.003)
  curve([(.047*k,.023,-.418),(.067*k,.061,-.337),(.07*k,.064,-.208),(.068*k,.057,-.054),(.04*k,.041,.067)],.006,bronze)
  for i in range(4):
   z=-.201+i*.036
   curve([(.069*k,.059,z),(.074*k,.061,z+.009),(.067*k,.064,z+.018)],.0024,gold)
 block((0,.069,-.138),(.011,.005,.325),bronze)
 block((0,.075,-.48),(.008,.04,.019),c)
 cylinder(.075,.112,R*1.1,paint)
 cylinder(.109,.12,R*.99,bronze)
 cylinder(.117,.125,R*.95,gold)
 cylinder(.124,.127,R*.90,black)
 cylinder(.126,.13,R*.49,bronze)
 cylinder(.129,.133,R*.442,c)
 cylinder(.132,.137,R*.335,black)
 filigree(.13,0,0,R*.875)
 block((0,0,.138),(.017,.017,.004),gold,.001,pi/4)
 for k in [-1,1]:
  curve([(k*R*.46,.003,.138),(k*R*.14,-.011,.138),(0,-.027,.138)],.0015,gold)
 if hero==2:
  cylinder(-.427,.054,.041,black,0,.12)
  cylinder(-.418,-.36,.055,iron,0,.12)
  for z in [-.425,-.37,-.35,-.273,-.14,-.045,.019,.044]:
   cylinder(z,z+.012,.05 if z>-.36 else .058,bronze,0,.12)
  for i in range(32):
   a=tau*i/32
   cylinder(-.038,.017,.003,gold,.044*cos(a),.12+.044*sin(a))
  for z in [-.14,-.27]:block((0,.078,z),(.044,.045,.019),iron)
  cylinder(.051,.055,.041,black,0,.12)
  cylinder(.055,.058,.035,mat('Optics','3b1526',.4,.15),0,.12)
  filigree(.059,0,.12,.034,12)
  oval((0,.12,.063),(.013,.013,.004),c)
  block((0,.12,.067),(.012,.012,.003),black,.001,pi/4)
 if hero==1:
  for k in [-1,1]:
   for i in range(3):
    a=V((.042*k,.012,-.24+.052*i));b=V(((.113-.01*i)*k,.125,-.078+.055*i))
    rod(a,b,.016,bronze,10,.002)
    rod(a+V((0,.004,.014)),b,.006,c,10,.001)
    oval(a,(.024,.027,.024),gold,12)
 for x in [-.013,0,.013]:cylinder(.107,.112,.006,bronze,x,-.06)
 finish()
 start('Cycler')
 for i in range(8):
  a=tau*i/8;x=cos(a)*R;y=sin(a)*R
  cylinder(-.226,-.028,.018 if not hero else .013,iron,x,y)
  cylinder(-.197,-.064,.019 if not hero else .014,c if i%2 else paint,x,y)
  for z in [-.202,-.168,-.106,-.065]:
   cylinder(z,z+.008,.021 if not hero else .016,bronze,x,y)
  cylinder(-.221,-.024,.002,gold,x*1.32,y*1.32)
 finish()
 start('Cartridge')
 block((0,-.125,-.152),(.071,.169,.108),paint,.011)
 for i in range(6):block((0,-.105-i*.017,-.152),(.08,.007,.117),bronze)
 block((0,-.218,-.152),(.084,.034,.121),black)
 block((0,-.22,-.151),(.088,.009,.124),gold)
 finish((0,-.152,-.152))
 start('Bracer')
 a=V((-.347,-.32,-.206));b=V((-.088,-.079,-.34));u=(b-a).normalized()
 x=u.cross(V((0,0,1))).normalized();y=u.cross(x).normalized()
 def pos(t,r,theta):return a.lerp(b,t)+r*(cos(theta)*x+sin(theta)*y)
 sweep(a,b,[(0,.091),(.17,.088),(.27,.094),(.36,.085),(.47,.077),(.54,.083),(.66,.072),(.88,.07),(1,.053)],paint,32)
 for t in [.36,.42,.71,.745,.91]:
  band(a.lerp(b,t),a.lerp(b,t+.044),.081 if t>=.5 else .091,bronze if t!=.42 else rubber)
 for i in range(12):
  t0=tau*i/12
  for f in [-1,1]:
   curve([pos(.441,.088,t0),pos(.563,.088,t0+f*.23),pos(.704,.081,t0)],.0018,gold,6)
  curve([pos(.492,.088,t0),pos(.56,.085,t0),pos(.65,.081,t0)],.004,c if hero!=2 else gold,8)
  for t in [.384,.731,.931]:
   oval(pos(t,.091 if t<.44 else .081,t0),(.004,.004,.004),gold,8)
 oval((-.054,-.067,-.358),(.077,.058,.078),rubber)
 for i in range(4):
  z=-.406+i*.034
  h=(-.01,.003,.005,-.002)[i]
  p=[(-.053,-.067,z),(-.088,-.049,z),(-.091,h,z),(-.075,h+.023,z),(-.053,h+.025,z)]
  curve(p,.017,hide if hero==0 else rubber,10)
  oval(p[2],(.022,.023,.016),bronze if not hero else paint,12)
  oval((-.11,h+.003,z),(.004,.013,.009),gold,12)
  oval((-.114,h+.003,z),(.003,.008,.005),c,10)
 curve([(-.051,-.076,-.286),(.028,-.057,-.302),(.056,-.011,-.329)],.022,rubber,12)
 finish((-.057,-.065,-.35))
 start('Grip')
 rod((0,-.07,0),(.143,-.283,.242),.06,paint,24,.096)
 oval((0,-.084,.038),(.062,.098,.078),rubber)
 for i in range(4):oval((-.042,-.067-i*.028,.026),(.034,.017,.047),hide,12)
 finish()
 export(['Rook','Wisp','Vicar'][hero])
for i in range(3):weapon(i)
def agent(boss):
 global spark,faction
 tag='Hex' if boss else 'Watch'
 parts={}
 def part(n,pivot,parent):
  ob=finish()
  parts[n]=(ob,pivot,parent)
 def coat(rows,m,slit=0,fold=0):
  loops=[]
  for j,row in enumerate(rows):
   y,w,d,z=row[:4]
   loops.append([V((w*sin(t)*(1+fold*cos(10*t)),y+(.021*sin(7*t) if fold and not j else 0),d*cos(t)*(1+fold*cos(10*t))+z)) for t in [slit+(tau-2*slit)*i/40 for i in range(41)]])
  patch(loops,m,False,False)
 def belt(y,w,d,h,m,z=0):coat([(y-h/2,w,d,z),(y-h*.34,w+.006,d+.006,z),(y+h*.34,w+.006,d+.006,z),(y+h/2,w,d,z)],m)
 start('Doublet')
 oval((0,.912,-.02),(.172,.14,.118),rubber)
 coat([(.83,.168,.135,0),(.96,.15,.107,0),(1.05,.146,.1,0),(1.22,.19,.132,.007),(1.34,.222,.121,0),(1.392,.185,.094,0),(1.435,.071,.071,0)],faction,0,.026)
 belt(.983,.17,.126,.078,rubber)
 belt(.947,.173,.129,.012,bronze)
 belt(1.019,.168,.126,.012,bronze)
 block((0,.983,.137),(.08,.069,.018),gold,.007)
 block((0,.983,.15),(.057,.049,.015),iron,.005)
 for k in [-1,1]:
  curve([(k*.07,1.02,.101),(k*.161,1.247,.099),(k*.18,1.37,.078),(k*.16,1.4,-.038),(k*.086,1.26,-.126),(-k*.063,1.04,-.093)],.02,rubber)
  for i in range(5):oval((k*.045,1.06+i*.058,.114+.024*sin(i*.62)),(.012,.012,.008),gold,10)
  block((k*.133,.933,.099),(.084,.112,.067),hide,.012,-k*.14)
  block((k*.133,.955,.129),(.083,.053,.019),rubber,.008,-k*.14)
  oval((k*.134,.952,.141),(.009,.009,.005),bronze,8)
  for i in range(3):
   oval((k*(.226+.021*i),1.348-i*.039,0),(.111,.078,.152),[black,bronze,faction][i],16,k*.24)
  for i in range(5):
   rod((k*.296,1.29,-.077+i*.038),(k*(.315+.02*sin(i*.76)),1.197,-.074+i*.038),.008,bronze,6,.003)
  for i in range(6):
   t=i/5
   oval((k*(.042+t*.145),1.206+.093*t*t,.144-.042*t),(.014,.014,.013),gold,8)
 oval((0,1.207,-.112),(.135,.16,.058),black)
 for i in range(3):
  block((0,1.212,-.167-i*.012),(.181-i*.048,.181-i*.048,.019),[bronze,black,spark][i],.01,pi/4)
 belt(1.393,.148,.115,.086,faction)
 belt(1.433,.153,.12,.016,gold)
 oval((0,1.423,0),(.072,.086,.085),black)
 if boss:
  for k in [-1,1]:
   for i in range(6):
    t=.054*i
    p=V((k*.168,1.288,-.084));q=V((k*(.304+.078*i),1.859-.115*i,-.308))
    rod(p,q,.064,black,10,.001)
    rod(p+V((0,0,.04)),q,.027,bronze,8,.002)
    rod(p+V((0,0,.067)),q,.012,spark,7,.001)
  for i in range(-13,14):
   a=pi*i/16
   o=V((0,1.62,-.269))
   v=V((sin(a),cos(a),0))
   rod(o+v*.367,o+v*(.53 if i%2==0 else .449),.014,gold,6,.003)
   if i<13:rod(o+v*.378,o+V((sin(a+pi/16),cos(a+pi/16),0))*.378,.009,spark,6)
 part("Chest",(0,.91,0),None)
 start('Gorget')
 coat([(.33 if boss else .582,.335,.245,-.12),(.641,.265,.194,-.068),(.78,.235,.179,-.037),(.96,.166,.133,-.007)],faction,.84,.105)
 for k in [-1,1]:
  curve([(k*.238,.33 if boss else .582,.036),(k*.19,.641,.052),(k*.162,.78,.073),(k*.122,.96,.08)],.009,bronze)
 part("Cape",(0,.93,0),'Chest')
 start('Visage')
 oval((0,1.569,.015),(.121,.155,.118),coal,24)
 coat([(1.419,.048,.045,.072),(1.46,.092,.084,.049),(1.552,.117,.102,.049),(1.624,.134,.129,.014),(1.7,.102,.11,.015)],bone if boss else iron)
 for k in [-1,1]:
  oval((k*.052,1.566,.139),(.057,.043,.027),black,16,k*.33)
  oval((k*.049,1.569,.163),(.037,.014,.007),spark,14,k*.34)
  curve([(k*.014,1.588,.161),(k*.073,1.619,.138),(k*.113,1.617,.096)],.009,gold)
  curve([(k*.114,1.56,.087),(k*.085,1.512,.123),(k*.025,1.459,.14)],.011,bronze)
  for i in range(5):
   oval((k*(.106-i*.013),1.541-i*.017,.115+i*.008),(.005,.005,.006),gold,8)
  oval((k*.113,1.536,.01),(.031,.061,.055),bronze)
  for i in range(6):
   a=i*.51
   curve([(k*.085,1.599,-.03),(k*(.121+.013*cos(a)),1.483,-.06+i*.022),(k*(.128+.018*sin(a*3)),1.358-.06*cos(a),-.094+i*.023)],.021,black if i%2 else rubber)
 if boss:
  sweep((0,1.562,.149),(0,1.372,.32),[(0,.046),(.29,.052),(.79,.026),(1,.003)],bone,16)
  curve([(0,1.603,.151),(0,1.543,.224),(0,1.453,.287),(0,1.375,.323)],.009,bronze)
  belt(1.643,.346,.32,.022,bronze)
  band((0,1.634,0),(0,1.662,0),.34,black,48)
  sweep((0,1.65,0),(0,1.827,0),[(0,.154),(.45,.149),(.9,.134),(1,.12)],black,32)
  belt(1.702,.151,.152,.055,red)
  belt(1.729,.152,.152,.009,gold)
 else:
  for i in range(-2,3):rod((i*.013,1.463,.142),(i*.019,1.513,.153),.005,coal,7)
  oval((0,1.651,-.009),(.153,.12,.159),faction,24)
  belt(1.643,.155,.17,.045,black)
  belt(1.659,.159,.174,.012,gold)
  oval((0,1.622,.087),(.163,.017,.127),bronze)
  oval((0,1.625,.085),(.163,.018,.121),black)
 block((0,1.693,.157),(.054,.054,.018),gold,.005,pi/4)
 block((0,1.693,.169),(.033,.033,.011),spark,.003,pi/4)
 part("Head",(0,1.426,0),"Chest")
 start("Carbine")
 for k in [-1,1]:
  p=(k*.235,1.313,0);q=(k*.308,1.073,.056);r=(k*.058,1.172,.28+k*.114)
  rod(p,q,.086,faction,14,.063)
  oval(q,(.074,.073,.078),black)
  sweep(q,r,[(0,.068),(.26,.074),(.8,.052),(1,.056)],rubber,12)
  for i in range(3):
   a=.46+.167*i
   band(V(q).lerp(V(r),a),V(q).lerp(V(r),a+.056),.067 if i<2 else .06,bronze,12)
  oval(r,(.074,.066,.071),hide)
  for i in range(4):oval((k*.039,1.188,r[2]+.025*i-.038),(.049,.039,.014),rubber,10)
 block((0,1.231,.28),(.089,.113,.44),black,.015)
 rod((0,1.248,.323),(0,1.248,.886),.043,iron)
 for i in range(8):
  z=.458+i*.054
  band((0,1.248,z),(0,1.248,z+.017),.053,bronze,14)
 rod((0,1.248,.884),(0,1.248,.906),.038,black)
 rod((0,1.248,.904),(0,1.248,.909),.022,spark)
 block((0,1.304,.293),(.034,.038,.286),bronze)
 part("Aim",(0,1.292,0),"Chest")
 for k,n in [(-1,"L"),(1,"R")]:
  x=k*.104
  start("Thigh")
  sweep((x,.894,0),(x,.454,.03),[(0,.078),(.23,.092),(.53,.086),(.91,.068),(1,.064)],rubber)
  band((x,.632,.02),(x,.679,.02),.085,hide,14)
  part("Upper"+n,(x,.862,0),None)
  start('Boot')
  oval((x,.463,.045),(.073,.094,.069),bronze)
  oval((x,.466,.076),(.065,.081,.052),black)
  block((x,.474,.128),(.05,.05,.009),gold,.004,pi/4)
  sweep((x,.448,.025),(x,.093,0),[(0,.067),(.24,.081),(.59,.064),(1,.056)],hide,16)
  for i in range(5):
   h=.157+.059*i
   band((x,h,.011),(x,h+.019,.011),.067+i*.005,rubber,12)
   block((x+k*.017,h+.01,.087),(.039,.015,.013),bronze)
  oval((x,.098,.039),(.074,.079,.139),rubber)
  oval((x,.071,.11),(.077,.059,.101),iron)
  block((x,.029,.06),(.151,.049,.285),coal,.02)
  part("Shin"+n,(x,.463,.034),"Upper"+n)
 rig=bpy.data.armatures.new(tag)
 sk=bpy.data.objects.new(tag,rig)
 bpy.context.collection.objects.link(sk)
 bpy.context.view_layer.objects.active=sk
 bpy.ops.object.mode_set(mode='EDIT')
 for n,(_,pivot,parent) in parts.items():
  b=rig.edit_bones.new(n);x,y,z=pivot
  b.head=(x,-z,y);b.tail=(x,-z,y+.1)
  if parent:b.parent=rig.edit_bones[parent]
 bpy.ops.object.mode_set(mode='OBJECT')
 bpy.ops.object.select_all(action='DESELECT')
 for n,(ob,_,_) in parts.items():
  g=ob.vertex_groups.new(name=n);g.add(list(range(len(ob.data.vertices))),1.,'REPLACE')
  ob.select_set(True);bpy.context.view_layer.objects.active=ob
 bpy.ops.object.join()
 ob=bpy.context.object;ob.name=tag+'Skin'
 ob.parent=sk;ob.modifiers.new("Rig","ARMATURE").object=sk
 export(tag)
agent(False)
agent(True)
