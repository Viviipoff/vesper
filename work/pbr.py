import subprocess as sp,json,concurrent.futures as cf,hashlib
from pathlib import Path
out=Path('../outputs/VesperGodot/surfaces')
out.mkdir(exist_ok=True)
credits=[]
def get(url):return sp.check_output(['curl.exe','--retry','2','--max-time','90','-fsSL',url])
def fetch(k):
 a=json.loads(get('https://api.polyhaven.com/files/'+k))
 for t in ['Diffuse','nor_gl','Rough']:
  v=a[t]['1k']['jpg']
  data=get(v['url'])
  assert hashlib.md5(data).hexdigest()==v['md5']
  (out/(k+'_'+t+'.jpg')).write_bytes(data)
 print(k,flush=True)
d=json.load(open('assets.json',encoding='utf8'))
names=['cobblestone_floor_03','brick_wall_001','brown_leather','metal_plate_02','worn_asphalt']
for n in names:credits.append(n+' / '+', '.join(d[n]['authors'])+' / https://polyhaven.com/a/'+n)
(out/'Credits.txt').write_text('Textures from Poly Haven, CC0 1.0 — https://polyhaven.com/license\n'+'\n'.join(credits),encoding='utf8')
with cf.ThreadPoolExecutor(5) as pool:list(pool.map(fetch,names))
