from pathlib import Path
src=Path('city.py').read_text('utf-8-sig')
custom="""
for k in [-1,1]:
 for j in [-1,1]:
  rod((.58*k,1.21,j*1.485),(.754*k,1.644,j*1.485),.015,black)
  rod((.477*k,1.32,j*1.493),(.681*k,1.771,j*1.493),.023,iron)
  for a in range(7):
   d=tau*a/7
   oval((k*.841+.175*sin(d),.854+.175*cos(d),1.838*j),(.018,.018,.018),gold,8)
  for i in range(4):
   h=.411+i*.055
   block((1.079*k,h,1.743*j),(.219,.034,.054),black,.013)
  oval((.594*k,.527,j*1.761),(.045,.044,.023),lamp,12)
 for y in [1.124,1.176]:block((0,y,1.711*k),(2.296,.014,.028),gold)
 for r,z,m in [(.156,1.769,black),(.136,1.789,bronze),(.102,1.812,enamel)]:
  band((0,.831,k*(z-.027)),(0,.831,k*z),r,m,24)
 for j in [-1,1]:block((j*.033,.821,k*1.821),(.025,.124,.019),gold,.004,-j*.436)
 block((0,1.881,1.441*k),(.922,.134,.074),black,.022)
 for j in range(11):block(((j-5)*.069,1.886,1.486*k),(.044,.064,.022),lamp if j%3 else bronze,.005)
 for j in [-1,1]:
  for n in range(3):
   u=.382+n*.147
   curve([(k*1.326,.571,j*u),(k*1.339,.761,j*(u+.092)),(k*1.339,.878,j*(u+.164)),(k*1.326,1.019,j*(u+.476))],.012,bronze)
 for j in [-1,1]:
  for n in range(4):
   block((k*1.29,1.202+j*.068,-1.23+n*.826),(.035,.024,.044),gold,.003)
"""
src=src.replace("finish()\nexport('CableCar')",custom+"finish()\nexport('CableCar')")
src=src.replace('finish()\nexport("Dynamos")','''
for k in [-1,1]:
 for j in range(8):
  block(((j-3.5)*.257,.644,k*1.747),(.081,.233,.026),iron,.009,.42)
  for h in [.146,.342]:oval(((j-3.5)*.319,h,k*1.888),(.032,.032,.021),bronze,10)
 for j in [-1,1]:
  for a in range(12):
   t=tau*a/12
   oval((j*.633+.493*cos(t),1.231+.493*sin(t),k*1.808),(.028,.028,.022),bronze,9)
   rod((j*.633+.226*cos(t),1.231+.226*sin(t),k*1.873),(j*.633+.189*cos(t),1.231+.189*sin(t),k*1.878),.014,gold,7)
  for i in range(4):
   curve([(k*1.268,.521+i*.09,j*.36),(k*1.341,.71+i*.12,j*.43),(k*1.34,.88+i*.13,j*.68),(k*1.26,.9+i*.16,j*1.51)],.034,black if i%2 else bronze)
finish()
export("Dynamos")''')
exec(src)
