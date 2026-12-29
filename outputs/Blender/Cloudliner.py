from pathlib import Path
exec((Path(__file__).parent/'Workshop.py').read_text('utf8'))
canvas=mat("Ivory silk","e4c88c")
scarlet=mat("Vermilion","aa3621")
petrol=mat("Hull","183a40",.36)
lamp=mat("Lamp","ffcd75",.05,.25,1.9)
start("Stratos")
def hull(t,a,off=0):
    rad=7.6*max(.001,cos(t))**.81*(1.-.14*sin(t))+off
    return V((24*sin(t),rad*cos(a),rad*sin(a)))
for k in range(24):
    a=tau*k/24
    for t,b,m in [(-1.56,-1.23,petrol),(-1.23,-1.15,scarlet),(-1.15,.59,canvas),(.59,.71,scarlet),(.71,.81,canvas),(.81,.88,scarlet),(.88,1.56,petrol)]:
        patch([[hull(t+(b-t)*j/14,a+i*tau/96,.052*sin(i*pi/4)) for i in range(5)] for j in range(15)],m,False,False)
    curve([hull(-1.53+3.06*j/42,a,.04) for j in range(43)],.043,bronze)
for t in [-1.21,-.91,-.6,-.29,.02,.33,.64,.92,1.17]:
    curve([hull(t,j*tau/72,.076) for j in range(73)],.065,bronze)
for s in [-1,1]:
    for j in range(9):
        x=j*1.9-8
        rod((x,-8.7,s*1.29),(x,-5,s*5.2),.047,black)
    for i in range(11):
        block((-8+i*1.5,-9.41,s*1.72),(1.06,.53,.06),lamp)
    for i in range(2):
        x=i*12-6
        rod((x,-8,0),(x,-8,s*5.5),.18,iron)
        band((x-2,-8,s*5.5),(x+2,-8,s*5.5),.85,petrol)
        for k in range(4):
            a=k*pi/2+.24
            rod((x-2.1,-8,s*5.5),(x-2.1,-8+2.55*cos(a),s*5.5+2.55*sin(a)),.26,bronze,8,.06)
    for i in range(2):
        tip=V((25,0,0));tip[1+i]=10*s
        root=V((13,0,0));root[1+i]=3*s
        rod(root,tip,.92,scarlet,5,.31)
        rod(tip,(22,0,0),.38,petrol,6,1.23)
block((0,-9.6,0),(18,2,3.4),petrol,.49)
block((0,-8.62,0),(19,.24,3.78),bronze,.09)
oval((-8,-9.53,0),(2.57,1.08,1.7),petrol)
oval((-10,-9.53,0),(.68,.57,.79),lamp)
finish()
export('Cloudliner')
