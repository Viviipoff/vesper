import bpy,bmesh,math,os
from math import *
from mathutils import Vector as V,Matrix
from pathlib import Path
out=Path(__file__).resolve().parent.parent
models=out/'VesperGodot'/'models'
models.mkdir(exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.context.preferences.filepaths.save_version=0
pi=math.pi
def linear(x):return ((x/255+.055)/1.055)**2.4
def mat(name,c,metal=0.,rough=.5,lit=0.):
 m=bpy.data.materials.new(name)
 m.use_nodes=True
 b=m.node_tree.nodes.get('Principled BSDF')
 rgba=tuple(linear(i) for i in bytes.fromhex(c))+(1.,)
 b.inputs['Base Color'].default_value=m.diffuse_color=rgba
 b.inputs['Roughness'].default_value=rough
 b.inputs['Metallic'].default_value=metal
 if lit:
  b.inputs['Emission Color'].default_value=rgba
  b.inputs['Emission Strength'].default_value=lit
 return m
bronze=mat("Antique brass","ae6635",.65,.3)
gold=mat("Gold leaf","f3bc61",.74,.243)
black=mat("Blued steel","282334",.66,.35)
iron=mat("Brushed iron","504655",.73,.315)
hide=mat("Cordovan leather","6d3930",.0,.62)
bone=mat("Ivory","e4cbaa",.07,.4)
rubber=mat("Black calfskin","291f29",0,.56)
coal=mat("Obsidian","0e0b15",.16,.41)
red=mat("Crimson velvet","9d192c")
faction=mat("Uniform","9e203d")
spark=mat("Signal","ff3040",0,.29,2.1)
light=[mat("Ether","53ffdd",0,.2,2.),mat("Amethyst","cf82ff",0,.25,2.2),mat("Amber","ffab44",0,.24,2.5)]
cloth=[mat("Turquoise twill","115158"),mat("Violet silk","5c2d86"),red]
def start(n):
 global verts,faces,ids,name
 verts=[];faces=[];ids=[];name=n
def patch(loops,m,wrap=True,cap=True):
 n=len(loops[0]);base=len(verts)
 for loop in loops:verts.extend(loop)
 for k in range(len(loops)-1):
  for j in range(n if wrap else n-1):
   a=base+k*n+j;b=base+k*n+(j+1)%n
   faces.append((a,b,b+n,a+n));ids.append(m)
 if cap:
  faces.extend([tuple(range(base+n-1,base-1,-1)),tuple(range(len(verts)-n,len(verts)))]);ids.extend([m,m])
def finish(origin=(0,0,0)):
 o=V(origin)
 def to(v):return (v[0],-v[2],v[1])
 mesh=bpy.data.meshes.new(name)
 mesh.from_pydata([to(V(v)-o) for v in verts],[],faces)
 materials=list(dict.fromkeys(ids))
 for m in materials:mesh.materials.append(m)
 for p,m in zip(mesh.polygons,ids):p.material_index=materials.index(m)
 bm=bmesh.new();bm.from_mesh(mesh)
 bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
 for f in bm.faces:f.smooth=True
 uv=bm.loops.layers.uv.new("Craft")
 for e in bm.edges:e.smooth=e.is_manifold and e.calc_face_angle()<.77
 for f in bm.faces:
  axis=max(range(3),key=lambda j:abs(f.normal[j]))
  for l in f.loops:
   v=l.vert.co;l[uv].uv=(v[(axis+1)%3]*2.8,v[(axis+2)%3]*2.8)
 bm.to_mesh(mesh);bm.free();mesh.update()
 ob=bpy.data.objects.new(name,mesh)
 bpy.context.collection.objects.link(ob)
 ob.location=to(o)
 return ob
def sweep(a,b,profile,m,n=16,squash=1.):
 a,b=V(a),V(b);d=(b-a).normalized()
 x=d.orthogonal().normalized();z=d.cross(x).normalized()
 patch([[a.lerp(b,p)+r*(x*cos(t*tau/n)+z*sin(t*tau/n)*squash) for t in range(n)] for p,r in profile],m)
def rod(a,b,r,m,n=12,end=None):
 e=r if end==None else end
 sweep(a,b,[(0,r), (1,e)],m,n)
def band(a,b,r,m,n=28):
 sweep(a,b,[(0,r*.94),(.13,r),(.87,r),(1,r*.94)],m,n)
def oval(p,r,m,n=16,rot=0):
 c=V(p);w,h,d=r
 patch([[c+Matrix.Rotation(rot,3,'Z')@V((w*cos(i*tau/n)*cos(t),h*sin(t),d*sin(i*tau/n)*cos(t))) for i in range(n)] for t in [pi*((k+.03)/(n//2+.06)-.5) for k in range(n//2+1)]],m)
def block(p,size,m,bevel=.004,rot=0):
 c=V(p);x,y,z=[v*.5 for v in size];r=min(x*.7,y*.7,z*.7,bevel)
 loops=[]
 for t,s in [(-z,r*.6),(-z+r,0),(z-r,0),(z,r*.6)]:
  w=x-s;h=y-s;d=r*.85
  loops.append([c+Matrix.Rotation(rot,3,'Z')@V((a,b,t)) for a,b in [(-w+d,-h),(w-d,-h),(w,-h+d),(w,h-d),(w-d,h),(-w+d,h),(-w,h-d),(-w,-h+d)]])
 patch(loops,m)
def curve(points,r,m,n=7):
 pts=list(map(V,points));loops=[]
 x=(pts[1]-pts[0]).orthogonal().normalized()
 for k,p in enumerate(pts):
  d=(pts[min(k+1,len(pts)-1)]-pts[max(0,k-1)]).normalized()
  z=d.cross(x).normalized();x=z.cross(d)
  loops.append([p+r*(cos(i*tau/n)*x+sin(i*tau/n)*z) for i in range(n)])
 patch(loops,m)
def export(n):
 path=str(models/(n+'.glb'))
 bpy.ops.export_scene.gltf(filepath=path,export_format='GLB',export_animations=False,export_yup=True,export_cameras=False,export_lights=False)
 bpy.ops.wm.save_as_mainfile(filepath=str(out/'Blender'/(n+'.blend')))
 bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete()
(out/'Blender').mkdir(exist_ok=True)
