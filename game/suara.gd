extends Node

# Efek singkat dibuat saat permainan dimulai.
var sounds = {}
var voices = []
var cursor = 0
var muted = false

func _ready():
	for i in 8:
		var v = AudioStreamPlayer.new()
		add_child(v)
		voices.append(v)
	for key in ["pedang","hantam","lari","ambil","klik","kena","api","retak"]:
		var wav = AudioStreamWAV.new()
		wav.format = AudioStreamWAV.FORMAT_16_BITS
		wav.mix_rate = 22050
		var length = {"pedang":0.18,"hantam":0.17,"lari":0.22,"ambil":0.42,"klik":0.075,"kena":0.28,"api":0.45,"retak":0.65}[key]
		var size = int(length*wav.mix_rate)
		var stream = PackedByteArray()
		stream.resize(size*2)
		var noise = 0.0
		for j in size:
			var t = j/22050.0
			var p = float(j)/size
			var a = 0.0
			var n = randf_range(-1,1)
			noise = lerpf(noise,n,0.14)
			match key:
				"pedang": a = (noise*1.6 + n*0.14)*sin(p*PI) + sin(t*5400*(1.0-0.4*p))*0.09
				"hantam": a = sin(t*(1100-470*p))*0.62 + noise + n*0.22
				"lari": a = noise*1.8*sin(p*PI)
				"ambil": a = 0.24*sin(t*7100)+0.17*sin(t*10635)+0.12*sin(t*14180)
				"klik": a = sin(t*(4200-1300*p))*0.34
				"kena": a = sin(t*(1410-675*p))*0.5 + n*0.15
				"api": a = noise*1.7+sin(t*(1480+680*p))*0.18
				"retak": a = noise*2.7+sin(t*(760-320*p))*0.5
			stream.encode_s16(j*2,int(clampf(a,-1,1)*17500*minf(t*380,1.0)*pow(1.0-p,2)))
		wav.data = stream
		sounds[key] = wav

func fx(key):
	if muted: return
	var v = voices[cursor]
	cursor = (cursor+1)%voices.size()
	v.stream = sounds[key]
	v.pitch_scale = randf_range(0.96,1.05)
	v.play()
