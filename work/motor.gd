var motor=CharacterBody3D.new()
var trigger=false
var pending_shot=0.
var jump_buffer=0.
var grace=0.
var locomotion=Vector3.ZERO
var landing=0.
var carry=0.
var objective_bodies=[]
var last_foot=Vector3.ZERO
var current_foot=Vector3.ZERO
var stride=0.
var visual_step=0.
var sway=Vector2.ZERO

func solid(p,size,angle=0.):
	var block=StaticBody3D.new()
	var shape=CollisionShape3D.new()
	shape.shape=BoxShape3D.new()
	shape.shape.size=size
	block.position=p
	block.rotation.x=angle
	block.add_child(shape)
	add_child(block)
	return block

func build_collision():
	var capsule=CollisionShape3D.new()
	capsule.shape=CapsuleShape3D.new()
	capsule.shape.radius=.34
	capsule.shape.height=1.79
	capsule.position.y=.895
	motor.add_child(capsule)
	motor.floor_snap_length=.29
	motor.floor_max_angle=deg_to_rad(46.)
	motor.floor_constant_speed=true
	motor.max_slides=6
	add_child(motor)
	solid(Vector3(0,-.5,0),Vector3(26,1,100))
	for location in cover:solid(location,Vector3(2.78,2.1,3.8))
	for k in [-1,1]:
		solid(Vector3(k*11,5,0),Vector3(.88,11,100))
		solid(Vector3(0,5,k*43),Vector3(26,11,1.4))
		solid(Vector3(k*8.92,1.245,0),Vector3(3.21,2.49,27))
		for j in [-1,1]:
			var angle=j*atan(2.49/6.)
			solid(Vector3(k*8.92,1.245,j*16.5)-Vector3.UP.rotated(Vector3.RIGHT,angle)*.18,Vector3(3.21,.36,6.496),angle)
		for z in range(-40,41,8):
			solid(Vector3(k*6.86,1.87,z),Vector3(.17,3.74,.17))
		for z in [23,38]:
			var block=solid(Vector3(0,2.4,k*z),Vector3(3.55,4.8,3.55))
			objective_bodies.append([block,k,2 if z==23 else 3])

func warp_camera():
	motor.position=cam.position-Vector3.UP*1.55
	motor.velocity=Vector3.ZERO
	last_foot=motor.position
	current_foot=motor.position
	locomotion=Vector3.ZERO
	jump_buffer=0.
	grace=.09
	landing=0.
	carry=0.
	dash=0.
	visual_step=0.
	sway=Vector2.ZERO
	trigger=false
	pending_shot=0.

func _physics_process(dt):
	if mode!="play" or dead>0:return
	var grounded=motor.is_on_floor()
	grace=.095 if grounded else maxf(0.,grace-dt)
	var wish=direction()
	var max_speed=(7.85 if hero==1 else 6.6)*(1.2 if 6 in bag else 1.)*(1.-zoom*.32)
	var accel=(52. if wish.length_squared()>.01 else 68.) if grounded else 16.
	locomotion=locomotion.move_toward(wish*max_speed,accel*dt)
	if jump_buffer>0 and grace>0:
		vy=7.65
		jump_buffer=0
		grace=0
		grounded=false
	jump_buffer=maxf(0,jump_buffer-dt)
	vy=maxf(-29.,vy-22.8*dt)
	var move=locomotion
	if dash>0:
		var ratio=dash/.18
		move=dash_dir*(13.+34.*ratio)
		dash=maxf(0,dash-dt)
	motor.velocity=move+Vector3.UP*vy
	last_foot=motor.position
	motor.move_and_slide()
	current_foot=motor.position
	if motor.is_on_ceiling():vy=minf(vy,0.)
	if motor.is_on_floor():
		if vy< -4.5:
			landing=minf(.074,absf(vy)*.006)
			sfx(78,.09)
		vy=0.
		var step_size=current_foot.distance_to(last_foot)
		walk+=step_size*1.65
		stride+=step_size
		if stride>2.1:
			stride=0.
			if dash<=0:sfx(64,.055)
	visual_step=move_toward(visual_step,clampf(motor.get_real_velocity().length()/6.6,0.,1.) if motor.is_on_floor() else 0.,dt*8.)

func track_camera(dt):
	if (practice or test) and cam.position.distance_to(current_foot+Vector3.UP*1.55)>.55:
		warp_camera()
	landing=move_toward(landing,0.,dt*.55)
	var foot=last_foot.lerp(current_foot,Engine.get_physics_interpolation_fraction())
	cam.position=foot+Vector3.UP*(1.55-landing)
	sway=sway.lerp(Vector2.ZERO,1-exp(-14*dt))

func stop_shooting():
	trigger=false
	pending_shot=0.
	click_lock=false

func attempt_shot(dt):
	pending_shot=maxf(0.,pending_shot-dt)
	if not click_lock and (trigger or pending_shot>0) and cooldown[3]<=0 and reload_time<=0 and dead<=0:
		pending_shot=0.
		fire()

