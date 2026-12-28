var pickups=[]
var warnings=[]
var blast_timer=4.
var variant=[false,false,false]
var progress=ConfigFile.new()
var practice=false
var level_setting=1
const WAVE_NAMES=["RIFLEMEN","BULWARK","MARKSMAN","RAIDERS"]

func surface(p):
	return 2.49*clampf((19.5-abs(p.z))/6.,0.,1.) if abs(p.x)>7.32 else 0.

func setup_lane():
	tailor.district(self)
	for sign_x in [-1,1]:
		var orb=detail(self,Vector3(sign_x*8.95,3.54,0),Vector3(.51,.51,.51),BLUE if sign_x==1 else GOLD,PI*.25,0,true)
		var loop=hoop(orb.position,BLUE if sign_x==1 else GOLD)
		loop.rotation.x=PI/2
		loop.scale=Vector3.ONE*.61
		pickups.append([orb,loop])

func hoop(p,c):
	var node=MeshInstance3D.new()
	node.mesh=TorusMesh.new()
	node.mesh.outer_radius=1.
	node.mesh.inner_radius=.965
	node.mesh.rings=64
	node.mesh.ring_segments=5
	var m=StandardMaterial3D.new()
	m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color=c
	node.material_override=m
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
	node.position=p
	return node

func pulse(p,r,c,duration=.38):
	if practice:return
	var effect=hoop(p,c)
	effect.scale=Vector3.ONE*.13
	var tween=effect.create_tween()
	tween.tween_property(effect,"scale",Vector3.ONE*r,duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_callback(effect.queue_free)

func escort(a):
	for b in units:
		if b.side>0 and b.hp>0 and b.kind==0 and pos(b).distance_to(pos(a))<19:return b
	return null

func surge(a):
	var push=cam.position.direction_to(a.node.position)
	push.y=0
	push=push.normalized()*.14
	for j in 17:
		var p=a.node.position+push
		if abs(p.x)<3.42 and abs(p.z)<40:a.node.position=p
	a.stun=.62

func shock(a,b,c):
	var previous=a
	for i in 8:
		var next=a.lerp(b,(i+1)/8.)
		if i<7:next+=Vector3(randf_range(-.24,.24),randf_range(-.24,.24),randf_range(-.24,.24))
		beam(previous,next,c,.044)
		previous=next

func lane_tick(dt):
	melee=maxf(0,melee-dt)
	for i in 2:
		flags[i]=maxf(0,flags[i]-dt)
		var crystal=pickups[i][0]
		var halo=pickups[i][1]
		crystal.visible=flags[i]<=0
		halo.visible=crystal.visible
		crystal.rotation.y=elapsed*1.6
		crystal.position.y=3.59+sin(elapsed*3.)*.085
		halo.position=crystal.position
		halo.rotation.y=elapsed
		if dead<=0 and crystal.visible and crystal.position.distance_to(cam.position)<1.56:
			flags[i]=33.
			pulse(crystal.position,4.,GOLD)
			sfx(824,.3)
			if not i:
				money+=285
				message("WEST BANK    /    +285 CROWNS")
			else:
				hp=min(maximum,hp+135)
				charge=min(100,charge+35)
				message("EAST BANK    /    +135 HP    +35% CHARGE")
	blast_timer-=dt
	if blast_timer<0 and dead<=0:
		for a in units:
			if a.kind!=1 or a.side>0 or a.hp<=0 or a.stun>0 or pos(a).distance_to(cam.position)>21:continue
			var p=cam.position
			p.y=surface(p)+.159
			var edge=hoop(p,RED)
			edge.scale=Vector3.ONE*2.85
			warnings.append([edge,hoop(p,GOLD),1.42])
			blast_timer=7.6
			sfx(616,.37)
			break
	for w in warnings.duplicate():
		w[2]-=dt
		w[1].scale=Vector3.ONE*max(.015,w[2]*2.)
		if w[2]>0:continue
		var point=w[0].position
		pulse(point,3.4,RED,.28)
		beam(point,point+Vector3.UP*18,RED,.63)
		if Vector2(point.x-cam.position.x,point.z-cam.position.z).length()<2.85 and dead<=0:damage(player,88.)
		for node in [w[0],w[1]]:node.queue_free()
		warnings.erase(w)

func lane_ui():
	rect(1048,20,206,62,INK)
	label("NEXT   /   "+WAVE_NAMES[wave%4],1048,43,13,GOLD,206)
	rect(1060,57,180,4,Color("483a42"))
	rect(1060,57,180*clamp((elapsed-(wave-1)*10)/10.,0.,1.),4,BLUE)
	label("WAVE  %02d    ·    %d s"%[wave,ceili(10*wave-elapsed)],1048,76,12,CREAM,206)
	var objective=target(-1)
	if objective:
		var ally=escort(objective)
		var range_m=pos(objective).distance_to(cam.position)
		var status="ARMORED" if not ally else "EXPOSED"
		rect(502,70,276,24,INK)
		label(status+"    /    "+("IN RANGE" if range_m<=18 else "ADVANCE %d m"%ceili(range_m-18)),502,87,13,BLUE if ally else GOLD,276)
	if not warnings.is_empty():
		var marker=warnings[0]
		var delta=marker[0].position-cam.position
		var safe=Vector2(delta.x,delta.z).length()>=2.85
		var col=BLUE if safe else RED
		rect(510,450,260,37,INK)
		label(("CLEAR" if safe else "DASH OUT")+"    /    %.1f s"%max(0.,marker[2]),510,475,18,col,260)
		rect(510,486,260*marker[2]/1.42,3,col)
	for i in 2:
		var spot=pickups[i][0].position
		if cam.is_position_behind(spot) or cam.position.distance_to(spot)>24:continue
		var pt=cam.unproject_position(spot+Vector3.UP*.95)
		if pt.x<65 or pt.x>1215 or pt.y<140 or pt.y>510:continue
		rect(pt.x-62,pt.y-17,124,23,INK)
		label((["BANK +285","RESTORE"][i] if flags[i]<=0 else "%ds"%ceili(flags[i])),pt.x-62,pt.y,13,GOLD if not i else BLUE,124)
	if elapsed<6 and notice<=0:label("B    SHOP      /      V    MELEE      /      SIDE RAMPS    PICKUPS",295,151,15,CREAM,690)
	for i in 4:rect(115+58*i,680,54,3,BLUE if points>i else Color("52445b"))
	if melee>0:label("MELEE  %.1f"%melee,540,470,14,CREAM,200)
	if rank>=8:rect(115,680,231,3,GOLD)
	if level_setting==2:label("NIGHTMARE",1050,107,13,RED,200)

func punch():
	if melee>0:return
	melee=1.1
	sfx(134,.17)
	recoil=1.9
	for a in units:
		if a.side<0 and a.kind<2 and a.hp>0 and pos(a).distance_to(cam.position)<3.65 and cam.position.direction_to(pos(a)).dot(-cam.basis.z)>.4:
			surge(a)
			damage(a,110,true)
			pulse(pos(a),1.55,GOLD,.14)

func archive(win):
	if test or practice:return
	var key=kit[0]+str(level_setting)
	var old=progress.get_value(key,"best",0)
	if win:
		progress.set_value(key,"wins",progress.get_value(key,"wins",0)+1)
		if not old or old>elapsed:progress.set_value(key,"best",ceili(elapsed))
	progress.save("user://records.cfg")

