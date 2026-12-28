source=open('foundry.py',encoding='utf-8-sig').read().split("for i in range(3):weapon(i)")[0]
engrave="""
 for side in [-1,1]:
  for j in range(7):
   z=-.239+j*.031
   for sign in [-1,1]:
    curve([(.062*side,.064,z),(.066*side,.068,z+.005),((.066+.008*sign)*side,.068,z+.013),(.066*side,.068,z+.021),(.062*side,.064,z+.025)],.00093,gold,5)
  for j in range(10):
   oval((side*.025,.069,-.261+j*.03),(.0024,.0024,.006),c if j%3==0 else bronze,8)
 if hero==0:
  for x in [-.062,.062]:
   cylinder(-.085,-.066,.032,black,x,.075)
   cylinder(-.067,-.062,.03,bronze,x,.075)
   cylinder(-.061,-.058,.026,bone,x,.075)
   cylinder(-.058,-.057,.022,black,x,.075)
   for i in range(12):
    a=1.96+i*.495
    rod((x+.017*cos(a),.075+.017*sin(a),-.056),(x+.021*cos(a),.075+.021*sin(a),-.056),.00084,c if i%3==0 else gold,6)
   rod((x,.075,-.055),(x+.01,.09,-.055),.0014,red)
   oval((x,.075,-.054),(.003,.003,.001),gold,8)
   curve([(x,.061,-.075),(x*1.36,.046,-.06),(x*1.43,.026,.004),(x*1.29,.014,.069),(x*.95,.014,.088)],.006,black)
   for j in range(6):cylinder(-.03+j*.014,-.025+j*.014,.0086,bronze,x*1.38,.038-j*.004)
 if hero==1:
  for k in [-1,1]:
   for i in range(3):
    a=V((.042*k,.012,-.24+.052*i));b=V(((.113-.01*i)*k,.125,-.078+.055*i))
    for j in range(4):
     o=a.lerp(b,.21+j*.14)
     q=o+V((k*.026,.057,-.027))
     sweep(o,q,[(0,.002),(.52,.01),(1,.0002)],paint if j%2 else gold,7,.28)
 if hero==2:
  for j in range(9):
   t=tau*j/9
   rod((.051*cos(t),.12+.051*sin(t),-.137),(.051*cos(t),.12+.051*sin(t),-.051),.0025,bronze)
"""
exec(source.replace(" finish()\n start('Cycler')",engrave+" finish()\n start('Cycler')"))
for h in range(3):weapon(h)
jade=mat('Jade enamel','125964',.4,.51)
for i in range(2):
 c=[spark,light[0]][i];m=[red,jade][i]
 start("Belfry")
 for y,r,h,s in [(0,1.88,.27,black),(.24,1.8,.14,bronze),(.38,1.64,.52,iron),(.89,1.67,.11,gold),(1,1.48,.2,black),(1.2,1.46,.08,c),(1.28,1.42,.19,bronze),(1.46,1.34,2.38,m),(3.8,1.45,.16,black),(3.96,1.51,.19,bronze),(4.15,1.47,.07,c),(4.22,1.43,.08,gold)]:
  band((0,y,0),(0,y+h,0),r,s,16)
 sweep((0,4.27,0),(0,6.17,0),[(0,1.42),(.18,1.16),(.3,.79),(.47,.68),(.62,.44),(.74,.37),(1,.073)],black,24)
 for j in range(16):
  a=tau*j/16
  u=V((sin(a),0,cos(a)))
  def p(r,y):return u*r+V((0,y,0))
  rod(p(1.45,.46),p(1.45,3.98),.081,black,8)
  for h in [.6,1.2,1.59,3.64]:band(p(1.45,h),p(1.45,h+.103),.122,gold,10)
  rod(p(1.48,1.72),p(1.48,3.58),.031,c,8)
  curve([p(1.41,4.26),p(1.15,4.61),p(.81,4.84),p(.69,5.15),p(.39,5.69),p(.09,6.17)],.042,bronze)
  if j%4==2:
   sweep(p(1.49,.38),p(1.49,5.67),[(0,.316),(.15,.239),(.66,.154),(.74,.27),(.86,.194),(1,.012)],bronze,8)
   oval(p(1.49,4.92),(.192,.261,.192),c,12)
 for k in [-1,1]:
  for r,z,s in [(1.26,1.12,black),(1.18,1.26,bronze),(1.08,1.33,gold),(1.04,1.39,black),(.821,1.42,m),(.73,1.45,bronze),(.61,1.5,black),(.44,1.54,c)]:
   band((0,2.65,k*z),(0,2.65,k*(z+.09)),r,s,48)
  for j in range(32):
   a=tau*j/32
   block((.939*cos(a),2.65+.939*sin(a),k*1.515),(.172 if j%4 else .237,.046,.069),gold if j%4 else c,.011,a)
  for j in range(12):
   a=tau*j/12
   block((.63*cos(a),2.65+.63*sin(a),k*1.605),(.307,.065,.09),bronze,.019,a+.58)
  block((0,2.65,k*1.654),(.461,.461,.096),black,.043,pi/4)
  block((0,2.65,k*1.726),(.28,.28,.057),gold,.03,pi/4)
  oval((0,2.65,k*1.78),(.132,.137,.073),c,16)
 oval((0,5.81,0),(.262,.312,.262),c)
 finish();export('Belfry'+str(i))

