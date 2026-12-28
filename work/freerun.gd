var jumps=1
var slide=0.
var slide_wait=0.
var slide_velocity=Vector3.ZERO
var low=0.
var cling=0.
var vault_time=0.
var vault_from=Vector3.ZERO
var vault_to=Vector3.ZERO
var spring=0.
var queued_slide=false
var air_dash=true
var can_climb=0.
var rush_fx=0.
var running_speed=0.
var bank_angle=0.
var aimed=0.
var takeoff=0.
var want_vault=0.

func reset_motion():
	slide=0.
	slide_wait=0.
	low=0.
	vault_time=0.
	queued_slide=false
	air_dash=true
	jumps=1
	spring=0.
	rush_fx=0.
	can_climb=0.
	running_speed=0.
	bank_angle=0.
	cam.rotation.z=0.
	want_vault=0.

func try_mantle(wish):
	if wish.length()<.1 or vault_time>0:return false
	var p=motor.position
	for b in cover:
		var top=2.105
		var h=top-p.y
		if h<.08 or h>2.16:continue
		var near=Vector3(clamp(p.x,b.x-1.39,b.x+1.39),p.y,clamp(p.z,b.z-1.9,b.z+1.9))
		var approach=p.direction_to(near)
		if approach.dot(wish)<.46 or p.distance_to(near)>1.11:continue
		vault_from=p
		vault_to=near+approach*.73
		vault_to.y=top+.025
		vault_time=.34
		cling=0.
		slide=0.
		jump_buffer=0.
		dash=0.
		vy=0.
		sfx(115,.16)
		return true
	return false

func _physics_process(dt):
	if mode!="play" or dead>0 or not is_processing():return
	var grounded=motor.is_on_floor()
	var wish=direction()
	var crouched=Input.is_physical_key_pressed(KEY_C)
	var ahead=-cam.basis.z
	ahead.y=0.
	ahead=ahead.normalized()
	if grounded:
		jumps=1
		air_dash=true
		grace=.112
	else:grace=maxf(0.,grace-dt)
	slide_wait=maxf(0.,slide_wait-dt)
	spring=maxf(0.,spring-dt)
	want_vault=maxf(0.,want_vault-dt)
	if (jump_buffer>0 or want_vault>0 or (Input.is_physical_key_pressed(KEY_SPACE) and not grounded)) and vault_time<=0:
		try_mantle(wish)
	last_foot=motor.position
	if vault_time>0:
		vault_time=maxf(0,vault_time-dt)
		var t=1.-vault_time/.34
		var p=vault_from.lerp(vault_to,smoothstep(.47,1.,t))
		p.y=lerpf(vault_from.y,vault_to.y,smoothstep(0.,.59,t))+.1*sin(t*PI)
		motor.move_and_collide(p-motor.position)
		current_foot=motor.position
		locomotion=wish*6.4
		if vault_time<=0:
			landing=.05
			want_vault=0.
			jumps=1
		return
	var speed=(9. if hero==1 else 7.65)*(1.2 if 6 in bag else 1.)*(1.-zoom*.32)
	var sliding=slide>0
	if (queued_slide or crouched) and grounded and slide_wait<=0 and locomotion.length()>4.2:
		slide=.69
		slide_wait=1.15
		slide_velocity=locomotion.normalized()*maxf(13.9,locomotion.length())
		sliding=true
		sfx(87,.35)
	queued_slide=false
	if sliding:
		slide=maxf(0,slide-dt)
		slide_velocity=slide_velocity.move_toward(wish*6.,dt*10.1)
		locomotion=slide_velocity
	elif grounded:
		var accel=43. if wish.length_squared()>.01 else 47.
		if locomotion.dot(wish)<0:accel=74.
		locomotion=locomotion.move_toward(wish*speed,accel*dt)
	elif wish.length_squared()>.1:
		var steering=wish*maxf(speed,locomotion.length())
		locomotion=locomotion.move_toward(steering,dt*24.)
	if jump_buffer>0:
		var wall=not grounded and motor.is_on_wall() and spring<=0
		if grace>0 or wall or jumps>0:
			if wall:
				locomotion+=motor.get_wall_normal()*8.
				spring=.36
			elif grace<=0:
				jumps-=1
				locomotion+=wish*1.52
				sfx(303,.14)
			vy=8.85 if sliding or wall else 8.3
			if sliding:locomotion+=wish*1.25
			jump_buffer=0
			grace=0
			slide=0.
			grounded=false
	jump_buffer=maxf(0.,jump_buffer-dt)
	low=move_toward(low,1. if slide>0 else 0.,dt*7.7)
	vy=maxf(-31.,vy-(21. if vy>0 else 26.)*dt)
	var move=locomotion
	if dash>0:
		var ratio=dash/.18
		move=dash_dir*(14.+32.*ratio)
		dash=maxf(0.,dash-dt)
		if not grounded:vy=maxf(vy,-1.7)
		if dash<=0:locomotion=dash_dir*10.3
	motor.velocity=move+Vector3.UP*vy
	motor.move_and_slide()
	current_foot=motor.position
	if motor.is_on_wall():
		var normal=motor.get_wall_normal()
		if locomotion.dot(normal)<0:locomotion=locomotion.slide(normal)
	if motor.is_on_ceiling():vy=minf(vy,0.)
	if motor.is_on_floor():
		if vy< -4.5:
			landing=minf(.113,absf(vy)*.007)
			sfx(78,.09)
		vy=0.
		var step_size=current_foot.distance_to(last_foot)
		walk+=step_size*1.49
		stride+=step_size
		if stride>1.92:
			stride=0.
			if dash<=0 and slide<=0:sfx(64,.055)
	running_speed=Vector2(motor.get_real_velocity().x,motor.get_real_velocity().z).length()
	visual_step=move_toward(visual_step,clampf(running_speed/7.6,0.,1.) if motor.is_on_floor() and slide<=0 else 0.,dt*8.)
	rush_fx=lerpf(rush_fx,clampf((running_speed-6.)*.53,0.,6.),1.-exp(-dt*12.))
	bank_angle=lerpf(bank_angle,clamp(-cam.basis.x.dot(locomotion)*.00265,-.036,.036)-.045*low,1.-exp(-dt*10.))

func track_camera(dt):
	if (practice or test) and cam.position.distance_to(current_foot+Vector3.UP*(1.55-low*.65))>.6:
		warp_camera()
	landing=lerpf(landing,0.,1.-exp(-dt*17.))
	var foot=last_foot.lerp(current_foot,Engine.get_physics_interpolation_fraction())
	cam.position=foot+Vector3.UP*(1.55-landing-low*.65+.015*sin(2*walk)*visual_step*(1.-zoom))
	cam.rotation.z=bank_angle*(1.-zoom)
	sway=sway.lerp(Vector2.ZERO,1-exp(-14*dt))

