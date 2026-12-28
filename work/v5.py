from pathlib import Path
out=Path('../outputs/VesperGodot')
s=Path("version40.gd").read_text('utf8')
def rep(a,b):
 global s
 assert a in s,a
 s=s.replace(a,b)
rep('Crossroads 4.0','Nocturne 5.0')
rep('C R O S S R O A D S    4 . 0','N O C T U R N E    5 . 0')
rep('	street_atmosphere()','	street_atmosphere()\n	arcades()')
rep('if kind:node.scale=Vector3.ONE*1.35','''if kind:node.scale=Vector3.ONE*1.35
		if ward<0:node.scale=Vector3(1.16,1.4,1.18)
		if ward>0:node.scale=Vector3(1.57,1.32,1.47)''')
rep('var w=[.375,.54,1.62,1.83][a.kind]','var w=[.375,.54,1.62,1.83][a.kind]\n		if a.ward>0:w=.717')
rep('if p.y<168:p.y=168','if p.y<168:p.y=168 if d>4.5 else 106')
rep('var breath=sin(elapsed*2.7+t*.2)','''var breath=sin(elapsed*2.7+t*.2)
	var porcelain=a.ward<0
	var brute=a.ward>0
	if porcelain:w*=.62
	if brute:w*=.86''')
rep('(.081 if i else -.081)','(.081 if i else -.081)*(.31 if porcelain else (1.43 if brute else .95))')
rep('rig.position.y=.011*breath','''if porcelain:
		rig.set_bone_pose_rotation(a.bones.Cape,Quaternion(Vector3.UP,.14*sin(elapsed*2.1))*Quaternion(Vector3.RIGHT,.15+.17*w+breath*.076))
	if brute:
		rig.set_bone_pose_rotation(a.bones.Aim,Quaternion(Vector3.RIGHT,.129-a.action*.287)*Quaternion(Vector3.UP,-.12))
	rig.position.y=(.074+.059*breath if porcelain else .011*breath)''')
rep('m.roughness=maxf(.46,m.roughness)','''m.roughness=maxf(.56,m.roughness)
					m.metallic*=.83''')
rep('				if not m:continue','''				if not m:continue
				if id in ["Oracle","Hex","Kiln","Watch","Lancer"]:
					m.rim_enabled=true
					m.rim=.24
					m.rim_tint=.43
					if "silk" in m.resource_name or "Uniform" in m.resource_name:
						m.normal_enabled=true
						m.normal_texture=art.maps("brown_leather")[1]
						m.normal_scale=.45
						m.roughness=.74
						m.uv1_scale=Vector3.ONE*1.3''')
s+="""
var atlas
var sign_library=[]
func arcade_piece(id,p,rot,far):
	var mesh=from_blender(id,self)
	mesh.rotation.y=rot
	mesh.position=p
	for part in mesh.find_children("*","MeshInstance3D",true,false):
		part.visibility_range_end=far
		part.visibility_range_end_margin=3.0
		part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mesh

func print_sheet(p,rot,idx,w,h):
	var plate_mesh=MeshInstance3D.new()
	var quad=QuadMesh.new()
	quad.size=Vector2(w,h)
	plate_mesh.mesh=quad
	plate_mesh.material_override=sign_library[idx]
	plate_mesh.position=p
	plate_mesh.rotation.y=rot
	plate_mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(plate_mesh)

func arcades():
	atlas=acquire("nocturne")
	for i in 6:
		var paper=StandardMaterial3D.new()
		paper.albedo_texture=atlas
		paper.uv1_scale=Vector3(.493,.327,1.)
		paper.uv1_offset=Vector3(.0035+.5*(i%2),.0032+floor(i*.5)/3.,0)
		paper.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		paper.emission_enabled=true
		paper.emission_texture=atlas
		paper.emission=Color("ffead5")
		paper.emission_energy_multiplier=.86 if i in [0,1,5] else .46
		paper.roughness=.73
		sign_library.append(paper)
	for k in [-1,1]:
		for street in 3:
			var face=-k if street!=1 else k
			var x=[10.52,19.5,34.49][street]*k
			var rot=face*PI/2.
			for j in range(-5,6):
				if j%3==0 and street!=2:continue
				var z=8.*j
				var code=posmod(j*7+k*3+street,5)
				var door=Vector3(x,1.622,z)
				arcade_piece("Pavilion",door,rot,32.)
				print_sheet(door+Vector3(face*.02,0,0),rot,5,2.38,2.97)
				for m in [-1,1]:
					var item=posmod(code+(2 if m==1 else 0),5)
					print_sheet(door+Vector3(face*.03,.01,2.453*m),rot,item,2.546,2.95)
				if code in [1,3]:
					arcade_piece("Scallop",door+Vector3.UP*2.942,rot,37.)
				if code in [0,2,4]:
					arcade_piece("Catwalk",door+Vector3.UP*4.29,rot,42.)
				if code in [2,3]:
					var clock=door+Vector3(face*.97,3.54,3.37)
					for side in [-1,1]:arcade_piece("Lantern",clock,PI if side<0 else 0.,36.)
					detail(self,clock+Vector3(-face*.53,1.07,0),Vector3(1.31,.064,.076),Color("322439"))
				if code in [0,4]:
					print_sheet(door+Vector3(face*.27,6.17,.23),rot,2 if code==4 else 4,5.51,3.63)
		for gate in [-24,0,24]:
			for side in [-1,1]:
				var p=Vector3(k*15.,2.15,gate+3.91*side)
				print_sheet(p,PI if side>0 else 0.,2+posmod(int(gate/24)+side+k,3),4.75,3.13)
				for j in [-1,1]:
					detail(self,p+Vector3.UP*1.59*j,Vector3(4.96,.104,.15),Color("a67248"))
					detail(self,p+Vector3.RIGHT*2.42*j,Vector3(.103,3.27,.15),Color("a67248"))
"""
(out/'main.gd').write_text(s,'utf8')
rep('art.model("unit%d_%d"%[side,kind],self)','from_blender("Belfry1" if side==1 else "Belfry0",self)')
rep('paper.emission=Color("ffead5")','paper.emission=Color.BLACK')
rep('paper.emission_energy_multiplier=.86 if i in [0,1,5] else .46','paper.emission_energy_multiplier=.64 if i in [0,1,5] else .26')
rep('var code=posmod(j*7+k*3+street,5)','var code=posmod(j*7+k*3+street,5)')
rep('				arcade_piece("Pavilion",door,rot,32.)','''				if code==3 or code==0:
					arcade_piece("Catwalk",door+Vector3.UP*4.29,rot,43.)
					if code==0:print_sheet(door+Vector3(face*.18,5.86,.23),rot,4,4.87,3.2)
					continue
				arcade_piece("Pavilion",door,rot,40.)''')
