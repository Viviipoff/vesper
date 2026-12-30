extends RefCounted

const PART=["Élytre","Épine","Pétale","Filament","Pince","Nageoire","Cheminée","Aiguille","Ramure","Aile","Voile","Spalière","Croc","Crête","Rameau"]
const CONSEQUENCE=["Mobilité réduite","Salves ralenties","Préparation plus longue","Mobilité réduite","Charge affaiblie","Salves ralenties","Préparation plus longue","Salves ralenties","Charge affaiblie","Mobilité réduite","Salves ralenties","Charge affaiblie","Préparation plus longue","Salves ralenties","Préparation plus longue"]
const LOOT=["Nacre solaire","Soie d’émeraude","Pollen vermeil","Perle des brumes","Corail noir","Ivoire des mers","Basalte ardent","Rouage solaire","Bois de cuivre","Cristal boréal","Fil de lune","Glace royale","Croc fossile","Écaille d’encre","Sève ancienne"]
const BONUS=["+12 % aux coups critiques","−8 % de dégâts subis","+30 % aux dégâts de rupture"]
const LOCAL=["Serres","Port","Halles","Beffroi","Berceau"]
const FORGE=Rect2(937,599,304,43)
var last_hit=-1
var until=-1.
var integrity=[]
var broken=0
var species=-1
var loot_count=0
var falling=[]

func begin(a):
	a.impaired=false
	species=a.regalia.id
	last_hit=-1
	until=-1.
	broken=0
	integrity=[]
	for pivot in a.regalia.pivots:integrity.append(1.)

func equipped(g):
	return int(g.progress.get_value("forge","equipped",-1))

func stock(g,id):
	return g.progress.get_value("spoils",str(id),0)

func forge(g,id):
	var owned=g.progress.get_value("forge",str(id),false)
	if not owned:
		if stock(g,id)<2:return
		g.progress.set_value("spoils",str(id),stock(g,id)-2)
		g.progress.set_value("forge",str(id),true)
	g.progress.set_value("forge","equipped",-1 if equipped(g)==id else id)
	if not g.test and not g.practice:g.progress.save("user://records.cfg")
	g.sfx(756,.16)

func award(g):
	loot_count=1+mini(broken,1)
	g.progress.set_value("spoils",str(species),stock(g,species)+loot_count)

func hit(g,a,amount,point):
	var i=a.get("plate_hit",-1)
	if i<0 or a.regalia.id!=species or amount<=0 or integrity[i]<=0:return
	var ratio=1.3 if equipped(g)>=0 and equipped(g)%3==2 else 1.
	integrity[i]=maxf(0.,integrity[i]-amount*ratio/(a.max*.115))
	var pivot=a.regalia.pivots[i]
	var coating=a.regalia.coatings[i]
	coating.set_shader_parameter("wound",1.-integrity[i])
	last_hit=i
	until=g.elapsed+1.6
	if integrity[i]>0:return
	broken+=1
	a.impaired=true
	if a.has("zone") and is_instance_valid(a.zone):
		a.zone.queue_free()
		a.zone=null
	if not g.practice:
		var piece=pivot.duplicate()
		g.add_child(piece)
		piece.global_transform=pivot.global_transform
		var axis=(point-a.body.global_position).normalized()
		var spin=axis.cross(Vector3.UP)
		if spin.length()<.01:spin=Vector3.RIGHT
		falling.append([piece,piece.transform,axis*5.+Vector3.UP*3.4,spin.normalized(),0.])
	pivot.hide()
	g.sfx(142,.3)
	g.pulse(point,1.94,g.GOLD,.23)
	if not g.practice:g.arts.burst(point,a.regalia.fire,38,7.)
	if a.hp>0:
		g.story.duel.fracture(g.story)
		g.story.duel.verdict(g,"RUPTURE",g.GOLD)

func tick(dt):
	for entry in falling.duplicate():
		entry[4]+=dt
		var t=entry[4]
		var piece=entry[0]
		if not is_instance_valid(piece) or t>=1.55:
			if is_instance_valid(piece):piece.queue_free()
			falling.erase(entry)
			continue
		var p=entry[1].origin+entry[2]*t+Vector3.DOWN*10.*t*t
		p.y=maxf(.12,p.y)
		var shrink=1.-smoothstep(.73,1.56,t)
		var rotation=entry[1].basis.rotated(entry[3],2.65*minf(t,.84))
		piece.transform=Transform3D(rotation.scaled(Vector3.ONE*shrink),p)

func draw(g):
	if broken>0:
		g.label(CONSEQUENCE[species],26,119,15,g.GOLD)
	if last_hit<0 or g.elapsed>=until:return
	var hp=integrity[last_hit]
	var caption=PART[species]+"   /   "+("%d %%"%ceili(100.*hp) if hp>0 else "BRIS +1" if broken==1 else "BRIS")
	g.plate(527,209,226,38,g.INK)
	g.label(caption,527,232,15,g.GOLD,226)
	g.rect(540,239,200*hp,3,g.GOLD)

func panel(g,id):
	var owned=g.progress.get_value("forge",str(id),false)
	var total=stock(g,id)
	g.label(LOOT[id]+"   × %d"%total,941,506,17,g.GOLD)
	g.label(BONUS[id%3],941,542,16,g.CREAM)
	g.label("+6 % de dégâts · "+LOCAL[int(id/3.)],941,569,14,Color("abbecb"))
	var action="Forger le talisman   ·   2"
	if owned:action="Retirer le talisman" if equipped(g)==id else "Équiper le talisman"
	g.plate(937,599,304,43,Color("294644") if owned or total>=2 else Color("1d2732"))
	g.label("F    /    "+action,937,626,15,g.CREAM if owned or total>=2 else Color("8c9aaa"),304)
