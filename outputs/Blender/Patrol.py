from pathlib import Path
exec((Path(__file__).parent/'Workshop.py').read_text('utf8'))
def patrol(kind):
 global faction
 tag=['Ranger','Marshal','Runner'][kind]
 parts={}
 def part(n,pivot,parent):parts[n]=(finish(),pivot,parent)
 def coat(rows,m,slit=0,fold=0):
  loops=[]
  for y,w,d,z in rows:
   loops.append([V((w*sin(t)*(1+fold*cos(10*t)),y+.012*sin(7*t)*fold*10,d*cos(t)*(1+fold*cos(10*t))+z)) for t in [slit+(tau-2*slit)*i/40 for i in range(41)]])
  patch(loops,m,False,False)
 def belt(y,w,d,h,m,z=0):coat([(y-h/2,w,d,z),(y-h*.34,w+.006,d+.006,z),(y+h*.34,w+.006,d+.006,z),(y+h/2,w,d,z)],m)
 canvas=mat("Field coat"+tag,['46514c','242b37','624743'][kind])
 faction=mat("Uniform "+tag,'943734')
 gunmetal=mat('Satin','383b42',.58,.44)
 buckle=mat('Buckle','9e8760',.47,.38)
 linen=mat('Weave','b6a48a')
 pack=mat('Leather strap','563a30')
 start('Overcoat')
 oval((0,.912,-.02),(.172,.14,.118),rubber)
 coat([(.8,.209,.143,0),(.96,.155,.115,0),(1.05,.159,.112,0),(1.24,.208,.148,0),(1.35,.248,.142,0),(1.4,.182,.097,0),(1.43,.09,.08,0)],canvas,0,.033)
 belt(.982,.184,.131,.078,pack)
 belt(1.401,.164,.135,.098,faction)
 belt(1.436,.154,.132,.029,faction)
 block((0,.982,.132),(.066,.052,.014),buckle)
 for k in (-1,1):
  curve([(k*.143,1.,.092),(k*.158,1.235,.108),(k*.174,1.372,.094),(k*.132,1.414,-.044),(k*.095,1.25,-.138),(k*.113,1.,-.095)],.023,pack)
  for j in range(2):
   x=k*(.094+j*.083)
   block((x,1.056,.137),(.074,.131,.062),pack,.01)
   block((x,1.091,.169),(.076,.053,.013),canvas)
   oval((x,1.087,.177),(.008,.008,.004),buckle,8)
  oval((k*.238,1.322,0),(.096,.093,.122),faction if kind!=1 else gunmetal)
  if kind==1:
   block((k*.197,1.37,-.074),(.146,.108,.216),faction,.021,k*.28)
  if kind==2:curve([(k*.14,1.38,.096),(k*.102,1.305,.138),(k*.017,1.17,.155)],.01,linen)
 block((0,1.219,-.149),(.291,.32,.13),pack,.027)
 block((0,1.282,-.215),(.285,.141,.04),canvas,.024)
 for k in [-1,1]:
  block((.084*k,1.22,-.234),(.022,.31,.017),rubber)
  block((.084*k,1.238,-.25),(.032,.039,.011),buckle)
 band((-.187,1.382,-.172),(.187,1.382,-.172),.065,canvas)
 for k in [-1,1]:band((.104*k,1.382,-.172),(.124*k,1.382,-.172),.068,pack)
 # Pack piping, closure hardware, cartridge loops and rank stripes.
 for k in [-1,1]:
  curve([(k*.133,1.14,-.217),(k*.133,1.326,-.235),(k*.114,1.346,-.235),(0,1.346,-.235)],.004,linen,6)
  for j in range(10):
   y=1.09+j*.023
   rod((k*.09,y,-.244),(k*.09,y+.013,-.244),.0018,linen,5)
  for j in range(4):
   x=k*(.053+.033*j)
   band((x,1.157,.148),(x,1.251,.148),.012,buckle,10)
   band((x,1.17,.148),(x,1.218,.148),.016,pack,10)
   rod((x,1.25,.148),(x,1.27,.148),.011,iron,10,.002)
  for j in range(kind+1):
   block((k*.248,1.308+j*.023,.118),(.081,.012,.008),linen,.003,k*.32)

 if kind==1:
  curve([(-.136,1.21,.134),(0,1.306,.173),(.136,1.21,.134)],.009,buckle)
  block((0,1.32,.161),(.056,.056,.017),buckle,.004,pi/4)
  block((0,1.32,.173),(.034,.034,.012),faction,.004,pi/4)
 part("Chest",(0,.91,0),None)
 start('Coattails')
 coat([([.61,.34,.72][kind],.296,.219,-.105),(.76,.242,.178,-.046),(.95,.173,.129,0)],faction,.81,.079)
 for k in [-1,1]:
  curve([(k*.063,1.399,-.125),(k*.046,1.31,-.246),(k*.073,1.18,-.249),(k*.105,1.061,-.224)],.034,faction)
 part("Cape",(0,.93,0),'Chest')
 start('Visage')
 oval((0,1.567,.009),(.123,.159,.116),rubber,24)
 oval((0,1.553,.066),(.112,.126,.091),gunmetal,24)
 for k in [-1,1]:
  oval((k*.055,1.587,.146),(.056,.041,.018),coal,16,k*.12)
  oval((k*.055,1.587,.164),(.037,.013,.006),spark,16,k*.12)
  oval((k*.082,1.509,.112),(.041,.045,.042),iron)
  band((k*.082,1.509,.128),(k*.082,1.509,.16),.037,black)
  for j in range(4):block((k*.082,1.49+.012*j,.162),(.051,.004,.004),gunmetal)
  curve([(k*.118,1.601,.037),(k*.122,1.54,.024),(k*.079,1.453,.098)],.012,pack)
 block((0,1.511,.144),(.074,.084,.056),gunmetal,.014)
 if kind==0:
  oval((0,1.66,0),(.153,.113,.163),canvas,28)
  oval((0,1.641,.018),(.185,.019,.207),canvas,28)
  belt(1.662,.157,.171,.033,faction)
 elif kind==1:
  oval((0,1.672,-.034),(.166,.156,.186),canvas,24)
  band((0,1.649,0),(0,1.674,0),.262,gunmetal,40)
  belt(1.715,.167,.182,.06,faction)
 else:
  oval((0,1.65,-.027),(.151,.128,.156),faction,20)
  oval((0,1.634,.074),(.155,.022,.144),rubber)
 for k in [-1,1]:
  # Raised lens seals, filter cage, communications earpieces.
  curve([(k*(.055+.054*cos(i*tau/24)),1.587+.034*sin(i*tau/24),.165) for i in range(25)],.004,buckle,6)
  oval((k*.039,1.595,.172),(.01,.004,.003),linen,8)
  for j in range(8):
   t=j*tau/8
   oval((k*.082+.033*cos(t),1.509+.033*sin(t),.163),(.003,.003,.003),buckle,6)
  rod((k*.114,1.557,0),(k*.147,1.557,0),.049,pack,18)
  rod((k*.147,1.557,0),(k*.154,1.557,0),.034,gunmetal,16)
  curve([(k*.145,1.554,.015),(k*.15,1.481,.054),(k*.105,1.455,.129),(k*.046,1.478,.145)],.007,rubber)
 for i in range(-2,3):block((i*.012,1.512,.174),(.005,.061,.006),coal,.001)
 part("Head",(0,1.426,0),"Chest")


 start("Carbine")
 for k in [-1,1]:
  p=(k*.235,1.313,0);q=(k*.308,1.073,.056);r=(k*.058,1.172,.28+k*.114)
  rod(p,q,.086,faction,14,.063)
  oval(q,(.074,.073,.078),black)
  sweep(q,r,[(0,.068),(.26,.074),(.8,.052),(1,.056)],rubber,12)
  for i in range(3):
   a=.46+.167*i
   band(V(q).lerp(V(r),a),V(q).lerp(V(r),a+.056),.067 if i<2 else .06,gunmetal,12)
  oval(r,(.074,.066,.071),hide)
  for i in range(4):oval((k*.039,1.188,r[2]+.025*i-.038),(.049,.039,.014),rubber,10)
 block((0,1.231,.28),(.089,.113,.44),black,.015)
 rod((0,1.248,.323),(0,1.248,.886),.043,iron)
 for i in range(3):
  z=.458+i*.054
  band((0,1.248,z),(0,1.248,z+.017),.053,gunmetal,14)
 rod((0,1.248,.884),(0,1.248,.906),.038,black)
 rod((0,1.248,.904),(0,1.248,.909),.022,spark)
 block((0,1.304,.293),(.034,.038,.286),gunmetal)
 part("Aim",(0,1.292,0),"Chest")
 for k,n in [(-1,"L"),(1,"R")]:
  x=k*.104
  start("Thigh")
  sweep((x,.894,0),(x,.454,.03),[(0,.078),(.23,.092),(.53,.086),(.91,.068),(1,.064)],rubber)
  band((x,.632,.02),(x,.679,.02),.085,hide,14)
  part("Upper"+n,(x,.862,0),None)
  start('Boot')
  oval((x,.463,.045),(.073,.094,.069),gunmetal)
  oval((x,.466,.076),(.065,.081,.052),black)
  block((x,.474,.128),(.05,.05,.009),buckle,.004,pi/4)
  sweep((x,.448,.025),(x,.093,0),[(0,.067),(.24,.081),(.59,.064),(1,.056)],hide,16)
  for i in range(5):
   h=.157+.059*i
   band((x,h,.011),(x,h+.019,.011),.067+i*.005,rubber,12)
   block((x+k*.017,h+.01,.087),(.039,.015,.013),gunmetal)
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

for n in range(3):patrol(n)