rep('if code in [1,3]:','if code in [1]:')
rep('if code in [0,2,4]:','if code in [2]:')
rep('if code in [0,4]:','if code in [4]:')
rep('if p.y<168:p.y=168 if d>4.5 else 106','if p.y<168:p.y=168 if d>4.5 else 135')
rep('var gallery=detail(self,p,Vector3(2.94,4.52,10.),Color("392a42"))','''var gallery=detail(self,p,Vector3(2.94,4.52,10.),Color("392a42"))
			for q in [-1,1]:
				var sx=p+Vector3(0,0,q*5.018)
				print_sheet(sx,0. if q>0 else PI,1 if k<0 else 4,2.52,2.44)
				for m in [-1,1]:
					detail(self,sx+Vector3(m*1.3,0,0),Vector3(.095,2.57,.14),Color("825531"))
					detail(self,sx+Vector3(0,1.26*m,0),Vector3(2.7,.1,.132),Color("825531"))
			for m in [-1,1]:
				detail(self,p+Vector3(0,2.31*m,0),Vector3(3.12,.15,10.22),Color("4e4143"))''')
rep('wall.albedo_color=Color("dfced6")','wall.albedo_color=Color("a9a0a9")')
rep('Vector3(2.,2.,1.),.86,.42','Vector3(3.4,2.4,1.),.86,.42')
rep('				detail(self,p+Vector3(-j*1.56,.51,z),Vector3(.015,1.84,.12),col,0,0,true)','''				for n in [-1,0,1]:
					detail(self,p+Vector3(-j*1.56,.51,z+.22*n),Vector3(.034,1.81-abs(n)*.45,.055),col,0,0,true)
				detail(self,p+Vector3(-j*1.61,.51,z),Vector3(.12,.401,.401),Color("90632f"),0,0,false).rotation.x=.785''')
(out/'main.gd').write_text(s,'utf8')
rep('var item=posmod(code+(2 if m==1 else 0),5)\n					print_sheet(door+Vector3(face*.03,.01,2.453*m),rot,item,2.546,2.95)','''var item=posmod(j*2+street+k+(1 if m>0 else 0),5)
					var display=door+Vector3(face*.03,.01,2.453*m)
					if (code==2 and m<0) or (code==4 and m>0):
						arcade_piece("Shutter",display,rot,32.)
					else:
						print_sheet(display,rot,item,2.546,2.95)''')
rep('print_sheet(sx,0. if q>0 else PI,1 if k<0 else 4,2.52,2.44)','''if j==q:arcade_piece("Shutter",sx,0. if q>0 else PI,32.).scale.y=.84
				else:print_sheet(sx,0. if q>0 else PI,0 if k<0 else 2,2.52,2.44)''')
rep('var shade_mat','var shade_mat\nvar boot_mat')
rep('shade_mat.albedo_texture=shadow_img','''shade_mat.albedo_texture=shadow_img
	shade_mat.render_priority=4
	boot_mat=shade_mat.duplicate()
	boot_mat.render_priority=6''')
rep('contact(node,1.9 if ward else 1.35,1.65 if ward else 1.06,.049)','''contact(node,2.07 if ward else 1.56,1.78 if ward else 1.25,.049)
		a.soles=[]
		if ward>=0:
			for foot in 2:
				var patch=contact(node,.59 if ward else .44,.74 if ward else .59,.013)
				patch.material_override=boot_mat
				a.soles.append(patch)''')
