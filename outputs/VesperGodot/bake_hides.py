"""Tileable packed skin maps. Run with Blender's bundled Python and NumPy."""
import numpy as np
import struct, zlib
from pathlib import Path
out=Path(__file__).parent/'surfaces'
def chunk(k,v):
    return struct.pack('>I',len(v))+k+v+struct.pack('>I',zlib.crc32(k+v))
def save(name,data):
    n=data.shape[0]
    rows=b''.join(b'\0'+row.tobytes() for row in data)
    (out/name).write_bytes(b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',struct.pack('>IIBBBBB',n,n,8,6,0,0,0))+chunk(b'IDAT',zlib.compress(rows,2))+chunk(b'IEND',b''))
N=1024
y,x=np.indices((N,N),dtype=np.float32)/N
tau=np.pi*2
def wave(v):return np.sin(v*tau)
def noise(n,m):
    tab=rng.random((m,n),dtype=np.float32)-.5
    i,j=(x*n).astype(int),(y*m).astype(int)
    a,b=x*n-i,y*m-j
    a,b=a*a*(3-2*a),b*b*(3-2*b)
    return ((1-a)*tab[j,i]+a*tab[j,(i+1)%n])*(1-b)+b*((1-a)*tab[(j+1)%m,i]+a*tab[(j+1)%m,(i+1)%n])
def ridge(v,w):return np.exp(-abs(v)/w)
def terrain():
    global rng
    for i,name in enumerate(["loam","brine","slag","rime","petals"]):
        rng=np.random.default_rng(716+i)
        grit=noise(310,290)
        base=noise(8,9)+.53*noise(17,21)+.23*noise(61,56)
        u=x+.027*base
        v=y+.025*base
        if i==0: h=.55*base+.18*grit+.18*noise(98,86)+.21*ridge(wave(5*u+v*3)+base,.14)
        if i==1: h=.24*wave(16*v+wave(4*u)*.22)+.38*noise(9,65)+.17*base+.039*grit
        if i==2: h=.53*base+.27*grit-.48*ridge(base,.075)+.19*noise(7,127)
        if i==3: h=.15*grit+.21*base-.42*ridge(wave(3*u+2*v)+base,.041)+.12*noise(80,10)
        if i==4: h=.32*base+.17*grit+.23*ridge(wave(5*u+wave(5*v)*.4)*wave(6*v+u),.23)
        rgba=[.5+(np.roll(h,1,axis)-np.roll(h,-1,axis))*.91 for axis in (1,0)]
        rgba.extend([.5+.45*h,.55+.32*base+.18*grit])
        save(name+'.png',(np.clip(np.stack(rgba,-1),0,1)*255).astype('uint8'))
terrain()
for k in range(15):
    rng=np.random.default_rng(815+k)
    grain=noise(213,215)
    cloud=noise(7,8)+noise(19,22)*.48+noise(41,58)*.28
    u=x+.009*cloud
    v=y+.006*cloud
    a=u*12+(np.floor(v*12)%2)*.5
    b=v*12%1-.5
    scale=(a%1-.5)**2+b*b
    lattice=wave(6*u+4*v)*wave(6*u-4*v)
    threads=noise(112,6)
    if k==0:h=.52*ridge(scale-.19,.041)+.25*wave(u*6+v*2)+threads*.4
    if k==1:h=.43*ridge(lattice,.1)+.52*threads+cloud*.3
    if k==2:h=.39*ridge(wave(8*u+.3*wave(2*v)),.23)+.25*wave(17*u+v)+cloud*.31
    if k==3:h=.43*wave(u*3+wave(v)*.5)+.37*ridge(scale-.13,.035)
    if k==4:h=.35*ridge(scale-.12,.056)+.46*cloud+grain*.14
    if k==5:h=.48*wave(12*v+.4*wave(6*u))-.42*ridge(b+abs(a%1-.5)-.26,.051)
    if k==6:h=cloud*.6-.84*ridge(cloud,.045)+.21*grain
    if k==7:h=.64*ridge(wave(x*4)*wave(y*4),.09)+.26*ridge(scale-.133,.035)+.18*noise(6,181)
    if k==8:h=.62*threads+.24*wave(9*u+wave(2*v)*.36)+cloud*.38
    if k==9:h=.36*wave(4*u+v)+.42*ridge(wave(u*11+wave(2*v)*.16),.14)
    if k==10:h=.44*wave(8*u+.41*wave(v*3))+.3*noise(83,4)+cloud*.21
    if k==11:h=.34*abs(lattice)+.36*cloud-.53*ridge(wave(u*3+v*4)+cloud,.06)
    if k==12:h=.37*wave(12*v)+.49*ridge(wave(7*u+v)*wave(v*6),.21)+.24*grain
    if k==13:h=.51*ridge(b+(a%1-.5)**2*1.7-.23,.07)+cloud*.45
    if k==14:h=threads*.62+.48*wave(u*11+wave(v*2)*.22)+.27*cloud
    h=h+.048*grain
    tex=[.5+(np.roll(h,1,axis)-np.roll(h,-1,axis))*.91 for axis in (1,0)]
    tex.extend([.46+.47*h+.14*cloud,.58-.33*h+.14*grain+.21*cloud])
    save('hide_%02d.png'%k,(np.clip(np.stack(tex,-1),0,1)*255).astype('uint8'))
