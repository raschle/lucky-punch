extends AudioStreamPlayer

var samples = {}

func _ready():
	max_polyphony = 6
	var lengths = {"bell":21000,"paper":1700,"snap":5000,"tick":1000,"coin":7300,"boost":3600,"stamp":4600,"spin":6300,"chips":3800}
	for name_id in lengths:
		var wave = AudioStreamWAV.new()
		var count = lengths[name_id]
		var bytes = PackedByteArray()
		bytes.resize(count*2)
		for i in count:
			var t = i/22050.0
			var noise = randf_range(-1,1)
			var value = 0.0
			match name_id:
				"coin":
					value = (sin(t*11900)+0.44*sin(t*17810)+0.22*sin(t*31800))*exp(-18*t)*0.26
				"boost":
					var phase = t*(2850+12500*t)
					value = (sin(phase)+0.25*sin(3*phase))*exp(-24*t)*0.31
				"bell":
					value = (sin(t*5500)+0.48*sin(t*11033)+0.2*sin(t*16720))*exp(-5*t)*0.45
				"stamp":
					value = (sin(t*(1150-1700*t))+noise*0.48)*exp(-26*t)*0.42
				"spin":
					value = noise*sin(PI*i/count)*0.075+sin(t*(2100+9300*t))*exp(-11*t)*0.13
				"chips":
					var hit = fmod(t,0.045)
					value = (noise*0.35+sin(hit*9600)+0.5*sin(hit*15500))*exp(-135*hit-t*8)*0.23
				"paper":
					value = noise*sin(t*40)*0.1
				"tick":
					value = (sin(t*1900)+noise)*exp(-120*t)*0.23
				"snap":
					# Paper tears at contact, followed by the spring catching on release.
					var body = sin(620*t+7*(1-exp(-85*t)))
					value = 0.46*body*exp(-39*t)+0.48*noise*exp(-110*t)
					value += 0.16*sin(4900*t)*exp(-74*t)
					if t>0.068:
						var u = t-0.068
						value += (noise*0.22+sin(u*1710)*0.16+sin(u*7920)*0.1)*exp(-48*u)
			bytes.encode_s16(i*2,int(clampf(value,-1,1)*30000))
		wave.format = AudioStreamWAV.FORMAT_16_BITS
		wave.mix_rate = 22050
		wave.data = bytes
		samples[name_id] = wave

func effect(id, volume):
	if volume>0:
		stream = samples[id]
		volume_db = linear_to_db(volume/100.0)
		play()
