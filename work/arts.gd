var spell_mode=""
var spell_life=0.
var spell_next=0.
var spell_spot=Vector3.ZERO
var spell_node
var echoes=0
var stored=0.
var priority=0.
var records=[]
var spell_origin=Vector3.ZERO
var flashes=[]
var feedback=0.

func reset_spells():
	spell_mode=""
	spell_life=0.
	priority=0.
	echoes=0
	stored=0.
	if is_instance_valid(spell_node):spell_node.queue_free()
	spell_node=null
	for w in records:
		if is_instance_valid(w[0]):w[0].queue_free()
	records.clear()
	feedback=0.

func aim_candidate(radius,angle=0.73):
	var best=null
	var score=-2.
	for a in units:
		if a.side>0 or a.hp<=0 or (a.kind>=2 and target(-1)!=a):continue
		var vec=pos(a)-cam.position
		var d=vec.length()
		if d>radius or not clear_path(cam.position,pos(a)):continue
		var facing=-cam.basis.z.dot(vec.normalized())
		var value=facing-d*.002+(0.04 if a.kind==1 else 0.)
		if facing>=angle and value>score:
			best=a
			score=value
	return best

func destination(radius):
	var a=aim_candidate(radius,.976)
	if a:return a.node.position+Vector3.UP*.15
	var d=-cam.basis.z
	var r=clampf((cam.position.y-.1)/maxf(.04,-d.y),2.,radius)
	var p=cam.position+d*r
	p.x=clamp(p.x,-10.,10.)
	p.z=clamp(p.z,-42.,42.)
	p.y=surface(p)+.15
	return p

func can_hit(a):
	return a.side<0 and a.hp>0 and (a.kind<2 or target(-1)==a)

