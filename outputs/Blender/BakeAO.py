import sys
if len(sys.argv)!=3:
 raise SystemExit("Usage: python BakeAO.py source.glb destination.glb")
from pathlib import Path
src,dst=map(Path,sys.argv[1:])
if src.resolve()==dst.resolve():raise SystemExit("Choose a separate output file.")
sys.path.insert(0,str(Path(__file__).resolve().parents[2]/"work"/"raylibs"))
import numpy as np
from embreex.rtcore_scene import EmbreeScene
from embreex.mesh_construction import TriangleMesh
import json,struct
from pathlib import Path
for f in [src]:
 raw=f.read_bytes(); n=struct.unpack_from('<I',raw,12)[0]
 j=json.loads(raw[20:20+n]);data=raw[28+n:][:j['buffers'][0]['byteLength']]
 def arr(i):
  a=j['accessors'][i]; v=j['bufferViews'][a['bufferView']]
  return np.frombuffer(data,dtype={5126:'<f4',5123:'<u2',5125:'<u4',5121:'u1'}[a['componentType']],count=a['count']*(3 if a['type']=='VEC3' else 1),offset=v.get('byteOffset',0)+a.get('byteOffset',0)).reshape(-1,3)
 for mesh in j['meshes']:
  ps=mesh['primitives']
  vs=[];ns=[];fs=[];length=0
  for p in ps:
   v=arr(p['attributes']['POSITION'])
   fs.append(arr(p['indices']).astype(np.int32)+length)
   vs.append(v);ns.append(arr(p['attributes']['NORMAL']));length+=len(v)
  pos=np.vstack(vs);normal=np.vstack(ns);faces=np.vstack(fs)
  scene=EmbreeScene();shape=TriangleMesh(scene,pos,faces)
  radius=np.ptp(pos,axis=0).max()*.103
  orig=pos+normal*radius*.008
  count=64
  total=np.zeros(length);occ=np.zeros(length)
  for t in range(count):
   z=(t+.5)/count*2-1; a=2.39996323*t;r=(1-z*z)**.5
   vec=np.array([r*np.cos(a),z,r*np.sin(a)],dtype=np.float32)
   weight=np.sum(normal*vec,axis=1)
   ok=weight>.001
   ray=np.tile(vec,(ok.sum(),1))
   result=scene.run(orig[ok],ray,query='DISTANCE')
   occ[ok]+=weight[ok]*np.clip(1.-np.minimum(result,radius)/radius,0,1)
   total[ok]+=weight[ok]
  ao=np.clip(1.-occ/total,0,1)
  print(f.stem,length,ao.mean(),flush=True)
  start=0
  for p,v in zip(ps,vs):
   x=ao[start:start+len(v)];start+=len(v)
   rgba=np.stack([x,x,x,np.ones_like(x)],axis=1)
   blob=np.rint(rgba*255).astype('u1').tobytes()
   data+=bytes(-len(data)%4)
   p['attributes']['COLOR_0']=len(j['accessors'])
   j['accessors'].append(dict(bufferView=len(j['bufferViews']),componentType=5121,normalized=True,count=len(v),type='VEC4'))
   j['bufferViews'].append(dict(buffer=0,byteOffset=len(data),byteLength=len(blob),target=34962))
   data+=blob
 j['buffers'][0]['byteLength']=len(data)
 head=json.dumps(j,separators=(',',':')).encode();head+=b' '*(-len(head)%4)
 result=struct.pack('<4sIII4s',b'glTF',2,28+len(head)+len(data),len(head),b'JSON')+head+struct.pack('<I4s',len(data),b'BIN\x00')+data
 dst.write_bytes(result)

