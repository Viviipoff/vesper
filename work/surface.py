from pathlib import Path
import wave,glob,struct,math,json
out=Path('../outputs/VesperGodot')
base=Path('v20')
data=json.loads((base/'art.json').read_text())
data['models']['street']=[node for i,node in enumerate(data['models']['street']) if i<4921 or i>5250]
(out/'art.json').write_text(json.dumps(data,separators=(',',':')))
path=out/'atelier.gd'
s=(base/'atelier.gd').read_text(encoding="utf-8-sig")
i=s.index('		for z in [-29,-13,0,13,29]:')
j=s.index('	finish("district")',i)
s=s[:i]+s[j:]
path.write_text(s,encoding="utf8")
w=wave.open(glob.glob('music-8s-*.wav')[0],'rb')
for name,start,end,speed,volume in [('slide',0,.86,.92,.79),('arc',1.98,2.14,1,.48),('rifle',3.971,4.96,1,.98),('shot',3.971,4.27,1.26,.84)]:
 w.setpos(int(start*48000))
 vals=[(x+y)*.5 for x,y in struct.iter_unpack('<hh',w.readframes(int((end-start)*48000)))]
 i=next((i for i,v in enumerate(vals) if abs(v)>350),0)
 vals=vals[max(0,i-120):]
 gain=volume*30000/max(map(abs,vals))
 frames=b''.join(struct.pack('<h',int(gain*v*min(1,(len(vals)-i)/min(len(vals)*.44,3200)))) for i,v in enumerate(vals))
 with wave.open(str(out/(name+'.wav')),'wb') as f:
  f.setparams((1,2,int(48000*speed),0,'NONE',''));f.writeframes(frames)

