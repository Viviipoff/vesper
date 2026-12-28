from pathlib import Path
src=Path('district.py').read_text('utf-8-sig')
exec(src[:src.index('for mode,tag')])
silk=mat("Midnight silk","251b45",.12,.45)
wine=mat("Garnet silk","790f2b",.12,.48)
silver=mat("Lilac silver","bfafd1",.64,.28)
ebony=mat("Hair","210f24",.21,.43)
skin=mat("Glazed porcelain","ffe1b5",.03,.47)
ruby=mat("Garnet","bd1028",.18,.18)
def braid(p,q,sag,m,r=.004,n=12):
 curve([V(p).lerp(V(q),i/n)-V((0,sag*sin(pi*i/n),0)) for i in range(n+1)],r,m,6)
def fringe(mode):
 for k in (-1,1):
  for i in range(3):
   a=(.081*k,.987+i*.016,.15);b=(.19*k,.9+i*.026,-.074)
   braid(a,b,.136-i*.019,gold if i%2 else bronze)
  for j in range(5):
   x=k*(.049+j*.017)
   band((x,.884,.164),(x,.938,.168),.009,gold if j%2 else bronze,8)
 if mode==1:
  for k in [-1,1]:
   for i in range(4):
    block((k*(.257+i*.035),1.426-i*.044,.006),(.225,.105,.411),[iron,black,bronze,black][i],.031,-k*.43)
    oval((k*(.28+i*.034),1.441-i*.052,.207),(.017,.017,.007),gold,8)
   for i in range(3):
    curve([(k*.275,1.31,-.144),(k*(.48+i*.022),1.28,-.218),(k*(.48+i*.019),1.073,-.123),(k*.26,.91+i*.041,.053),(k*.15,.964+i*.042,.115)],.016,bronze if i==1 else black)
  for i in range(12):
   a=i*pi/6
   rod((.145*cos(a),1.217+.145*sin(a),.177),(.145*cos(a),1.217+.145*sin(a),.222),.013,gold,7)
  for i,r in enumerate([.144,.125,.11,.08,.066]):
   band((0,1.217,.16+i*.011),(0,1.217,.178+i*.011),r,[bronze,iron,black,gold,orange][i])
 elif mode==0:
  for k in [-1,1]:
   for j in range(6):
    a=j*.18
    startp=V((k*.107,1.22,-.112))
    endp=V((k*(.244+.44*sin(a)),1.28+.687*cos(a)-.11*a,-.36))
    sweep(startp,endp,[(0,.009),(.47,.032),(.68,.054),(.86,.044),(1,.001)],silk if j%2 else violet,9,.26)
    rod(startp+V((0,0,.026)),endp,.009,gold,6,.001)
    oval(endp.lerp(startp,.226)+V((0,0,.041)),(.016,.039,.017),light[1],10,-k*a)
   for j in range(5):
    curve([(k*.015,1.02+j*.042,.135),(k*.133,1.12+j*.046,.106),(k*.19,1.251+j*.032,.049)],.006,gold)
  block((0,1.084,.148),(.104,.104,.019),silver,.01,pi/4)
  oval((0,1.084,.168),(.032,.059,.02),light[1])
 else:
  for k in [-1,1]:
   for j in range(4):
    braid((k*.071,1.33-j*.042,.145),(k*.182,1.341-j*.036,.104),.022,gold,.004)
   for j in range(7):
    p=V((k*(.214+j*.017),1.33-.004*j,.128))
    rod(p,p+V((k*.019,-.098+.019*cos(j),.014)),.009,bronze if j%2 else gold,6,.004)
  if mode==3:
   for j in range(7):
    a=j*pi/8
    for k in [-1,1]:
     p=V((k*.135,1.267,-.104));v=V((k*(.386+.164*sin(a)),1.573+.282*cos(a),-.195))
     sweep(p,v,[(0,.017),(.67,.084),(.86,.056),(1,.001)],wine if j%2 else coal,10,.39)
     rod(p+V((0,0,.04)),v,.009,gold,6,.001)
def mantle(mode):
 for k in [-1,1]:
  n=19
  hem=.54 if mode in [2,4] else (.71 if mode==1 else .166)
  if mode in [2,3] and k>0:hem+=.147
  def panel(t,a):
   ang=.74+a*2.345
   y=.963-(.963-hem)*t+.12*t*cos(ang)+t*.054*sin(ang*6)
   w=.17+t*(.202 if mode==0 else .161)+.022*t*sin(ang*13+t)
   return V((k*w*sin(ang),y,w*cos(ang)-.144*t*t+.016))
  rows=[[panel(j/10,i/n) for i in range(n+1)] for j in range(11)]
  patch(rows,[silk,hide,faction,wine,faction][mode],False,False)
  for t in (1.,.945):curve([panel(t,i/n)+V((k*.004,0,.002)) for i in range(n+1)],.005,gold if t==1 else bronze)
  curve([panel(j/12,0) for j in range(13)],.007,gold)
  for j in range(1,8):
   p=panel(.835,j/8.)
   block(p,(.026,.026,.008),gold,.003,pi/4)