func power(index):
	if mode!="play" or dead>0:return
	var origin=cam.position-cam.basis.z*.66-Vector3.UP*.15
	if index==3:
		if spell_mode=="nova":
			detonate()
			return
		if spell_mode=="blink":
			if echoes<=0 or spell_next>0:return
			echoes-=1
			spell_next=.48
			dash_dir=-cam.basis.z
			dash_dir.y=0.
			dash_dir=dash_dir.normalized()
			dash=.18
			vy=maxf(vy,1.3)
			shield=maxf(shield,.46)
			shock(origin,origin+dash_dir*5.,COLORS[1])
			for b in units:
				if not can_hit(b):continue
				var offset=pos(b)-cam.position
				if offset.dot(dash_dir)>0 and offset.dot(dash_dir)<9 and offset.cross(dash_dir).length()<3.35:
					shock(origin,pos(b),COLORS[1])
					damage(b,(160 if b.brand>0 else 84)*amp(),true)
					b.brand=3.
			sfx(533,.21)
			return
		if spell_mode=="verdict":
			if spell_next<=0:verdict()
			return
		if charge<100:
			message("DEAL DAMAGE TO CHARGE YOUR ULTIMATE")
			return
		charge=32. if variant[2] else 0.
		spell_next=0.
		if hero==0:
			spell_mode="nova"
			spell_life=4.5
			spell_spot=destination(18)
			spell_node=hoop(spell_spot,GOLD)
			spell_node.scale=Vector3.ONE*6.
			stored=0.
		elif hero==1:
			spell_mode="blink"
			spell_life=11. if skills[2] else 7.
			boost=spell_life
			echoes=3
		else:
			spell_mode="verdict"
			spell_life=8.
			echoes=3
			spell_node=hoop(destination(32),GOLD)
			spell_node.scale=Vector3.ONE*4.6
		sfx(880,.54)
		return
	if cooldown[index]>0:return
	if index==2:
		cooldown[2]=9. if 9 in bag else 12.
		if variant[1]:cooldown[0]=0.
		if hero==0:
			shield=7. if skills[1] else 5.
			priority=shield
			hp=min(maximum,hp+35)
			message("IRON SKIN   /   BLOCK HITS TO EMPOWER Q")
		elif hero==1:
			shield=1.5
			var heal=35.
			for a in units:
				if not can_hit(a) or a.kind>=2 or pos(a).distance_to(cam.position)>16 or not clear_path(cam.position,pos(a)):continue
				shock(pos(a),origin,COLORS[1])
				heal+=28 if not skills[1] else 73
				if a.brand>0:
					heal+=36
					cooldown[0]=maxf(0.,cooldown[0]-1.5)
					a.brand=0.
					damage(a,76.*amp(),true)
				damage(a,(80 if skills[1] else 35)*amp(),true)
			hp=min(maximum,hp+heal)
			message("SIPHON   /   +%d HP"%heal)
		else:
			shield=2.
			var anchor=cam.position
			anchor.y=surface(anchor)+.155
			var zone=hoop(anchor,BLUE)
			zone.scale=Vector3.ONE*6.5
			records.append([zone,6.,0.,1])
			hp=min(maximum,hp+(150 if skills[1] else 60))
			message("SANCTUARY   /   REGEN + QUICK RELOAD")
		pulse(cam.position-Vector3.UP*1.3,5.,BLUE)
		sfx(642,.42)
		return
	var radius=[13.,17.,21.][hero]+(6 if variant[0] else 0)
	var first=aim_candidate(radius,.34 if not hero else .76)
	if first==null:
		message("AIM AT AN ENEMY")
		return
	cooldown[1]=5.25 if 9 in bag else 7.
	if hero==0:
		var factor=1.+clampf((cam.position.y-1.6)*.19,0.,.68)
		var force=((180. if skills[0] else 115.)+minf(125.,priority*3.))*factor
		priority=0
		for a in units:
			if not can_hit(a) or pos(a).distance_to(cam.position)>radius or not clear_path(cam.position,pos(a)):continue
			if cam.position.direction_to(pos(a)).dot(-cam.basis.z)<.32:continue
			if a.kind<2:surge(a)
			a.brand=4.
			hit_flare(pos(a),0)
			damage(a,force*amp(),true)
		pulse(cam.position-Vector3.UP*1.28,radius,GOLD)
		message("RUPTURE   /   +35% BULLET DAMAGE")
	elif hero==1:
		var prev=origin
		var chain=[]
		for jump in 6:
			if first==null:break
			var here=pos(first)
			shock(prev,here,COLORS[1])
			chain.append(first)
			first.brand=5.
			hit_flare(here,1)
			damage(first,(145 if skills[0] else 90)*amp(),true)
			prev=here
			first=null
			var reach=9.
			for a in units:
				if not can_hit(a) or chain.has(a):continue
				var gap=pos(a).distance_to(prev)
				if gap<reach and clear_path(prev,pos(a)):
					first=a
					reach=gap
		message("CHAIN ×%d   /   E TO DRAIN MARKS"%chain.size())
	else:
		var anchor=first.node.position
		for a in units:
			if not can_hit(a) or a.node.position.distance_to(anchor)>5.5:continue
			a.brand=6.
			if a.kind<2:a.stun=2.65 if skills[0] else 1.65
			beam(pos(a)+Vector3.UP*12,pos(a),GOLD,.115)
			damage(a,82.*amp(),true)
		pulse(anchor+Vector3.UP*.08,5.5,GOLD)
		message("MARKED   /   HEADSHOTS EXTEND THE SEAL")
	sfx(482,.35)

func amp():return 1.4 if 8 in bag else 1.

func hit_flare(p,h):
	if practice:return
	for i in 7:
		var d=Vector3(cos(i*TAU/7),.58,sin(i*TAU/7))
		beam(p+d*.1,p+d*.78,COLORS[h],.035)

