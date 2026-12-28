exec(open("foundry.py",encoding="utf-8-sig").read().split("for i in range(3):weapon(i)")[0])
warm=mat("Ivory flame","ffcd80",0,.44,1.82)
jade=mat("Glazed metal","164547",.61,.39)
start("Argand")
sweep((0,0,0),(0,3.8,0),[(0,.213),(.04,.211),(.056,.179),(.153,.132),(.18,.131),(.20,.112),(.28,.071),(.84,.061),(.87,.098),(.9,.091),(.98,.163),(1,.184)],black,12)
for i in range(8):
 t=i*pi/4
 def p(y,r):return (r*cos(t),y,r*sin(t))
 rod(p(.204,.167),p(.636,.122),.015,bronze,6)
 rod(p(1.05,.069),p(3.13,.061),.008,bronze,5)
 curve([p(3.2,.068),p(3.384,.209),p(3.58,.279),p(3.722,.273),p(3.761,.126)],.033,jade)
for y,r in [(.09,.227),(.71,.151),(.81,.125),(1.01,.094),(3.17,.094),(3.39,.11),(3.65,.177),(3.742,.236),(3.805,.237),(4.46,.356),(4.539,.394)]:
 band((0,y,0),(0,y+.045,0),r,bronze,12)
rod((0,3.831,0),(0,4.479,0),.211,warm,8,.312)
for i in range(8):
 t=i*pi/4
 rod(p(3.82,.223),p(4.491,.324),.019,black,7)
 curve([p(4.459,.321),p(4.59,.352),p(4.61,.247),p(4.769,.091)],.016,gold)
 oval(p(4.493,.35),(.034,.036,.034),gold,8)
sweep((0,4.512,0),(0,4.92,0),[(0,.397),(.2,.352),(.29,.284),(.57,.158),(.67,.103),(.75,.075),(1,.031)],jade,16)
oval((0,4.89,0),(.07,.091,.07),gold,10)
finish();export('Argand')
for h,tag in enumerate(["Tithe","Chalice"]):
 start(tag)
 emissive=light[0] if h else warm
 for k in (-1,1):
  band((0,0,k*.011),(0,0,k*.047),.291,bronze,32)
  band((0,0,k*.043),(0,0,k*.057),.256,jade if h else black,32)
  for j in range(16):
   t=tau*j/16
   block((.218*cos(t),.218*sin(t),k*.064),(.024,.024,.016),emissive,.002,t)
  if h:
   for j in range(2):block((0,0,k*.074),(.105,.326,.03),emissive,.01,j*pi/2)
  else:
   for j in (-1,1):block((.048*j,0,.079*k),(.067,.277,.033),warm,.014,-j*.41)
 for j in range(4):
  t=j*pi/2
  sweep((.284*cos(t),.284*sin(t),0),(.444*cos(t),.444*sin(t),0),[(0,.022),(.29,.051),(1,.001)],gold,6)
 finish();export(tag)
