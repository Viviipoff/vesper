exec(open('foundry.py',encoding='utf-8-sig').read().split("for i in range(3):weapon(i)")[0])
green=mat('Fluted jade','17535b',.34,.52)
cream=mat('Marble','e4c591',.21,.43)
bright=mat('Neon','ffb543',.05,.35,1.9)
dark=mat('Patinated iron','272333',.42,.51)
start("Pavilion")
block((0,0,-.139),(7.78,3.21,.219),dark,.041)
for k in [-1,1]:
 for j in [0,1,2]:
  y=k*(1.48+j*.067)
  block((0,y,.041),(7.89+j*.045,.066,.15+j*.061),[bronze,green,gold][j],.012)
 for x in [k*3.747,k*1.193]:
  sweep((x,-1.47,0),(x,1.46,0),[(0,.185),(.09,.17),(.11,.11),(.17,.117),(.76,.11),(.89,.124),(.92,.178),(1,.19)],green,12)
  for y in [-1.25,-1.13,.97,1.17,1.24,1.38]:band((x,y,0),(x,y+.047,0),.166 if abs(y)>1.16 else .138,bronze,12)
  for j in range(5):
   a=(j-2)*.46
   rod((x+.116*sin(a),-1.11,.116*cos(a)),(x+.116*sin(a),1.19,.116*cos(a)),.0095,gold,6)
  block((x,1.115,.139),(.132,.132,.029),gold,.007,pi/4)
  block((x,1.118,.16),(.087,.087,.014),bright,.007,pi/4)
 for j in range(5):
  x=k*(3.47-j*.116)
  curve([(k*3.56,1.3-j*.118,.082),(x,1.23-j*.094,.114),(x-.34*k,1.4,.092)],.023,bronze)
 for x in [k*3.7,k*1.22]:
  curve([(x,1.41,.03),(x,1.413,.35),(x,1.36,.5),(x,1.27,.56),(x,1.13,.56)],.032,dark)
  sweep((x,1.2,.56),(x,.65,.56),[(0,.038),(.18,.087),(.23,.18),(.33,.178),(.85,.11),(1,.019)],bronze,8)
  rod((x,1.03,.56),(x,.773,.56),.188,bright,8,.121)
  for j in range(4):
   a=j*pi/2
   rod((x+.189*cos(a),1.039,.56+.189*sin(a)),(x+.128*cos(a),.742,.56+.128*sin(a)),.015,dark,6)
for i in range(-15,16):
 oval((i*.244,1.548,.181),(.045,.044,.036),bright,8)
finish();export("Pavilion")
start('Scallop')
for i in range(19):
 x=(i-9)*.39
 m=red if i%2==0 else cream
 patch([[V((x+u*.195,.08*cos(u*pi/2)-.76*(1-cos(a)),1.37*sin(a))) for u in [-1,-.5,0,.5,1]] for a in [j*pi/14 for j in range(8)]],m,False,False)
 block((x,-.812,1.38),(.39,.17,.041),m,.014)
 oval((x,-.886,1.38),(.194,.11,.029),m,12)
rod((-3.83,-.723,1.361),(3.83,-.723,1.361),.047,bronze)
for k in [-1,1]:
 rod((3.57*k,-1.21,0),(3.57*k,-.737,1.34),.037,dark)
finish();export('Scallop')
start("Catwalk")
for y in [0,3.]:
 block((0,y,.624),(5.4,.136,1.39),dark,.03)
 for j in range(-12,13):
  x=j*.215
  rod((x,y,1.231),(x,y+.921,1.231),.018,dark,6)
  if not j%3:block((x,y+.48,1.231),(.18,.18,.042),bronze,.013,pi/4)
 for h in [.15,.78,.93]:
  rod((-2.66,y+h,1.235),(2.66,y+h,1.235),.029,dark,7)
 for k in [-1,1]:
  rod((k*2.628,y-.92,0),(k*2.628,y,1.24),.054,dark,7)
  rod((k*2.628,y+.93,0),(k*2.628,y+.93,1.24),.034,dark,7)
for z in [1.32,2.1]:
 for h in [0,.82]:rod((-2.36,h,z),(2.357,3+h,z),.053,dark,7)
 for j in range(0,17,2):rod((-2.36+j*.294,j*.1875,z),(-2.36+j*.294,j*.1875+.82,z),.021,dark,6)
for j in range(17):block((-2.36+j*.294,j*.1875,1.71),(.315,.056,.8),dark,.02)
finish();export("Catwalk")
start("Lantern")
for k in [-1,1]:
 for a in range(6):
  x=k*(.21+.068*a)
  rod((x,-1.2+.08*a,.02),(x,1.25-.09*a,.02),.033,bronze,8)
  rod((x,-.9+.08*a,.04),(x,.92-.09*a,.04),.024,bright,8)
for r,m in [(.69,dark),(.612,gold),(.565,green)]:
 band((0,0,.04),(0,0,.81-r),r,m,32)
for j in range(12):
 a=tau*j/12.
 block((.462*sin(a),.462*cos(a),.268),(.036,.105,.038),bright,.007,-a)
rod((0,0,.277),(-.187,.317,.277),.026,gold)
rod((0,0,.277),(.258,.131,.277),.024,gold)
oval((0,0,.287),(.057,.057,.032),bright,10)
finish();export("Lantern")

