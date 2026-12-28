from pathlib import Path
p=Path('main.gd')
s=p.read_text(encoding="utf-8-sig")
s=s.replace('weapon=art.model("gun','weapon=art.model("display').replace('Vector3.ONE*1.43','Vector3.ONE*1.31')
s=s.replace('gun.hide()', 'gun.scale=Vector3.ONE*.28\n\tgun.hide()')
s=s.replace('gun.position=Vector3(', 'gun.position=.28*Vector3(')
s=s.replace('sign(lane-cam.position.x)*2.65','(1 if lane>=cam.position.x else -1)*(1.96 if abs(lane)<2 else 3.17)')
s=s.replace('if mode=="select":\n\t\treset()', 'if mode=="select":\n\t\treset()\n\t\tcooldown[3]=.16')
s=s.replace('if ticks==79:fire()', '''if ticks==79:fire()
	if ticks==91:
		for key in [KEY_SHIFT,KEY_SPACE,KEY_E,KEY_R]:
			var e=InputEventKey.new()
			e.physical_keycode=key
			e.keycode=key
			e.pressed=true
			_input(e)
		print("Dash ",dash," shield ",shield," jump ",vy," reload ",reload_time)
	if ticks==118:
		pause()
		play()''')
s=s.replace('a.node.visible=fade>.26','a.node.visible=fade>.26')
s=s.replace('if kind>=2 and target','if kind>=2 and target')
s=s.replace('var area=Rect2(p.x-width/2-3,p.y-22,width+6,32)','''var area=Rect2(p.x-width/2-3,p.y-22,width+6,32)
			if kind>=2 and taken.any(func(r):return area.intersects(r)):
				p.y-=36
				area.position.y-=36''')
s=s.replace('mat.disable_fog=true','mat.disable_fog=true')
s=s.replace('var gun\n','var gun\nvar muzzle=OmniLight3D.new()\n')
s=s.replace('cam.near=.025','''cam.near=.025
	cam.add_child(muzzle)
	muzzle.position=Vector3(.09,-.05,-.35)
	muzzle.light_color=Color("ffb060")
	muzzle.omni_range=1.6
	muzzle.light_energy=0''')
s=s.replace('recoil*=exp(-dt*17)','recoil*=exp(-dt*17)\n\tmuzzle.light_energy=.45*recoil*recoil')
s=s.replace('recoil=0\n','recoil=0\n\tmuzzle.light_energy=0\n')
s=s.replace('sfx([170,270,95]', 'muzzle.light_energy=.58\n\tsfx([170,270,95]')
s=s.replace('if ticks==121:', 'if ticks==121:')
p.write_text(s,encoding="utf8")