def visage():
 oval((0,1.591,-.006),(.134,.17,.139),ebony,24)
 profiles=[(1.435,.024,.044,.069),(1.449,.049,.061,.061),(1.472,.075,.079,.045),(1.516,.096,.105,.03),(1.539,.112,.111,.022),(1.566,.113,.103,.02),(1.594,.119,.122,.015),(1.635,.117,.127,.013),(1.7,.089,.101,.006),(1.734,.012,.02,0)]
 patch([[V((w*sin(i*tau/32),y,d*cos(i*tau/32)+z)) for i in range(32)] for y,w,d,z in profiles],skin)
 sweep((0,1.594,.115),(0,1.509,.151),[(0,.012),(.67,.013),(.84,.018),(1,.007)],skin,12)
 for k in [-1,1]:
  curve([(k*.006,1.557,.137),(k*.037,1.567,.134),(k*.078,1.573,.112),(k*.113,1.595,.088)],.016,coal)
  curve([(k*.02,1.551,.145),(k*.047,1.558,.144),(k*.077,1.568,.128)],.006,light[1])
  curve([(k*.017,1.589,.143),(k*.051,1.598,.131),(k*.094,1.604,.107)],.005,ebony)
  curve([(0,1.488,.129),(k*.011,1.491,.129),(k*.037,1.488,.119)],.005,wine)
  oval((0,1.48,.126),(.025,.006,.007),ruby)
  oval((k*.073,1.535,.122),(.006,.009,.006),gold,8)
  for j in range(8):
   curve([(k*.02,1.706,-.014),(k*.112,1.682,.011-j*.014),(k*(.123+.007*j),1.585,.067-j*.018),(k*(.154+.005*j),1.464,.071-j*.035),(k*(.124+.023*j),1.341,.069-j*.041),(k*(.177+.014*j),1.233-.051*sin(j),.086-j*.048)],.024,silk if j%3 else ebony)
  for j in range(4):
   curve([(k*.007,1.642+j*.019,.135),(k*.061,1.657+j*.019,.128),(k*.097,1.64+j*.019,.097),(k*.121,1.565+j*.018,.067)],.018,ebony)
  for j in range(3):
   p=(k*(.119+j*.008),1.56,.111)
   q=(k*(.15+j*.017),1.357+j*.055,.123)
   rod(p,q,.003,gold,6)
   oval(q,(.012,.025,.013),light[1] if j==0 else gold,10)
 for j in range(-4,5):
  p=(j*.033,1.611+.004*abs(j),.155-.018*abs(j))
  q=(j*.049,1.851-.031*abs(j),.021)
  sweep(p,q,[(0,.004),(.44,.033),(.71,.024),(1,.001)],gold,9,.5)
  oval(V(p).lerp(V(q),.48)+V((0,0,.027)),(.013,.023,.013),light[1] if j%2==0 else violet,10)
def equipment(mode):
 if mode==1:
  for k in [-1,1]:
   for j in range(3):
    band((k*.297,1.207-j*.052,.035),(k*.301,1.168-j*.052,.051),.122,iron if j%2==0 else bronze,14)
  for i in range(6):
   a=i*tau/6
   rod((.078*cos(a),1.241+.078*sin(a),.321),(.078*cos(a),1.241+.078*sin(a),.982),.033,iron,10)
   rod((.078*cos(a),1.241+.078*sin(a),.983),(.078*cos(a),1.241+.078*sin(a),.987),.021,orange,10)
  for z in [.41,.69,.88]:band((0,1.241,z),(0,1.241,z+.052),.121,bronze)
 elif mode==0:
  for j in [-1,1]:
   for k in [-1,1]:
    sweep((j*.049,1.24,.432),(j*.083,1.24+k*.067,1.01),[(0,.018),(.25,.048),(.6,.026),(1,.001)],silver,8,.35)
  for i in range(3):
   curve([(.132*cos(t*pi/16),1.24+.132*sin(t*pi/16),.559+i*.117+.033*cos(t*pi/8)) for t in range(33)],.005,light[1])
 else:
  for i in range(4):
   block((-.064,1.242,.212+i*.043),(.022,.082,.038),gold,.009)
  band((0,1.251,.826),(0,1.251,.898),.062,black)
  rod((0,1.251,.899),(0,1.251,.913),.035,spark)
  if mode==2:
   sweep((0,1.21,.711),(0,1.175,1.19),[(0,.022),(.51,.033),(1,.001)],bone,6,.42)

for mode,tag in enumerate(["Oracle","Kiln","Lancer","Hex","Watch"]):
 if mode<3:
  setup=src[src.index(" code=source"):src.index(" exec(code)")]
  exec("if True:\n"+setup)
 else:code=source[source.index('def agent('):source.index('agent(False)')]
 if mode==0:
  code=code[:code.index(" start('Visage')")]+" start('Visage')\n visage()\n"+code[code.index(' part("Head"'):]
 if mode==1:
  code=code.replace('x=k*.104','x=k*.149').replace("  part(\"Shin\"",'''  for j in range(3):
   oval((x,.244+.071*j,.044),(.109,.13,.115),iron if j%2 else bronze)
  block((x,.088,.073),(.219,.145,.331),iron,.058)
  part("Shin"''')
 if mode==4:
  code=code.replace(' part("Head"', ''' sweep((0,1.66,0),(0,1.823,0),[(0,.151),(.75,.161),(.95,.168),(1,.145)],black,24)
 belt(1.773,.167,.167,.021,bronze)
 belt(1.791,.168,.168,.009,gold)
 for k in (-1,1):
  curve([(k*.141,1.651,.055),(k*.121,1.57,.108),(k*.033,1.519,.161),(0,1.513,.164)],.009,bronze)
  for j in range(4):rod((k*(.022+j*.017),1.457+j*.007,.149),(k*(.022+j*.017),1.501+j*.009,.161),.006,gold,7)
 block((0,1.72,.167),(.071,.071,.016),gold,.004,pi/4)
 block((0,1.72,.18),(.045,.045,.009),spark,.004,pi/4)
 part("Head"''')
 code=code.replace(' part("Chest"',' fringe(mode)\n part("Chest"').replace(' part("Aim"',' equipment(mode)\n part("Aim"')
 code=code[:code.index(" start('Gorget')")]+" start('Gorget')\n mantle(mode)\n"+code[code.index(' part("Cape"'):]
 exec(code)
 agent(mode==3)
