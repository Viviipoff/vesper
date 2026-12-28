exec(open("foundry.py",encoding="utf-8-sig").read().split("for i in range(3):weapon(i)")[0])
lamp=mat('Arc lamps','ffb24c',.06,.22,2.4)
glass=mat('Bottle glass','26445b',.58,.16)
enamel=mat('Sea green enamel','11585b',.44,.27)
plum=mat("Garnet paint","722038",.36,.27)
start('CableCar')
block((0,.395,0),(2.42,.37,3.54),black,.12)
block((0,.811,0),(2.49,.746,3.424),enamel,.119)
block((0,1.494,0),(2.31,.86,2.81),black,.12)
block((0,1.939,0),(2.56,.158,3.21),enamel,.067)
block((0,2.02,0),(2.44,.063,3.09),bronze,.019)
block((0,2.065,0),(2.26,.073,2.96),black,.027)
for h in [.49,.568,1.04,1.116]:block((0,h,0),(2.535,.039,3.486),bronze,.014)
for k in [-1,1]:
 for j in [-1,1]:
  band((k*1.014,.365,j*1.12),(k*1.291,.365,j*1.12),.36,coal,32)
  band((k*1.23,.365,j*1.12),(k*1.314,.365,j*1.12),.28,iron,32)
  band((k*1.301,.365,j*1.12),(k*1.346,.365,j*1.12),.193,bronze,24)
  for i in range(8):
   a=tau*i/8;oval((k*1.342,.365+.128*cos(a),j*1.12+.128*sin(a)),(.02,.031,.031),gold,10)
  block((.529*k,1.484,1.415*j),(.974,.638,.055),bronze,.027)
  block((.529*k,1.489,1.448*j),(.879,.557,.035),glass,.017)
  for d in [1.32,1.68]:block((k*.53,d,1.47*j),(.88,.02,.023),iron)
  rod((k*1.102,1.12,1.47*j),(k*1.102,1.866,1.47*j),.051,bronze)
  for r,d,m in [(.197,1.79,black),(.168,1.822,bronze),(.133,1.853,lamp)]:
   band((k*.841,.854,j*1.708),(k*.841,.854,j*d),r,m)
  rod((k*1.188,.583,j*1.694),(k*1.188,1.24,j*1.694),.028,gold)
 block((0,.326,1.8*k),(2.65,.165,.172),iron,.053)
 block((0,.358,1.89*k),(2.45,.026,.027),bronze)
 for i in range(-7,8):
  block((i*.066,.805,1.738*k),(.035,.39,.069),bronze,.014)
 for i in [-1,0,1]:
  block((k*1.168,1.483,i*.863),(.058,.663,.8),bronze,.025)
  block((k*1.205,1.484,i*.863),(.035,.557,.704),glass)
  for h in [1.31,1.42,1.53]:
   block((k*1.235,h,i*.863),(.032,.026,.75),iron)
  block((k*1.253,.804,i*.831),(.042,.393,.724),bronze,.02)
  block((k*1.286,.804,i*.831),(.029,.328,.662),enamel)
 for i in range(8):
  sphere_p=(k*1.305,.815,(i-3.5)*.084)
  oval(sphere_p,(.017,.026,.026),gold,8)
finish()
export('CableCar')
start('Dynamos')
block((0,.216,0),(2.73,.432,3.74),iron,.1)
block((0,.933,0),(2.45,1.41,3.35),plum,.08)
for k in [-1,1]:
 x=k*.633
 band((x,1.231,-1.69),(x,1.231,1.69),.63,iron,32)
 for z in range(-4,5):band((x,1.231,z*.36-.05),(x,1.231,z*.36+.05),.66,bronze,32)
 for j in [-1,1]:
  for r,d,m in [(.608,1.74,black),(.558,1.79,bronze),(.52,1.805,coal),(.43,1.818,iron),(.298,1.847,bronze),(.255,1.861,lamp),(.204,1.872,black),(.087,1.881,bronze)]:
   band((x,1.231,1.69*j),(x,1.231,d*j),r,m)
  for i in range(12):
   t=tau*i/12
   rod((x+.41*cos(t),1.231+.41*sin(t),1.832*j),(x+.226*cos(t+.28),1.231+.226*sin(t+.28),1.84*j),.031,gold)
 for y in [.65,.78,.91]:
  rod((k*1.29,y,-1.62),(k*1.29,y,1.62),.068,bronze)
 for j in [-1,1]:rod((k*1.263,.29,j*1.646),(k*1.263,2.005,j*1.646),.07,black)
for z in [-1.57,0,1.57]:
 block((0,1.989,z),(2.679,.18,.152),black,.03)
for i in range(-4,5):block((i*.28,2.04,0),(.253,.077,3.46),bronze if abs(i)==4 else iron,.015)
finish()
export("Dynamos")
