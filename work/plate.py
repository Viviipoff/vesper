from pathlib import Path
src=Path('couture.py').read_text('utf-8-sig')
src=src[:src.index('for mode,tag in enumerate')]+'''
for mode,tag in [(1,'Kiln')]:
 setup=src2[src2.index(" code=source"):src2.index(" exec(code)")]
 exec("if True:\\n"+setup)
 code=code.replace(" part(\\"Chest\\""," fringe(mode)\\n part(\\"Chest\\"").replace(" part(\\"Aim\\""," equipment(mode)\\n part(\\"Aim\\"")
 code=code.replace('x=k*.104','x=k*.146')
 code=code[:code.index("  oval((x,.463")]+shin+code[code.index('  part("Shin"'):]
 code=code.replace('  part("Upper"',thigh+'  part("Upper"')
 exec(code)
 agent(False)
'''
src2=Path('district.py').read_text('utf-8-sig')
thigh="""  for j in range(3):
   block((x,.591+j*.084,.019),(.223+j*.015,.103,.194),black if j==1 else iron,.023,-k*.071)
   block((x,.592+j*.084,.122),(.155,.02,.023),bronze,.004,-k*.071)
  for m in (-1,1):
   rod((x+m*.114,.489,.053),(x+m*.13,.809,-.021),.026,bronze,9)
"""
shin="""  for m in [-1,1]:
   band((x+m*.075,.458,.026),(x+m*.138,.458,.026),.089,iron,14)
   band((x+m*.138,.458,.026),(x+m*.148,.458,.026),.049,bronze,10)
   rod((x+m*.109,.133,-.061),(x+m*.111,.433,.011),.023,gold,9)
   band((x+m*.109,.149,-.065),(x+m*.11,.311,-.02),.037,black,10)
   band((x+m*.109,.279,-.033),(x+m*.11,.311,-.02),.039,bronze,10)
  block((x,.267,.015),(.18,.334,.166),iron,.033)
  block((x,.447,.116),(.223,.148,.107),black,.043)
  block((x,.456,.172),(.148,.148,.039),bronze,.025,pi/4)
  block((x,.456,.198),(.082,.082,.025),iron,.014,pi/4)
  block((x,.456,.214),(.052,.052,.016),orange,.009,pi/4)
  for i in range(3):
   h=.202+i*.065
   block((x,h,.092),(.217+i*.017,.099,.113),black if i==1 else iron,.026)
   for m in (-1,1):
    block((x+.05*m,h,.153),(.106,.021,.022),bronze,.008,m*.247)
    oval((x+.083*m,h+.024,.154),(.012,.012,.008),gold,8)
  block((x,.034,.069),(.258,.071,.392),coal,.017)
  block((x,.106,.066),(.242,.123,.387),black,.045)
  block((x,.103,.206),(.258,.108,.154),bronze,.029)
  for m in range(4):
   block((x+(m-1.5)*.056,.111,.285),(.028,.052,.015),iron,.004)
"""
exec(src)
start("Shutter")
block((0,0,-.061),(2.495,2.911,.07),dark if 'dark' in globals() else black,.026)
for j in range(23):
 y=-1.342+j*.121
 block((0,y,.014),(2.438,.122,.056),iron if j%5 else black,.014)
 block((0,y-.054,.05),(2.428,.012,.019),bronze if not j%5 else black)
for k in [-1,1]:
 block((k*1.19,0,.065),(.094,2.904,.13),black)
 for j in range(7):oval((k*1.19,-1.23+j*.401,.132),(.02,.02,.016),bronze,8)
for i,m in enumerate([bronze,black,gold,black]):
 block((0,0,.068+i*.034),(.683-i*.077,.683-i*.077,.04),m,.029,pi/4)
for k in [-1,1]:block((k*.079,0,.216),(.064,.393,.042),gold,.009,-k*.356)
finish();export('Shutter')

