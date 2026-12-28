source=open('foundry.py',encoding='utf-8-sig').read()
exec(source.split("for i in range(3):weapon(i)")[0])
verd=mat('Weathered copper','176769',.48,.46)
violet=mat('Indigo velvet','483481',.1,.57)
sand=mat('Ceramic','eee0c2',.05,.48)
orange=mat('Fire','ff6319',.04,.39,3)
for mode,tag in enumerate(["Oracle","Kiln","Lancer"]):
 code=source[source.index('def agent('):source.index('agent(False)')].replace("tag='Hex' if boss else 'Watch'","tag='"+tag+"'")
 code=code.replace(" part(\"Head\"",'''
 if mode==0:
  for k in (-1,1):
   for j in range(5):
    u=V((.115*k,1.56+j*.018,-.015))
    v=V((k*(.41-j*.056),1.69+.09*j,-.085))
    sweep(u,v,[(0,.018),(.37,.042),(.7,.025),(1,.001)],bone if j%2==0 else gold,9,.48)
  for n in range(2):
   curve([(.28*cos(t*pi/32),1.62+.31*sin(t*pi/32),-.19+n*.08) for t in range(65)],.009,light[1] if n else gold)
  oval((0,1.735,.151),(.042,.083,.03),light[1])
 elif mode==1:
  block((0,1.576,.025),(.325,.375,.291),black,.068)
  for j in range(8):
   block(((j-3.5)*.032,1.49,.174),(.016,.143,.025),orange if j%2 else bronze)
  block((0,1.611,.174),(.273,.04,.05),orange)
  for k in (-1,1):
   curve([(k*.13,1.64,.005),(k*.257,1.71,.03),(k*.283,1.872,.051),(k*.24,1.965,.086)],.046,bronze)
 else:
  oval((0,1.74,-.034),(.033,.205,.168),faction)
  curve([(0,1.746,.164),(0,1.832,.085),(0,1.881,-.05),(0,1.81,-.176),(0,1.691,-.211)],.025,gold)
  for k in (-1,1):block((k*.106,1.501,.106),(.071,.164,.044),bronze,.019,k*.15)
 part("Head"''')
 code=code.replace(' part("Chest"', '''
 if mode==0:
  for k in [-1,1]:
   for i in range(3):
    oval((k*(.242+i*.032),1.331+i*.061,-.012),(.136,.048,.118),bone if i!=1 else gold,16,k*.41)
  for j in range(3):
   curve([(.21*cos(i*pi/20),1.372-(.137+j*.044)*sin(i*pi/20),.034+.147*sin(i*pi/20)) for i in range(21)],.006,gold)
 elif mode==1:
  for k in [-1,1]:
   oval((k*.291,1.336,0),(.192,.179,.187),bronze,20)
   for j in range(3):
    band((k*.326,1.364,.152+j*.014),(k*.326,1.364,.166+j*.014),.096-j*.021,[black,gold,orange][j])
   sweep((k*.192,1.026,-.197),(k*.25,1.845,-.25),[(0,.095),(.64,.094),(.7,.074),(.91,.061),(1,.093)],iron)
   for i in range(4):band((k*.25,1.71+i*.048,-.25),(k*.25,1.732+i*.048,-.25),.082,bronze)
  for i in range(5):block((0,1.067+.059*i,.14),(.31+i*.014,.05,.101),black,.012)
 else:
  for k in [-1,1]:
   for i in range(3):
    block((k*(.235+.034*i),1.332-i*.049,.053),(.203,.072,.247),gold if i==1 else iron,.024,-k*.36)
 part("Chest"''')
 code=code.replace('.33 if boss else .582','.24 if mode==0 else (.49 if mode==2 else .625)')
 if mode==0:code=code.replace('faction','violet').replace('spark','light[1]').replace('global light[1],violet','global violet')
 if mode==1:code=code.replace('faction','hide').replace('spark','orange')
 exec(code)
 agent(False)
for mode,name in enumerate(['Meridian','Crucible']):
 start(name)
 glow=orange if mode else light[1]
 skin=iron if mode else verd
 for h,r,m in [(0,4.7,black),(.32,4.53,bronze),(.6,4.32,skin),(5,4.4,black),(5.4,4.6,gold),(5.65,4.7,skin),(6.1,4.55,bronze)]:
  band((0,h,0),(0,h+.31,0),r,m,48)
 rod((0,0,0),(0,6.34,0),4,black,48)
 for i in range(24):
  a=i*pi/12;x,z=4.2*cos(a),4.2*sin(a)
  rod((x,.75,z),(x,5,z),.136,bronze,10)
  rod((x*.97,1,z*.97),(x*.97,4.71,z*.97),.188,glow,10)
  for y in [1.01,4.83,5.88]:band((x,y,z),(x,y+.16,z),.264,gold,12)
 if not mode:
  oval((0,6.21,0),(4.29,5.21,4.29),verd,48)
  for i in range(16):
   a=i*pi/8
   curve([(4.3*cos(a)*cos(j*pi/32),6.18+5.25*sin(j*pi/32),4.3*sin(a)*cos(j*pi/32)) for j in range(17)],.067,gold)
  sweep((0,11,0),(0,17,0),[(0,1.03),(.13,1.15),(.18,.75),(.4,.72),(.5,.82),(.7,.21),(1,.015)],gold,24)
  oval((0,12.76,0),(.8,.82,.8),glow)
  for j in range(3):curve([(2.17*cos(a*pi/32),12.8+2.17*sin(a*pi/32)*cos(j*.92),2.17*sin(a*pi/32)*sin(j*.92)) for a in range(65)],.058,gold)
 else:
  for i in range(5):
   x=2.84*cos(i*tau/5);z=2.84*sin(i*tau/5);h=11+(i*3)%7
   rod((x,6,z),(x,h,z),1.16,iron,24,.74)
   for y in [7,8,h-1,h-.62,h-.23]:band((x,y,z),(x,y+.19,z),.86 if y>8 else 1.18,glow if y==h-.62 else bronze)
   for j in range(6):
    a=j*pi/3
    rod((x+cos(a),6,z+sin(a)),(x+.79*cos(a),h,z+.79*sin(a)),.067,bronze,8)
 finish()
 export(name)
