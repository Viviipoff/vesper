extends RefCounted

# Short, non-tonal weapon transients. Cache buffers outside combat.
var clips=[]
func setup():
	var rng=RandomNumberGenerator.new()
	rng.seed=417
	for style in 4:
		var stream=AudioStreamWAV.new()
		stream.mix_rate=24000
		stream.format=AudioStreamWAV.FORMAT_16_BITS
		var length=[.29,.19,.52,.86][style]
		var count=int(length*stream.mix_rate)
		var data=PackedByteArray()
		data.resize(count*2)
		var slow=0.
		var mid=0.
		var prev=0.
		var phase=0.
		for i in count:
			var t=float(i)/stream.mix_rate
			var x=t/length
			var noise=rng.randf_range(-1.,1.)
			slow+=.041*(noise-slow)
			mid+=.25*(noise-mid)
			phase+=TAU*([62.,102.,43.,32.][style]+156.*exp(-t*62.))/stream.mix_rate
			var crack=(noise-prev)*.34*exp(-t*174.)
			var shell=(noise-mid)*.14*exp(-abs(t-.061)*220.)
			var body=sin(phase)*.48*exp(-x*8.)+slow*1.35*exp(-x*3.8)
			var sample=body+crack+shell+mid*.54*exp(-x*10.)
			if style==3:sample+=slow*1.9*sin(t*19.)*exp(-x*2.)
			data.encode_s16(i*2,int(clampf(sample,-1.,1.)*28000.*smoothstep(0.,.002,t)*(1.-smoothstep(.88,1.,x))))
			prev=noise
		stream.data=data
		clips.append(stream)

func play(g,style,pitch=1.):
	if g.practice or g.test:return
	var player=AudioStreamPlayer.new()
	g.add_child(player)
	player.stream=clips[style]
	player.pitch_scale=pitch
	player.volume_db=-6. if style==3 else -10.
	player.finished.connect(player.queue_free)
	player.play()