rep('		rig.set_bone_pose_rotation(a.bones["Shin"+b],Quaternion(Vector3.RIGHT,knee))','''		rig.set_bone_pose_rotation(a.bones["Shin"+b],Quaternion(Vector3.RIGHT,knee))
		if a.soles:
			var side=1. if i else -1.
			a.soles[i].position=Vector3((.227 if brute else .165)*side+.36*gait.x*w*cos(phase),.018,.034-.39*sin(upper)-.4*sin(knee+upper))
			a.soles[i].scale=Vector3.ONE*(1.-.41*w*maxf(0.,sin(phase)))''')
rep('var w=a.weight','var w=a.weight')
rep('var desired=Vector3(center+sin(elapsed*1.12)*2.65,0,-3.3+cos(elapsed*.92)*2.2)','''var desired=Vector3(center+sin(elapsed*1.12)*2.65,0,-3.3+cos(elapsed*.92)*2.2)
			if a.ward>0:desired=Vector3(center+sin(elapsed*.88)*2.55,0,-2.8+cos(elapsed*.91)*1.44)''')
rep('if ward>0:node.scale=Vector3(1.57,1.32,1.47)','if ward>0:node.scale=Vector3(1.61,1.35,1.47)')
rep('if kind:label(("HEX"', 'if kind:label(("HEX"')
rep('if p.y<168:p.y=168 if d>4.5 else 135','if p.y<168:p.y=168 if d>4.5 else (135 if notice<=0 else 163)')
rep('var tint=[Color("b7662a")','var tint=[Color("b7662a")')
rep('if id in ["Oracle","Hex","Kiln","Watch","Lancer"]:', '''if m.metallic>.4 and id in ["Oracle","Hex","Kiln","Watch","Lancer","CableCar","Dynamos","Rook","Wisp","Vicar"]:
					m.albedo_texture=art.maps("metal_plate_02")[0]
					m.albedo_color=m.albedo_color.lightened(.11)
				if id in ["Oracle","Hex","Kiln","Watch","Lancer"]:''')
rep('var sk=node.find_children','var sk=node.find_children')
(out/'main.gd').write_text(s,'utf8')
rep('if m.metallic>.4 and id in','if ("iron" in m.resource_name or "steel" in m.resource_name) and id in')
rep('m.albedo_color=m.albedo_color.lightened(.11)','m.albedo_color=m.albedo_color.lightened(.21)')
rep('if code==3 or code==0:', 'if code==3 or code==0:')
rep('var item=posmod(j*2+street+k+(1 if m>0 else 0),5)','var item=posmod(j*2+street+k+(1 if m>0 else 0),5)')
rep('else:print_sheet(sx,0. if q>0 else PI,0 if k<0 else 2,2.52,2.44)','else:print_sheet(sx,0. if q>0 else PI,3 if k<0 else 2,2.52,2.44)')
rep('arcade_piece("Pavilion",door,rot,40.)','arcade_piece("Pavilion",door,rot,37.)')
rep('rig.position.y=(.074+.059*breath','rig.position.y=(.095+.059*breath')
rep('if porcelain:w*=.62','if porcelain:w*=.31')
rep('var porcelain=a.ward<0','var porcelain=a.ward<0')
rep('if brute:\n		rig.set_bone_pose_rotation','''if porcelain:
		rig.set_bone_pose_rotation(a.bones.Aim,Quaternion(Vector3.UP,-.13-.038*breath)*Quaternion(Vector3.RIGHT,.12-a.action*.15))
	if brute:
		rig.set_bone_pose_rotation''')
rep('var mesh=from_blender(id,self)','var mesh=from_blender(id,self)')
(out/'main.gd').write_text(s,'utf8')
import json
d=json.loads(Path("version40.json").read_text())
d['models']['street']=[q for q in d['models']['street'] if not(abs(abs(q[2][12])-6.86)<.264 and q[1] in ['13','14','19'] and q[2][13]<5 and abs(q[2][10])<1. and any(abs(q[2][14]-(z+(2.97 if z in [-24,0,24] else 0)))<.009 for z in range(-40,41,8)))]
(out/'art.json').write_text(json.dumps(d,separators=(',',':')))
rep('var orb=detail(self,Vector3(sign_x*8.95,3.54,0),Vector3(.51,.51,.51),BLUE if sign_x==1 else GOLD,PI*.25,0,true)','''var orb=from_blender("Tithe" if sign_x<0 else "Chalice",self)
		orb.position=Vector3(sign_x*8.95,3.54,0)''')
rep('crystal.rotation.y=elapsed*1.6','crystal.rotation.y=.27*sin(elapsed*1.62)+(.54 if i==0 else -.54)')
rep('for street in 3:', '''for z in range(-40,41,8):
			arcade_piece("Argand",Vector3(k*6.86,0,z+(2.97 if z in [-24,0,24] else 0)),0.,54.)
		for street in 3:''')
rep('var txt="DEFEAT "', 'var txt="DEFEAT "')
rep('if code in [2]:','if code in [2]:')
rep('if a.ward>0:w=.717','if a.ward>0:w=.717')
(out/'main.gd').write_text(s,'utf8')
