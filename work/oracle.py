from pathlib import Path
src=Path('couture.py').read_text('utf-8-sig')
src=src[:src.index('for mode,tag in enumerate')]+src[src.index('for mode,tag in enumerate'):].replace('for mode,tag in enumerate(["Oracle","Kiln","Lancer","Hex","Watch"]):','for mode,tag in [(0,"Oracle")]:')
sash="""
 if mode==0:
  for k in [-1,1]:
   def trail(t,u):
    x=k*(.018+.122*u+t*(.118+.136*u)+sin(t*9+u*4)*.009)
    y=.967-t*(.575+.13*sin(u*3.14)+k*.066)
    z=.161+.095*sin(t*pi)+.04*sin(t*8.+u*4)+.034*sin(u*12)-.21*t*t*u
    return V((x,y,z))
   rows=[[trail(t/16,u/14) for u in range(15)] for t in range(17)]
   patch(rows,violet,False,False)
   for u in [0,.08,.92,1]:curve([trail(t/16,u)+V((0,0,.006)) for t in range(17)],.005,gold if u in [0,1] else silver)
   for t in [.92,1]:curve([trail(t,u/14)+V((0,0,.006)) for u in range(15)],.005,gold)
   for t in [.13,.25,.38,.54,.67,.82]:
    p=trail(t,.5)+V((0,0,.013))
    block(p,(.062,.062,.015),gold,.004,pi/4)
    block(p+V((0,0,.012)),(.042,.042,.016),silk,.004,pi/4)
    oval(p+V((0,0,.024)),(.008,.014,.009),light[1],8)
   for j in range(3):braid(trail(.13,.12),trail(.32+j*.103,.87),.049,gold,.003)
"""
src=src.replace('def visage():',sash+'\ndef visage():').replace('\n exec(code)','''
 code=code.replace(" part(\\"Aim\\"", " part(\\"Aim\\"")
 code=code.replace("  part(\\"Shin\\"", leg+"  part(\\"Shin\\"")
 exec(code)''')
leg="""
  for j in range(4):
   h=.168+j*.058
   for m in (-1,1):block((x+m*.029,h,.089),(.067,.016,.018),gold,.004,m*.42)
  for m in [-1,1]:
   oval((x+m*.073,.31,.012),(.021,.161,.044),violet,12)
   rod((x+m*.078,.197,.025),(x+m*.082,.548,.005),.007,gold,6,.001)
"""
exec(src)