func detonate():
	var power_scale=clampf(stored/390.,0.,1.)
	var damage_out=(265.+power_scale*265.+(150 if skills[2] else 0))*amp()
	for j in 4:
		pulse(spell_spot+Vector3.UP*(.1+.18*j),6.+power_scale*2,GOLD if j%2 else RED,.34+j*.06)
	beam(spell_spot,spell_spot+Vector3.UP*16,GOLD,1.2)
	var count=0
	for a in units:
		if not can_hit(a) or a.node.position.distance_to(spell_spot)>6.+power_scale*2:continue
		count+=1
		hit_flare(pos(a),0)
		if a.kind<2:a.stun=1.3
		damage(a,damage_out,true)
	if not count:charge=100.
	message("SUNBURST    /    %d TARGETS"%count)
	sfx(99,.47)
	end_ult()

func verdict():
	if echoes<=0:return
	var p=destination(32.)
	var ring=hoop(p,RED)
	ring.scale=Vector3.ONE*4.6
	records.append([ring,.41,0.,0])
	echoes-=1
	spell_next=.66
	sfx(708,.24)
	if echoes<=0:end_ult()

func end_ult():
	if is_instance_valid(spell_node):spell_node.queue_free()
	spell_node=null
	spell_mode=""
	spell_life=0.
	boost=0.

func skill_tick(dt):
	for a in units:a.brand=maxf(0.,a.brand-dt)
	feedback=maxf(0.,feedback-dt)
	if dead>0 and spell_mode!="":end_ult()
	if spell_mode!="":
		spell_life-=dt
		spell_next=maxf(0.,spell_next-dt)
		if spell_mode=="nova":
			for a in units:
				if can_hit(a) and a.kind<2 and a.node.position.distance_to(spell_spot)<7:
					var v=spell_spot-a.node.position
					v.y=0.
					a.node.position+=v.normalized()*dt*2.35
					a.node.position.x=clamp(a.node.position.x,-3.22,3.22)
			spell_node.scale=Vector3.ONE*(6.+clampf(stored/195.,0.,2.))
			if spell_life<=0:detonate()
		elif spell_mode=="verdict":
			spell_node.position=destination(32.)
			if spell_life<=0:
				if echoes==3:charge=100.
				end_ult()
		elif spell_life<=0:end_ult()
	for r in records.duplicate():
		r[1]-=dt
		var anchor=r[0].position
		if r[3]==1:
			r[2]-=dt
			if r[2]<=0:
				r[2]=.5
				pulse(anchor,6.45,BLUE,.44)
				if dead<=0 and anchor.distance_to(cam.position)<6.6:
					hp=min(maximum,hp+9)
					if reload_time>0:reload_time=maxf(.01,reload_time-.32)
				for b in units:
					if b.side>0 and b.hp>0 and b.kind==0 and pos(b).distance_to(anchor)<6.6:b.hp=min(b.max,b.hp+14)
		elif r[1]<=0:
			beam(anchor+Vector3.UP*20,anchor,GOLD,.86)
			pulse(anchor,4.6,GOLD)
			sfx(99,.28)
			for a in units:
				if can_hit(a) and a.node.position.distance_to(anchor)<4.6:
					var amount=132.+(58 if skills[2] else 0)
					if a.brand>0:amount*=1.8
					if a.kind<2 and a.hp<a.max*.24:amount=a.hp+300
					hit_flare(pos(a),2)
					damage(a,amount*amp(),true)
		if r[1]<=0:
			r[0].queue_free()
			records.erase(r)

func skill_ui():
	if spell_mode!="" and dead<=0:
		var text=""
		match spell_mode:
			"nova":text="F   DETONATE    /    %d%% HEAT"%mini(100,int(stored/3.9))
			"blink":text="F   PHASE DASH     ×%d"%echoes
			"verdict":text="F   CALL STRIKE     ×%d"%echoes
		rect(457,495,366,33,INK)
		label(text+"   ·   %.1f s"%spell_life,457,517,15,COLORS[hero],366)
		rect(457,527,366*maxf(0.,spell_life)/[4.5,11. if skills[2] else 7.,8.][hero],3,COLORS[hero])
	if priority>0 and not hero:label("Q   +%d"%mini(125,int(priority*3)),489,602,14,GOLD,120)

