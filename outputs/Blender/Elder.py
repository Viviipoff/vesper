import bpy,random,math
from mathutils import Vector
from math import sin,cos,pi,tau
from pathlib import Path
out=Path(__file__).resolve().parent
bpy.ops.wm.read_factory_settings(use_empty=True)
random.seed(471)
r=random.uniform
V=Vector
wood=bpy.data.materials.new('Bark')
leaf=bpy.data.materials.new('Foliage')
verts=[];faces=[];slots=[]
def point(p):
    verts.append(tuple(p));return len(verts)-1
def face(indices,mat=0):
    faces.append(indices);slots.append(mat)
def stem(path,radii,n):
    rings=[]
    for i,p in enumerate(path):
        axis=(path[min(i+1,len(path)-1)]-path[max(0,i-1)]).normalized()
        if not i:u=axis.orthogonal().normalized()
        v=axis.cross(u).normalized();u=v.cross(axis).normalized()
        ring=[]
        for j in range(n):
            a=tau*j/n
            ring.append(point(p+(u*cos(a)+v*sin(a))*radii[i]*(1+.113*sin(a*5+i*.45))))
        if i:
            for j in range(n):face([rings[-1][j-1],rings[-1][j],ring[j],ring[j-1]])
        rings.append(ring)
    face(rings[-1])
def crown(p,s):
    for i in range(80):
        a=r(0,tau);d=s*r(.06,1)**.5
        c=p+V((cos(a)*d,sin(a)*d,r(-.36,.41)*s-.27*d))
        a=r(0,tau)
        u=V((cos(a),sin(a),r(-.6,.6)))*s*r(.085,.24)
        v=V((-sin(a),cos(a),r(-1,1)))*s*r(.07,.18)
        face([point(c-u),point(c-v),point(c+u),point(c+v)],1)
def fork(p,axis,width,depth):
    end=p+axis
    mid=p+axis*.5+V((r(-.65,.65),r(-.65,.65),-.6))*width**.45
    stem([p,mid,end],[width,width*.71,width*.35],max(5,int(10*width)))
    if depth==0:
        crown(end,r(1.45,2.7));return
    for j in range(3):
        a=r(0,tau);l=axis.length*r(.38,.62)
        fork(end,axis*.29+V((cos(a),sin(a),r(.18,.95)))*l,width*.48,depth-1)
trunk=[V((sin(i*.79)*1.42,cos(i*.54)*.98,i*2.35-.8)) for i in range(10)]
stem(trunk,[3.45,2.5,2.18,1.9,1.72,1.48,1.2,.98,.69,.34],21)
for j in range(16):
    a=j*tau/16
    direction=V((cos(a),sin(a),0))
    stem([trunk[2],trunk[1]+direction*1.6,direction*3.4+V((0,0,.7)),direction*r(5,9)-V((0,0,.4))],[.73,1.07,.69,.1],8)
for i in range(15):
    a=2.4*i
    p=trunk[3+i%7]
    fork(p,V((cos(a)*r(4,8),sin(a)*r(4,8),r(2,6))),r(.52,1.05),2)
for i in range(130):
    a=r(0,tau);d=r(1,2.3)
    crown(V((d*cos(a),d*sin(a),r(1,10))),r(.25,.68))
mesh=bpy.data.meshes.new('Elder')
mesh.from_pydata(verts,[],faces)
mesh.materials.append(wood);mesh.materials.append(leaf)
for p,m in zip(mesh.polygons,slots):
    p.material_index=m;p.use_smooth=not m
obj=bpy.data.objects.new('Elder',mesh)
bpy.context.collection.objects.link(obj)
bpy.ops.export_scene.gltf(filepath=str(out.parent/'VesperGodot/models/Elder.glb'),export_format='GLB')
bpy.ops.wm.save_as_mainfile(filepath=str(out/'Elder.blend'))
