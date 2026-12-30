extends "res://kanvas.gd"

const ROLES=["Assassin","Fighter","Mage","Marksman"]
const NAMES=["Sela","Damar","Laras","Jati"]
const TINT=[Color("c8a1ff"),Color("ff9967"),Color("78deff"),Color("adf47d")]
const SKILL=["Lompat bayang","Badai baja","Beku waktu","Hujan panah"]
const STYLE=["Belati cepat","Pedang berat","Bola sihir","Busur jauh"]
const SPECIAL=["Menerjang sasaran dan menebas tiga kali. Kebal sesaat.","Memutar pedang dan menyerap nyawa musuh di sekitar.","Membekukan musuh di sekitar sasaran lalu meledakkan es.","Menembakkan tujuh anak panah yang menembus barisan."]
const HOOK=["Sebuah kontrak meminta nyawa gadis yang menyelamatkanmu.","Dua belas goresan pada perisai. Siapa yang ada di baliknya?","Setiap tetes hujan berhenti ketika kau mengangkat tangan.","Panah menembus dadamu. Mengapa jantungmu masih berdetak?"]
const PLACE=["Kemuning","Muara Nila","Bukit Seruni","Dapur Gunung","Balai Salin","Kota Topeng","Tangga Awan","Menara Merah"]
const BOSS=["Rusa Akar","Penagih Pasang","Ibu Kabut","Bayangan Empu","Penjilid Seribu Mata","Adipati Porselen","Pemakan Gema","Bayang Penyesalan"]
const WEATHER=[Color("ffe293"),Color("76fdff"),Color("ffbcde"),Color("ff845b"),Color("afa0ff"),Color("ff9b72"),Color("d6faff"),Color("ff75b3")]
const CHOICE=[["Buka rumah jahit","Pimpin kawanan"],["Pulang bersama Surya","Bentuk regu penjaga"],["Mengajar di Kemuning","Petakan negeri asing"],["Jaga menara suar","Cari orang hilang"]]
const ENDINGS=[
["Sela menjahit mantel untuk para pengungsi. Di bagian dalam tiap kerah ia menyulam sebuah nama. Gagak menjadi orang pertama yang datang membawa kain.","Sela mengganti isi buku kontrak. Kini kawanan Gagak dibayar untuk menyelundupkan orang keluar dari bahaya. Kirana mencatat pesanan pertama."],
["Damar dan Surya berebut lauk di meja yang terlalu kecil. Di dinding, perisai retak menjadi rak dua belas kelereng pemberian murid sekolah.","Damar melatih regu baru. Perintah pertamanya sederhana. Saat pintu terlalu berat untuk satu orang, panggil aku. Surya mengulanginya lebih keras."],
["Laras membuka pintu kelas. Gema duduk di bangku paling depan. Di meja sebelahnya ada buku Pijar, terbuka di halaman yang pernah mendapat nilai nol.","Laras dan Gema menggambar peta dengan dua warna tinta. Setiap tempat yang mereka temukan punya kolom kosong agar penduduknya sendiri yang menuliskan nama."],
["Jati dan Runi bergantian menjaga menara. Tiga nyala pendek, satu panjang. Dari kapal yang lama hilang, sebuah lentera akhirnya membalas.","Jati mengikuti jejak ke barat. Runi membawa dua busur dan bekal untuk tiga orang. Mereka yakin seseorang akan ikut dalam perjalanan pulang."]]
const INTRO=[
"Di tengah badai, sepasang belati melesat dari kegelapan. Sebelum jatuh ke sungai, aku mendengar seseorang berbisik, “Murid ketujuh, selesaikan tugasmu.”",
"Air bah menghantam gerbang. Seseorang memanggilku Kakak. Kutahan pintu dengan perisai sampai dunia terbalik dan semua suara hilang.",
"Kapur patah di tanganku. Di lantai kelas, sebuah lingkaran membuka mata. Aku mencoba meneriakkan namaku, tapi seluruh udara tersedot ke dalamnya.",
"Ada pemanah di seberang jurang. Aku justru merentangkan tangan saat ia membidik jantungku. Langit menjadi putih sebelum sempat kulihat wajahnya."]
const TASKS=["Buru kawanan","Pulihkan tiga segel","Lindungi lentera","Kawal Kirana","Tumbangkan elite","Lawan penguasa"]
const DANGER=["Petualang","Ganas","Mimpi buruk"]
const RELIC=[0,8,0,8,1,1,8,0,2,4,9,4,2,2,7,7,3,8,4,0,9,2,2,4,2,5,4,5,7,5,0,6,2,3,7,9,2,7,3,7]
const PAIRS=[[0,1],[1,0],[3,4],[2,0],[4,5],[1,3],[4,1],[0,2],[3,0],[2,5],[0,4],[3,1],[1,2],[4,0],[3,5],[2,4],[1,0],[0,3],[4,2],[1,5],[3,0],[4,3],[2,1],[0,4],[2,5],[0,1],[2,3],[4,0],[3,2],[4,5],[1,4],[3,1],[2,0],[0,3],[1,5],[4,2],[1,3],[3,4],[0,2],[4,5]]
const CENTER=Vector2(360,222)
const MINP=Vector2(34,91)
const MAXP=Vector2(686,344)
const GUIDE=[
["WASD / Panah","Bergerak. Arah serangan mengikuti musuh terdekat."],
["J / Spasi","Tahan untuk kombo. Serangan ketiga lebih kuat."],
["K / Shift","Mengelak. Manfaatkan jeda kebal saat tanda merah penuh."],
["L","Jurus khas role. Tunggu garis isi ulang di bawah tombol."],
["Q / H","Q memulihkan 45% nyawa. H mengubah kesulitan di kemah atau jeda."],
["E / Enter","Aktifkan segel, lanjutkan dialog, atau pilih menu."],
["M / Tab","Lihat peta medan dan sasaran. Di kemah, buka jurnal."],
["Esc","Jeda. Saat adegan, lewati bagian yang sedang diputar."],
["F / V","Layar penuh atau jendela. Hidupkan atau matikan suara."]]

var sound=preload("res://suara.gd").new()
var mode="title"
var last="title"
var sel=0
var role=0
var script_data=[]
var profiles=[{},{},{},{}]
var run={}
var save_dir="user://"
var clock=0.0
var elapsed=0.0
var region=0
var ep=0
var cut=0
var shot=0
var movie_time=0.0
var replay=false
var movie=[]
var book=0
var phase=0
var trial=false
var difficulty=0
var task=0
var mission_time=0.0
var banner=""
var info_timer=0.0
var fade=0.0
var tests=false
var writing_error=false

var pos=CENTER
var face=Vector2.RIGHT
var gait=0.0
var moving=false
var hp=0
var pots=3
var guard=0.0
var dash=0.0
var dodge_cd=0.0
var hit_cd=0.0
var skill_cd=0.0
var combo=0
var swing=0.0
var shake=0.0
var foes=[]
var shots=[]
var zones=[]
var sparks=[]
var notes=[]
var seals=[]
var beacon=CENTER
var beacon_hp=100
var waves=0
var wait_wave=0.0
var hit_count=0
var enemy_lv=1
var boss=null
var failed_reason=""
var hazard_cd=0.0
var saved_flash=0.0
var summoned=false
var village_map
var walls=[]
var village_msg=""
var village_speaker=""
const HOME_SARI=Vector2(360,222)
const HOME_AYU=Vector2(491,226)
const KEEPSAKES=["pita perahu","keping garam","kapur Pijar","batu bara biru","lembar catatan","serpih topeng","benang layangan","jarum lonceng"]
const PLACES=[Vector2(164,275),Vector2(731,263),Vector2(145,327),Vector2(482,324),Vector2(289,261),Vector2(716,295),Vector2(515,261),Vector2(357,187)]
const HINT=["di jalan selatan rumah beratap merah","di seberang jembatan timur","di bawah rumah merah, dekat pohon selatan","di utara kebun sayur","di jalan sebelah barat Nyi Sari","di ujung timur jembatan, sisi selatan","di jalan selatan rumah Ayu","di kaki lentera desa"]
const MEMORIES=["Banyu mengikatnya di tiang kapal agar ibunya tahu ia akan pulang.","Orang muara biasa membawa garam dalam saku. Saat tersesat, rasanya mengingatkan mereka pada rumah.","Ada tulisan kecil di sisinya. Pijar ingin belajar menuliskan nama semua sahabatnya.","Empu menitipkan bara ini untuk menghangatkan anak-anak pengungsi saat malam tiba.","Ibunda Kirana mencatat ulang tiap penduduk di sini. Kali ini semua orang menulis namanya sendiri.","Lihat bagian dalamnya. Tamu pesta itu menggambar wajah aslinya agar tak lupa.","Benang ini menjangkau jendela Wreda. Di ujungnya terikat secarik surat dari Pijar.","Jarum itu pernah menunjuk ke kemarin. Sekarang ia menunjuk ke jalan pulang."]

func _ready():
	script_data=JSON.parse_string(FileAccess.get_file_as_string("res://naskah.json"))
	village_map=JSON.parse_string(FileAccess.get_file_as_string("res://art/dunia.json"))[0]
	for a in village_map.blocks:walls.append(Rect2(a[0],a[1],a[2],a[3]).grow(4))
	add_child(sound)
	load_profiles()
	get_tree().auto_accept_quit=false
	Engine.max_fps=90

func _notification(what):
	if what==NOTIFICATION_WM_CLOSE_REQUEST:
		get_tree().quit()
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and mode=="battle" and not tests: screen("pause")

func screen(name,index=0):
	mode=name
	sel=index

func notice(msg):
	banner=msg
	info_timer=2.25

func load_profiles():
	for i in 4:
		profiles[i]={}
		for ext in [".json",".bak"]:
			var file=save_dir+"jejak"+str(i)+ext
			if FileAccess.file_exists(file):
				var p=JSON.parse_string(FileAccess.get_file_as_string(file))
				if typeof(p)==TYPE_DICTIONARY and p.get("version",0)==2 and p.get("role",-1)==i:
					for key in p: p[key]=int(p[key])
					profiles[i]=p
					break

func save():
	if run.is_empty(): return
	var base=save_dir+"jejak"+str(role)
	var f=FileAccess.open(base+".tmp",FileAccess.WRITE)
	writing_error=f==null
	if writing_error:return
	f.store_string(JSON.stringify(run))
	f.flush()
	f.close()
	var folder=DirAccess.open(save_dir)
	var file="jejak"+str(role)
	if folder.file_exists(file+".json"):
		if folder.file_exists(file+".bak"): folder.remove(file+".bak")
		if folder.rename(file+".json",file+".bak")!=OK:
			writing_error=true
			return
	writing_error=folder.rename(file+".tmp",file+".json")!=OK
	profiles[role]=run
	saved_flash=1.0

func new_journey(i):
	role=i
	run={"version":2,"role":role,"ep":0,"phase":0,"lv":1,"xp":0,"gold":0,"gear":0,"kills":0,"ending":-1,"hunts":0,"wins":0,"home":0,"favor":0,"danger":1}
	save()
	play_story(0,0)

func camp():
	trial=false
	replay=false
	info_timer=0
	ep=run.ep
	region=int(ep/5)
	screen("camp")
	fade=.18

func play_story(index,part,again=false):
	ep=index
	region=int(index/5)
	cut=part
	replay=again
	movie=[]
	var row=script_data[ep]
	var who=NAMES[role] if ep>24 or (ep==24 and part==2) else "Pengembara"
	if ep==0 and cut==0: movie.append(["Tujuh tahun silam",INTRO[role],3])
	movie.append([who,row[part+1],part])
	var fragment=0 if ep==0 else (2 if ep==24 else 1)
	if part==fragment: movie.append(["Ingatan "+ROLES[role],row[4+role],3])
	if part==3:movie=[["Selepas lonceng",ENDINGS[role][run.ending],4]]
	shot=0
	movie_time=0
	fade=.32
	sound.fx("ambil" if cut==2 else "lari")
	screen("story")

func advance_story(skip=false):
	if not skip and shot+1<movie.size():
		shot+=1
		movie_time=0
		fade=.19
		sound.fx("api")
		return
	if replay:
		if cut<2:play_story(ep,cut+1,true)
		elif ep==39 and cut==2 and run.ending>=0:play_story(ep,3,true)
		else:
			replay=false
			ep=run.ep
			region=int(ep/5)
			screen("book")
		return
	match cut:
		0,1: start_field(cut)
		2:
			if ep==39:
				screen("choice")
			else:
				run.ep+=1
				run.phase=0
				save()
				camp()
				notice("Episode %02d selesai   •   +60 XP   +45 emas"%(ep))
		3: screen("finish")

func max_hp():
	return int([112,162,108,119][role]*(1+.068*(run.lv-1)+.075*run.gear))

func dmg():
	return (1+.077*(run.lv-1)+.12*run.gear)

func recommended():
	return 1+ep*2

func award(xp,gold):
	run.gold+=gold
	run.xp+=xp
	while run.xp>=100 and run.lv<100:
		run.lv+=1
		run.xp-=100
		hp=mini(max_hp(),hp+int(max_hp()*.44))
		notice("Naik level!   Lv. %d   •   Nyawa dan daya serang naik"%run.lv)
		sound.fx("ambil")
	if run.lv==100:run.xp=0

func price():
	return 70+run.gear*18

func upgrade():
	if run.gear>=20:notice("Perlengkapan sudah maksimum.")
	elif run.gold<price():notice("Emas kurang. Berburu untuk mendapat lebih banyak.")
	else:
		run.gold-=price()
		run.gear+=1
		save()
		sound.fx("ambil")
		notice("Perlengkapan +%d   •   Serangan dan nyawa naik"%run.gear)

func start_field(part,hunt=false):
	ep=run.ep
	region=int(ep/5)
	phase=part
	trial=hunt
	task=PAIRS[ep][part] if not trial else [0,4,5][difficulty]
	enemy_lv=recommended() if not trial else maxi(1,run.lv+[-2,1,4][difficulty])
	screen("battle")
	foes.clear()
	shots.clear()
	zones.clear()
	sparks.clear()
	notes.clear()
	boss=null
	summoned=false
	mission_time=0
	waves=0
	hit_count=0
	wait_wave=0
	shake=0
	guard=1.25
	dash=0
	dodge_cd=0
	swing=0
	combo=0
	hit_cd=0
	skill_cd=0
	hazard_cd=4.5
	pos=Vector2(170,218) if task!=2 else CENTER+Vector2(0,32)
	face=Vector2.RIGHT
	hp=max_hp()
	pots=[3,2,1][run.danger]
	beacon=Vector2(140,210) if task==3 else CENTER
	beacon_hp=100
	seals=[Vector2(215,133),Vector2(397,310),Vector2(574,163)]
	if (ep+role)%2==1:seals=[Vector2(194,303),Vector2(363,126),Vector2(563,279)]
	fade=.25
	notice(instruction())
	spawn_wave()
	follow()

func instruction():
	match task:
		0:return "Habisi dua gelombang musuh."
		1:return "Dekati tiga kristal, tekan E, lalu habisi musuh."
		2:return "Pertahankan lentera dari tiga gelombang."
		3:return "Tetap dekat Kirana agar ia berjalan ke timur."
		4:return "Kalahkan pemimpin bertanda mahkota dan pasukannya."
		_:return "Hindari serangan merah. Serang saat ada celah."

func spawn_mob(kind,p,elite=false):
	var big=kind==5
	var factor=(1+.085*(enemy_lv-1))*(1+.058*region)*[.9,1.13,1.56][run.danger]
	var life=int([94,74,142,99,113,1100][kind]*factor*(1.78 if elite and not big else 1.0))
	var e={"kind":kind,"p":p,"hp":life,"max":life,"wind":0.0,"timer":randf_range(.52,1.26),"lock":pos,"cycle":0,"move":0,"elite":elite,"hurt":0.0,"slow":0.0,"seed":randf()*6.28,"charge":0.0,"dir":Vector2.ZERO,"duration":1.0}
	foes.append(e)
	if big:boss=e
	burst(p,9,RED)

func spawn_wave():
	waves+=1
	if task==5:
		spawn_mob(5,Vector2(475,208),true)
		return
	var count=[3,5,3,3,4][task]
	if region>2 and task!=1:count+=1
	if trial: count+=1
	var spots=[Vector2(317,149),Vector2(402,294),Vector2(537,201),Vector2(624,285),Vector2(624,140),Vector2(507,326)]
	if task==2:spots=[Vector2(120,135),Vector2(616,277),Vector2(403,94),Vector2(280,335),Vector2(654,130)]
	if waves>1 and task!=2:spots=[Vector2(132,140),Vector2(577,309),Vector2(345,333),Vector2(632,136),Vector2(46,239)]
	for i in count:
		var idx=(i+ep+waves+role+phase)%min(5,3+region)
		var p=spots[i%spots.size()]
		if pos.distance_to(p)<95:p=Vector2(720-p.x,424-p.y)
		spawn_mob(idx,p,task==4 and i==0)
	wait_wave=7.8 if task==3 else 9
	if waves>1:notice("Gelombang "+str(waves))

func collect():
	if task!=1:return
	for s in seals:
		if s.distance_to(pos)<38:
			seals.erase(s)
			sound.fx("ambil")
			burst(s,20,TEAL)
			zone(s,76,TEAL,.3)
			for e in foes.duplicate():
				if s.distance_to(e.p)<90: wound(e,42*dmg())
			notice("Segel dipulihkan   %d / 3"%(3-seals.size()))
			return
	notice("Dekati kristal biru, lalu tekan E.")

func resolve():
	if mode!="battle":return
	if trial:
		run.hunts+=1
		award([84,130,210][difficulty],[60,100,155][difficulty])
		save()
		screen("loot")
	else:
		if phase==1:
			award(60,45)
			run.wins=ep+1
		run.phase=phase+1
		save()
		play_story(ep,phase+1)

func movement():
	return Vector2(int(held(KEY_RIGHT,KEY_D))-int(held(KEY_LEFT,KEY_A)),int(held(KEY_DOWN,KEY_S))-int(held(KEY_UP,KEY_W))).normalized()

func held(a,b):
	return Input.is_key_pressed(a) or Input.is_key_pressed(b)

func follow():
	cam=(pos-Vector2(240,145)).clamp(Vector2.ZERO,Vector2(240,154)).round()
	if shake>0:cam+=Vector2(randi_range(-2,2),randi_range(-2,2))

func zone(p,rad,c,t):
	zones.append([p,rad,c,t,t])

func burst(p,n,c):
	for i in n:
		sparks.append([p-Vector2(0,12),Vector2(randf_range(-74,74),randf_range(-80,25)),randf_range(.18,.53),c])

func floating(p,s,c):
	notes.append([p-Vector2(randf_range(-7,7),31),s,c,.63])

func wound(e,amount):
	if e.hp<=0:return
	var n=roundi(amount)
	e.hp-=n
	e.hurt=.10
	floating(e.p,str(n),GOLD)
	burst(e.p,4,TINT[role])
	sound.fx("hantam")
	if e.hp>0:return
	foes.erase(e)
	burst(e.p,12,TEAL)
	run.kills+=1
	hit_count+=1
	var xp=42 if e.kind==5 else (18 if e.elite else 8)
	award(xp,(24 if e.elite else 7)+run.danger*run.danger)
	floating(e.p-Vector2(0,16),"+%d XP"%xp,TEAL)
	if e.kind==5:
		sound.fx("retak")
		shake=.24
		foes.clear()
		shots.clear()
		boss=null
	save()

func harm(damage):
	if guard>0 or mode!="battle":return
	var n=roundi(damage*(1+.081*(enemy_lv-1))*(1+.056*region)*[.88,1.22,1.75][run.danger])
	hp=maxi(0,hp-n)
	floating(pos,"−"+str(n),RED)
	sound.fx("kena")
	shake=.14
	guard=.71
	burst(pos,9,RED)

func near_enemy():
	var target=null
	var dist=INF
	for e in foes:
		if pos.distance_squared_to(e.p)<dist:
			target=e
			dist=pos.distance_squared_to(e.p)
	return target

func projectile(p,v,power,kind,ttl=2.6):
	shots.append({"p":p,"v":v,"power":power,"kind":kind,"life":ttl,"hits":[]})

func strike():
	if hit_cd>0 or dash>0:return
	var target=near_enemy()
	if target!=null and pos.distance_to(target.p)>1:face=pos.direction_to(target.p)
	combo=combo%3+1 if hit_cd>-.52 else 1
	hit_cd=[.205,.39,.50,.287][role]+(.08 if combo==3 else 0.0)
	var power=[17,36,33,23][role]*dmg()*(1.72 if combo==3 else 1)
	swing=.18
	sound.fx("pedang")
	if role<2:
		var rad=[47,64][role]
		for e in foes.duplicate():
			var dist=pos.distance_to(e.p)
			if dist<=rad+(21 if e.kind==5 else 0) and (dist<28 or face.dot(pos.direction_to(e.p))>-.35 or combo==3):
				wound(e,power)
	else:
		projectile(pos,face*(260 if role==2 else 370),power,role,.83)

func dodge():
	if dodge_cd>0:return
	if movement()!=Vector2.ZERO:face=movement()
	dodge_cd=.72 if role==0 else 1.05
	dash=.17
	guard=maxf(.33,guard)
	sound.fx("lari")

func skill():
	if skill_cd>0:return
	var e=near_enemy()
	if e==null or (e.p.distance_to(pos)>255 and role!=1):
		notice("Dekati musuh terlebih dahulu.")
		return
	var p=e.p
	if pos.distance_to(p)>1:face=pos.direction_to(p)
	skill_cd=[3.3,4.5,5.4,3.9][role]
	sound.fx("api")
	match role:
		0:
			for j in 9:burst(pos.lerp(p,j/9.0),3,TINT[role])
			pos=(p+face*15).clamp(MINP,MAXP)
			face=-face
			guard=.78
			swing=.19
			zone(p,44,TINT[role],.28)
			for j in 3:wound(e,37*dmg())
		1:
			zone(pos,102,TINT[role],.34)
			guard=.42
			for m in foes.duplicate():
				if pos.distance_to(m.p)<108:
					wound(m,82*dmg())
					hp=mini(max_hp(),hp+int(max_hp()*.09))
		2:
			zone(p,92,TINT[role],.48)
			for m in foes.duplicate():
				if p.distance_to(m.p)<98:
					m.slow=.85 if m.kind==5 else 1.8
					wound(m,71*dmg())
		3:
			for j in range(-3,4):projectile(pos,face.rotated(j*.103)*395,23*dmg(),4,.86)

func drink():
	if hp>=max_hp():notice("Nyawa penuh.")
	elif pots<1:notice("Ramuan habis.")
	else:
		pots-=1
		var n=mini(max_hp()-hp,int(max_hp()*.45))
		hp+=n
		burst(pos,16,TEAL)
		floating(pos,"+"+str(n),TEAL)
		sound.fx("ambil")

func ai(e,dt):
	e.hurt-=dt
	e.slow-=dt
	if e.slow>0:return
	e.timer-=dt
	var big=e.kind==5
	var rage=big and e.hp<e.max*.51
	var aim=pos
	if task in [2,3] and e.kind!=1 and pos.distance_to(e.p)>84:aim=beacon
	if e.charge>0:
		e.charge-=dt
		e.p=(e.p+e.dir*320*dt).clamp(MINP,MAXP)
		burst(e.p,1,RED)
		if e.p.distance_to(pos)<(44 if big else 25):harm(33 if big else 21)
		elif task in [2,3] and e.p.distance_to(beacon)<29:
			beacon_hp-=9
			e.charge=0
		return
	if e.wind>0:
		e.wind-=dt
		if e.wind<=0:
			var direction=e.p.direction_to(e.lock)
			if direction==Vector2.ZERO:direction=Vector2.LEFT
			match e.move:
				0,4:
					var radius=66 if big else (44 if e.move==4 else 31)
					zone(e.lock,radius,RED,.23)
					if pos.distance_to(e.lock)<radius:harm(37 if big else 21)
					if task in [2,3] and beacon.distance_to(e.lock)<radius:beacon_hp-=10
					sound.fx("retak" if big else "hantam")
				1:
					var fan=3 if big or e.elite else (1 if e.kind==3 else 0)
					for i in range(-fan,fan+1):projectile(e.p,direction.rotated(i*.28)*(150+region*4),21 if big else 17,0)
					sound.fx("api")
				2:
					e.dir=direction
					e.charge=.47
					sound.fx("lari")
				3:
					var count=(14 if rage else 10) if big else 6
					for i in count:projectile(e.p,direction.rotated(TAU*i/count)*(110+region*6),23 if big else 15,0)
					if big and region>=3:
						for i in 5:projectile(e.p,direction.rotated(TAU*(i+.5)/5)*86,18,0)
					sound.fx("api")
			e.timer=(.38 if rage else .73) if big else (1.0 if e.elite else 1.3)
		return
	var dist=e.p.distance_to(aim)
	var range_max=[39,166,125,145,124,196][e.kind]
	if dist<range_max and e.timer<=0:
		e.cycle+=1
		e.move=[0,1,2,4,3,0][e.kind]
		if big:e.move=[[0,2,0,3],[1,3,2,1],[4,1,3,0],[2,0,4,2],[4,3,1,4],[1,2,3,1],[3,0,3,4],[2,4,1,3]][region][(e.cycle-1)%4]
		if e.elite and not big and e.cycle%2==0:e.move=3
		e.lock=aim
		e.duration=(.54 if rage else .74) if big else .66
		e.wind=e.duration
		return
	var v=Vector2.ZERO
	var speed=[49,38,38,38,55,56][e.kind]+region*1.6
	var desired=[19,105,25,88,44,46][e.kind]
	if dist>desired:v=e.p.direction_to(aim)*speed
	elif dist<desired*.7 and e.kind in [1,3]:v=e.p.direction_to(aim)*(-26)
	for m in foes:
		if m!=e and m.p.distance_to(e.p)<31:v+=m.p.direction_to(e.p)*51
	e.p=(e.p+v*dt).clamp(MINP,MAXP)

func update_shots(dt):
	for b in shots.duplicate():
		b.p+=b.v*dt
		b.life-=dt
		if b.kind==0:
			if b.p.distance_to(pos)<14:
				harm(b.power)
				b.life=0
		else:
			for e in foes.duplicate():
				if e in b.hits:continue
				if b.p.distance_to(e.p)<(33 if e.kind==5 else 18):
					b.hits.append(e)
					wound(e,b.power)
					if b.kind==2:
						zone(b.p,50,TINT[role],.21)
						for other in foes.duplicate():
							if other!=e and other.p.distance_to(b.p)<56:wound(other,b.power*.66)
					if b.kind!=4:
						b.life=0
						break
		if b.life<=0 or not Rect2(0,0,720,424).has_point(b.p):shots.erase(b)

func battle(dt):
	elapsed+=dt
	mission_time+=dt
	wait_wave-=dt
	guard-=dt
	dash-=dt
	hit_cd-=dt
	dodge_cd-=dt
	skill_cd-=dt
	swing-=dt
	shake-=dt
	hazard_cd-=dt
	var v=movement()
	moving=v.length()>0
	if dash>0:
		pos+=face*385*dt
		burst(pos,1,TINT[role])
	elif moving:
		gait+=10*dt
		if swing<=0:face=v
		pos+=v*[122,101,105,115][role]*dt
	pos=pos.clamp(MINP,MAXP)
	if held(KEY_J,KEY_SPACE) or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):strike()
	if task==3 and beacon.distance_to(pos)<100:
		beacon.x=minf(beacon.x+dt*27,581)
		beacon.y=217+sin(beacon.x/41)*39
	for e in foes:ai(e,dt)
	update_shots(dt)
	if boss!=null and boss.hp<boss.max*.52 and not summoned:
		summoned=true
		notice("Fase kedua!   Penjaga bayangan datang.")
		spawn_mob((region+1)%5,Vector2(302,115))
		if region>2:spawn_mob((region+3)%5,Vector2(522,318))
		burst(boss.p,22,RED)
	if (region>0 or run.danger==2) and task in [4,5] and hazard_cd<0:
		hazard_cd=4.6-region*.34
		zone(pos,46,RED,1.32)
		if run.danger>0 and boss!=null:
			for side in [-1,1]:zone(pos+Vector2.RIGHT.rotated(elapsed)*side*87,45,RED,1.32)
	for z in zones.duplicate():
		z[3]-=dt
		if z[3]<=0:
			if z[4]>1 and pos.distance_to(z[0])<z[1]: harm(23)
			zones.erase(z)
	for a in sparks.duplicate():
		a[0]+=a[1]*dt
		a[1].y+=164*dt
		a[2]-=dt
		if a[2]<0:sparks.erase(a)
	for a in notes.duplicate():
		a[0].y-=dt*38
		a[3]-=dt
		if a[3]<0:notes.erase(a)
	follow()
	if hp<=0 or beacon_hp<=0:
		failed_reason="Kau tumbang" if hp<=0 else ("Kirana terluka" if task==3 else "Lentera padam")
		save()
		screen("lost")
		return
	if task==0 and foes.is_empty() and waves<2:spawn_wave()
	elif task in [2,3] and waves<3 and (foes.is_empty() or wait_wave<0):spawn_wave()
	elif foes.is_empty() and (task!=1 or seals.is_empty()) and (task!=3 or beacon.x>=580):resolve()

func _process(delta):
	var dt=minf(delta,.05)
	clock+=dt
	flash_timers(dt)
	if mode=="story":movie_time+=dt
	if mode=="battle":battle(dt)
	if mode=="village":village_update(dt)
	queue_redraw()

func flash_timers(dt):
	fade=maxf(0,fade-dt)
	info_timer-=dt
	saved_flash-=dt

func options():
	match mode:
		"title":return ["Pilih pengembara","Cara bermain","Keluar"]
		"roles":return ROLES
		"camp":return ["Lanjutkan cerita" if run.ending<0 else "Putar kembali akhir","Berburu monster","Tempa perlengkapan","Jurnal episode","Ganti role","Singgah di desa","Mulai ulang role"]
		"confirm":return ["Batal","Hapus dan ulangi"]
		"hunt":return ["Rimba liar","Kawanan elite","Tantangan bos","Kembali"]
		"choice":return CHOICE[role]
		"pause":return ["Lanjutkan","Peta medan","Cara bermain","Kembali ke kemah"]
		"lost":return ["Coba lagi","Ke kemah"]
		"finish":return ["Kembali ke kemah","Ganti role"]
		"loot":return ["Berburu lagi","Ke kemah"]
	return []

func button(i):
	match mode:
		"title":return Rect2(84,299+54*i,332,44)
		"roles":return Rect2(34+i*225,118,215,325)
		"camp":return Rect2(558,100+52*i,340,43)
		"hunt","pause":return Rect2(304,205+56*i,352,45)
		_:return Rect2(285,317+56*i,390,45)

func choose(i):
	sound.fx("klik")
	match mode:
		"title":
			if i==0:screen("roles",role)
			elif i==1:
				last=mode
				screen("help")
			else:get_tree().quit()
		"roles":
			role=i
			if profiles[i].is_empty():new_journey(i)
			else:
				run=profiles[i]
				camp()
		"camp":
			match i:
				0:
					if run.ending>=0:play_story(39,2,true)
					else:play_story(run.ep,run.phase)
					book=run.ep
				1:screen("hunt")
				2:upgrade()
				3:open_book()
				4:screen("roles",role)
				5:village()
				6:screen("confirm")
		"confirm":
			if i==0:camp()
			else:new_journey(role)
		"hunt":
			if i==3:camp()
			else:
				difficulty=i
				start_field(0,true)
		"pause":
			match i:
				0:screen("battle")
				1:screen("map")
				2:
					last=mode
					screen("help")
				3:camp()
		"choice":
			run.ending=i
			save()
			play_story(39,3)
		"finish":
			if i==0:camp()
			else:screen("roles",role)
		"lost","loot":
			if i==0:start_field(phase,trial)
			else:camp()

func open_book():
	book=clampi(run.wins-1,0,39)
	screen("book")

func _input(ev):
	if is_instance_valid(licenses):
		if ev is InputEventKey and ev.pressed and ev.keycode in [KEY_F1,KEY_ESCAPE]:licenses.queue_free()
		return
	var k=0
	var left=false
	var right=false
	if ev is InputEventKey and ev.pressed and not ev.echo:k=ev.keycode
	elif ev is InputEventMouseButton and ev.pressed:
		left=ev.button_index==MOUSE_BUTTON_LEFT
		right=ev.button_index==MOUSE_BUTTON_RIGHT
	elif ev is InputEventMouseMotion:
		for i in options().size():
			if button(i).has_point(ev.position):sel=i
		return
	else:return
	var ok=k in [KEY_E,KEY_ENTER,KEY_KP_ENTER,KEY_SPACE]
	var back=k==KEY_ESCAPE or right
	if k==KEY_F:
		var full=DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if full else DisplayServer.WINDOW_MODE_FULLSCREEN)
		return
	if k==KEY_F1 and mode=="title":
		show_licenses()
		return
	if k==KEY_V:
		sound.muted=not sound.muted
		sound.fx("klik")
		notice("Suara mati" if sound.muted else "Suara aktif")
		return
	if mode=="village":
		if back:camp()
		elif ok or left:village_talk()
	elif mode=="visit":
		if back or ok or left:screen("village")
	elif mode=="battle":
		if k==KEY_ESCAPE:screen("pause")
		elif k in [KEY_M,KEY_TAB]:screen("map")
		elif k in [KEY_K,KEY_SHIFT] or right:dodge()
		elif k==KEY_L:skill()
		elif k in [KEY_Q]:drink()
		elif k in [KEY_E,KEY_ENTER]:collect()
		elif k in [KEY_SPACE,KEY_J] or left:strike()
	elif mode=="story":
		if movie_time>.28 and (ok or left or back):advance_story(back)
	elif mode=="book":
		if back or k==KEY_M:camp()
		elif k in [KEY_RIGHT,KEY_D]:book=(book+1)%40
		elif k in [KEY_LEFT,KEY_A]:book=posmod(book-1,40)
		elif k in [KEY_DOWN,KEY_S]:book=(book+5)%40
		elif k in [KEY_UP,KEY_W]:book=posmod(book-5,40)
		elif left:
			for i in 40:
				if cell(i).has_point(ev.position):
					if i==book:ok=true
					book=i
		if ok and book<run.wins:play_story(book,0,true)
	elif mode=="map":
		if back or ok or left or k in [KEY_TAB,KEY_M]:screen("battle")
	elif mode=="help":
		if back or ok or left:screen(last)
	elif mode in ["camp","lost","pause"] and k==KEY_H:
		run.danger=(run.danger+1)%3
		sound.fx("klik")
		save()
	elif mode=="camp" and k in [KEY_M,KEY_TAB]:open_book()
	elif not options().is_empty():
		if back:
			match mode:
				"roles":screen("title")
				"camp":screen("roles",role)
				"hunt","confirm","lost","loot","finish":camp()
				"pause":screen("battle")
		elif k in [KEY_UP,KEY_LEFT,KEY_A,KEY_W,KEY_DOWN,KEY_RIGHT,KEY_D,KEY_S]:
			var delta=1 if k in [KEY_RIGHT,KEY_DOWN,KEY_D,KEY_S] else -1
			sel=posmod(sel+delta,options().size())
			sound.fx("klik")
		elif ok:choose(sel)
		elif left:
			for i in options().size():
				if button(i).has_point(ev.position):
					choose(i)
					break

func paragraph(s,x,y,w,size=18,c=CREAM,align=HORIZONTAL_ALIGNMENT_LEFT):
	draw_multiline_string(ThemeDB.fallback_font,Vector2(x,y),s,align,w,size,-1,c)

func hero_name():
	return NAMES[role] if run.wins>=25 else "Pengembara"

func avatar(index,p,direction,step,mag=1.0,mod=Color.WHITE):
	var dir=1 if abs(direction.x)>.61 else (0 if direction.y>=0 else 2)
	pic("hero%d%d%d"%[index,dir,step],p,mod,direction.x<0,Vector2.ONE*mag)

func motes(index,t):
	for i in 55:
		var x=fposmod(i*139-t*(6+i%8),500)-10
		var y=fposmod(i*193+t*(6+i%5)*(-1 if index in [0,3,4,7] else 1),270)
		var col=WEATHER[index]
		if i%5==0:glow(Vector2(x,y),7,Color(col,.42))
		if index==1:draw_line(Vector2(x,y),Vector2(x-2,y+8),Color(col,.66))
		else:rect(x,y,2,1+i%2,Color(col,.72))

func backdrop(index,t):
	draw_set_transform(Vector2.ZERO,0,Vector2(2,2))
	draw_texture(texture("langit"+str(index)),Vector2(-36+round(22*sin(t*.13)),0))
	for j in 7:
		var p=Vector2(fposmod(t*(11+j)+j*147,550)-32,50+sin(t+j)*7+j*7)
		var a=sin(t*7+j)*2
		draw_polyline(PackedVector2Array([p+Vector2(-4,a),p+Vector2(0,1),p+Vector2(4,a)]),NIGHT,1)
	draw_texture(texture("tepi"+str(index)),Vector2(-42+round(33*sin(t*.13)),0))

func cinematic():
	var t=movie_time
	var kind=movie[shot][2]
	var c=TINT[role]
	var m=1.0-pow(1-minf(t/3.35,1.0),3)
	var walk_t=minf(1,t/3.5)
	var off=ep*.73+shot+cut
	backdrop(region,t+off)
	if kind==3:rect(0,0,480,270,Color("2116307a"))
	var x=66+94*m
	var rival=ep%5==4 and kind!=3
	var npc="kirana"
	if ep in [3,6,10,12,15,16,19,20,21,27,28,32,36]:npc="sari"
	if ep in [2,4,8,11,14,17,18,22,23,25,26,30,33,34,35,38]:npc="p00"
	var step=int(t*8)%4 if walk_t<.82 else 0
	var y=180
	if kind==0:
		avatar(role,Vector2(x,y),Vector2.RIGHT,step,1.64)
		pic("lampu",Vector2(48,178),Color.WHITE,false,Vector2(1.6,1.6))
		glow(Vector2(48,131),45,Color("ffbe5790"))
		if rival:
			pic("raja"+str(region),Vector2(348,175+sin(t*3)*4),Color(1,1,1,m),true,Vector2.ONE*1.44)
		else:
			pic(npc,Vector2(376-60*m,180),Color.WHITE,true,Vector2.ONE*1.57)
			var p=Vector2(244,145+sin(3*t)*5)
			glow(p-Vector2(0,16),39,Color(WEATHER[region],.68))
			pic("relik"+str(RELIC[ep]),p,Color.WHITE,false,Vector2.ONE*.68)
		if ep==0:
			avatar(role,Vector2(232,184),Vector2.LEFT,0,1.6,Color(1,1,1,(1-m)*.6))
	elif kind==1:
		var z=minf(1,t/2.35)
		var at=Vector2(236,138-34*sin(PI*z))
		if ep not in [5,7,8,9,20,21,22]:pic("altar",Vector2(240,182),Color.WHITE,false,Vector2.ONE*1.35)
		avatar(role,Vector2(125+43*m,180),Vector2.RIGHT,step,1.77)
		if rival:
			pic("raja"+str(region),Vector2(391-48*m,180-abs(sin(t*2))*12),Color.WHITE,true,Vector2.ONE*1.52)
		else:pic(npc,Vector2(340-22*m,180),Color.WHITE,true,Vector2.ONE*1.66)
		for j in 16:
			var a=t*1.7+j*TAU/16
			diamond(at+Vector2(cos(a)*60,sin(a)*25)*(1.25-.5*m),2,CREAM)
		glow(at,62+11*sin(t*4),Color(WEATHER[region],.88))
		pic("relik"+str(RELIC[ep]),at+Vector2(0,18),Color.WHITE,false,Vector2.ONE*(.8+.09*sin(t*2)))
		draw_arc(at,76*fposmod(t*.55,1),0,TAU,40,Color(WEATHER[region],1-fposmod(t*.55,1)),1.5)
	elif kind==2 or kind==4:
		var pos1=Vector2(138+54*m,y)
		avatar(role,pos1,Vector2.RIGHT,step,1.66)
		pic("kirana",Vector2(112+25*m,180),Color.WHITE,false,Vector2.ONE*1.4)
		if rival and kind==2:
			pic("raja"+str(region),Vector2(336,169+60*m),Color(1,.82,.56,1-m),false,Vector2.ONE*1.4)
		else:pic("lampu",Vector2(328,179),Color.WHITE,false,Vector2.ONE*1.47)
		for i in 13:
			var v=fposmod(t*.13+i*.057,1)
			var p=Vector2(251+sin(i*3.2+t)*145*v,164-v*154)
			glow(p,22,Color("ffb33266"))
			diamond(p,4,GOLD)
			diamond(p,2,CREAM)
		if kind==4:
			for i in 38:
				var u=Vector2.from_angle(i*2.39)
				diamond(Vector2(322,91)+u*fposmod(t*38+i%3*5,60),2,c)
	else:
		# Memory vignette, weapon, flying fragments and double exposure
		for i in 16:
			var v=fposmod(t*.36+i/16.0,1)
			var p=Vector2(318,106)+Vector2.from_angle(i*2.4+t)*v*114
			diamond(p,2+3*v,Color(c,1-v))
		pic("wajah"+str(role),Vector2(112+21*m,192),Color.WHITE,false,Vector2.ONE*1.42)
		var pt=Vector2(322,104+sin(t*2)*6)
		glow(pt,94,Color(c,.69))
		for i in 3:
			var a=t*(.4+i*.25)
			draw_arc(pt,40+i*9,a+i*2,a+i*2+4,46,c,1.4)
		var rot=.34*sin(t)
		draw_set_transform(pt*2,rot,Vector2.ONE*2)
		match role:
			0:
				for s in [-1,1]:
					draw_line(Vector2(-18*s,-24),Vector2(18*s,24),CREAM,5)
					draw_line(Vector2(4*s,21),Vector2(22*s,8),GOLD,4)
			1:
				draw_colored_polygon(PackedVector2Array([Vector2(-23,-24),Vector2(23,-24),Vector2(19,12),Vector2(0,32),Vector2(-19,12)]),CREAM)
				diamond(Vector2.ZERO,21,c)
				diamond(Vector2.ZERO,10,NIGHT)
			2:pic("batujiwa",Vector2(0,27),Color.WHITE,false,Vector2.ONE*2)
			3:
				draw_arc(Vector2(-9,0),31,-1.6,1.6,30,GOLD,4)
				draw_line(Vector2(-9,-30),Vector2(-9,31),CREAM,1)
				draw_line(Vector2(-26,0),Vector2(30,0),CREAM,3)
				diamond(Vector2(28,0),5,CREAM)
	draw_set_transform(Vector2.ZERO,0,Vector2(2,2))
	story_action(kind,t)
	motes(region,t)
	draw_set_transform(Vector2.ZERO)
	rect(0,0,960,47,Color("111329"))
	text("EPISODE  %02d     /     %s"%[ep+1,PLACE[region].to_upper()],34,31,16,GOLD)
	text(script_data[ep][0],931,32,20,CREAM,2)
	rect(0,363,960,177,Color("121326fa"))
	rect(0,363,960,2,WEATHER[region])
	diamond(Vector2(50,394),8,c)
	text(movie[shot][0],72,401,21,c)
	var s=movie[shot][1]
	paragraph(s.substr(0,mini(s.length(),int(54*t))),43,438,872,20)
	text("Esc   Lewati",44,521,15,PALE)
	text("E   "+("Lanjut" if shot+1<movie.size() or replay or cut>=2 else "Bertarung")+"   ›",914,521,17,GOLD,2)
	for j in movie.size(): rect(454+29*j,514,22,3,c if shot==j else Color("625672"))

func title():
	draw_set_transform(Vector2.ZERO,0,Vector2(2,2))
	draw_texture(texture("senja"),Vector2.ZERO)
	motes(0,clock)
	pic("logo",Vector2(126,108+sin(clock*2)),Color.WHITE,false,Vector2.ONE*.91)
	draw_set_transform(Vector2.ZERO)
	text("II    /    JEJAK TANPA NAMA",250,256,22,GOLD,1,5)
	text("F   Layar penuh      V   "+("Suara mati" if sound.muted else "Suara aktif")+"      F1   Lisensi",30,513,15,PALE,0,4)

func role_screen():
	backdrop(7,clock)
	motes(7,clock)
	draw_set_transform(Vector2.ZERO)
	rect(0,0,960,540,Color("0d1022bd"))
	text("JEJAK TANPA NAMA    /    EMPAT TAKDIR",480,37,15,GOLD,1)
	text("Pilih pengembaramu",480,83,34,CREAM,1)
	for i in 4:
		var posx=button(i).position.x
		var x=posx+107
		var y=118-(7 if sel==i else 0)
		var c=TINT[i]
		frame(posx,y,215,325,c if sel==i else Color("666585"),Color("191b31"))
		rect(posx+5,y+6,205,136,Color(c,.10))
		glow(Vector2(x,y+77),96,Color(c,.44 if sel==i else .20))
		for j in 9:diamond(Vector2(x+sin(j*4+clock*.18)*83,y+14+fposmod(j*33-clock*11,118)),2,c)
		pic("wajah"+str(i),Vector2(x,y+142),Color.WHITE if sel==i else Color(.84,.84,.91),false,Vector2.ONE*(1.26 if sel==i else 1.13))
		rect(posx+6,y+142,203,2,c)
		text(ROLES[i],x,y+177,24,c,1)
		text(STYLE[i],x,y+203,16,CREAM,1)
		text(SKILL[i],x,y+225,16,PALE,1)
		var p=profiles[i]
		text("Cerita baru" if p.is_empty() else ("Tamat" if p.ending>=0 else "Ep. %02d"%(p.ep+1))+"   •   Lv. "+str(p.lv),x,y+265,16,GOLD,1)
		if sel==i:
			rect(x-85,y+279,170,34,c)
			text("Mulai" if p.is_empty() else "Lanjutkan",x,y+302,17,NIGHT,1)
		else:diamond(Vector2(x,y+295),6,c)
	text(HOOK[sel],480,478,18,CREAM,1)
	text("←  →   Pilih role           Enter   Main           Esc   Kembali",480,515,16,PALE,1)

func panel_buttons():
	for i in options().size():
		var b=button(i)
		var p=b.position
		var s=b.size
		var on=sel==i
		frame(p.x,p.y,s.x,s.y,CREAM if on else Color("9a806d"),GOLD if on else Color("191930f7"))
		if on:
			diamond(p+Vector2(21,22),6,Color("843d31"))
			diamond(p+Vector2(s.x-21,22),6,Color("843d31"))
		text(options()[i],b.get_center().x,p.y+29,19,NIGHT if on else CREAM,1)

func camp_screen():
	backdrop(region,clock)
	motes(region,clock)
	draw_set_transform(Vector2.ZERO)
	rect(0,0,960,540,Color("0b102454"))
	frame(36,40,466,457,Color("99785f"))
	var c=TINT[role]
	rect(42,46,454,154,Color(c,.12))
	glow(Vector2(133,138),106,Color(c,.4))
	pic("wajah"+str(role),Vector2(123,199),Color.WHITE,false,Vector2.ONE*1.36)
	text(hero_name(),212,90,26,CREAM)
	text(ROLES[role]+"    /    Lv. "+str(run.lv),212,124,19,c)
	rect(213,142,249,7,NIGHT)
	rect(213,142,249*run.xp/100.0,7,c)
	text("%d / 100 XP    •    %d emas"%[run.xp,run.gold],212,176,17,GOLD)
	text("EP. %02d   /   %s"%[ep+1,PLACE[region].to_upper()],64,238,16,GOLD)
	text(script_data[ep][0],64,273,23)
	text("Tamat" if run.ending>=0 else "Anjuran Lv. %d    •    "%recommended()+["Awal episode","Tahap kedua","Penutup"][run.phase],64,304,16,PALE)
	rect(64,324,410,1,Color("4c4654"))
	text("Perlengkapan +%d    •    %d HP"%[run.gear,max_hp()],64,359,18,TEAL)
	text("Biaya tempa   %d emas"%price() if run.gear<20 else "Perlengkapan maksimum",64,386,16,PALE)
	paragraph("L    "+SKILL[role]+"    /    "+SPECIAL[role],64,431,402,16,CREAM)
	text("KEMAH   /   "+str(run.wins)+" DARI 40 EPISODE",728,72,19,CREAM,1,4)
	text("H   Kesulitan   •   "+DANGER[run.danger],728,486,17,GOLD,1,4)

func cell(i):
	return Rect2(61+int(i%5)*82,118+int(i/5)*43,73,35)

func journal():
	frame(30,32,900,476)
	text("Jurnal perjalanan",61,86,28,GOLD)
	for i in 40:
		var b=cell(i)
		var c=GOLD if i==book else (Color("225353") if i<run.wins else Color("30304a"))
		draw_rect(b,c)
		text("%02d"%(i+1),b.get_center().x,b.position.y+24,17,NIGHT if i==book else (TEAL if i<run.wins else PALE),1)
	text("EPISODE  %02d     /     %s"%[book+1,PLACE[int(book/5)]],506,147,17,TEAL)
	text(script_data[book][0],506,189,23)
	if book<run.wins:
		paragraph(script_data[book][3],506,235,382,18)
		text("Enter   Putar ulang adegan",506,400,18,GOLD)
	else:text("Selesaikan untuk membuka adegan.",506,248,17,PALE)
	text("Panah   Pilih episode       Esc   Kembali",60,484,16,PALE)

func overlay():
	rect(0,0,960,540,Color("0b0d21b9"))
	if mode=="help":
		frame(70,30,820,480)
		text("Cara bermain",480,83,28,GOLD,1)
		for i in GUIDE.size():
			text(GUIDE[i][0],105,134+i*36,17,TEAL)
			text(GUIDE[i][1],298,134+i*36,16)
		text("Enter / Esc   Kembali",480,483,17,GOLD,1)
	elif mode=="book":journal()
	elif mode=="map":draw_map()
	elif mode in ["pause","hunt"]:
		frame(191,66,578,407)
		text("Berburu monster" if mode=="hunt" else "Jeda",480,126,29,GOLD,1)
		text(["2 gelombang   •   Bonus 84 XP dan 60 emas","Elite Lv. %d   •   Bonus 130 XP dan 100 emas"%(run.lv+1),"Bos Lv. %d   •   Bonus 210 XP dan 155 emas"%(run.lv+4),"Kembali ke kemah"][sel] if mode=="hunt" else "Ke kemah akan mengulang tahap ini. XP tetap tersimpan.",480,167,17,CREAM,1)
	else:
		frame(154,72,652,396)
		var heading=""
		var desc=""
		var sub=""
		match mode:
			"confirm":
				heading="Ulangi cerita "+ROLES[role]+"?"
				desc="Progres role ini akan diganti dengan permainan baru."
				sub="Role lain tetap tersimpan."
			"lost":
				heading=failed_reason
				desc="Gunakan K ketika lingkaran merah hampir penuh."
				sub="XP dan emas aman. Berburu di kemah untuk naik level."
			"loot":
				heading="Perburuan berhasil"
				desc="Hadiah tambahan   %d XP dan %d emas"%[[84,130,210][difficulty],[60,100,155][difficulty]]
				sub="Lv. %d    •    %d emas"%[run.lv,run.gold]
			"choice":
				heading="Esok milikmu, "+NAMES[role]
				desc="Kau sudah ingat siapa dirimu dahulu."
				sub="Jalan mana yang akan kau pilih setelah malam ini?"
			"finish":
				heading="Tamat   /   "+NAMES[role]
				desc="40 episode   •   "+CHOICE[role][run.ending]
				sub="Lv. %d    •    %d monster    •    %d perburuan"%[run.lv,run.kills,run.hunts]
		diamond(Vector2(480,126),18,GOLD)
		diamond(Vector2(480,126),10,RED if mode=="lost" else TEAL)
		text(heading,480,192,29,RED if mode=="lost" else GOLD,1)
		text(desc,480,239,18,CREAM,1)
		text(sub,480,274,17,PALE,1)

func scenery():
	draw_texture(texture("medan"+str(region)),Vector2.ZERO)
	for i in 22:
		var x=13+i*34
		var p=Vector2(x,68+int(8*sin(i*1.7)))
		if region in [1,3,4,5,7]:
			var deco=["altar","lampu","batu","semak"][(i*3+ep)%4]
			pic(deco,p,Color(.83,.92,1))
			if deco=="lampu":glow(p-Vector2(0,30),28,Color("fff25166"))
		else:pic("tree"+str([1,2,4,2,5,4,5,3][region]),p)
		pic(["semak","batu","pagar","lampu"][(i+ep)%4],Vector2(x,393+int(7*cos(i))))
	for x in [17,706]:
		for i in 8:
			var p=Vector2(x,116+i*38)
			pic("lampu" if i%3==0 else "batu",p)
	if task==1:
		for p in seals:
			glow(p-Vector2(0,15),39,Color("39ede5aa"))
			draw_arc(p,32,0,TAU,34,TEAL,1)
			pic("batujiwa",p-Vector2(0,sin(clock*3)*4))
	if task in [2,3]:
		if task==3:draw_arc(beacon,99,0,TAU,48,Color("70ffbf88"),1.4)
		glow(beacon-Vector2(0,19),40,Color("ffd448b4"))
		pic("lampu" if task==2 else "kirana",beacon)
		rect(beacon.x-21,beacon.y-57,42,5,NIGHT)
		rect(beacon.x-20,beacon.y-56,40.0*maxi(0,beacon_hp)/100,3,TEAL)

func warning(e):
	if e.wind<=0:return
	var prog=1.0-e.wind/e.duration
	var p=e.p
	var big=e.kind==5
	if e.move in [0,4,3]:
		var at=p if e.move==3 else e.lock
		var rad=44 if e.move==3 else (66 if big else (44 if e.move==4 else 31))
		draw_circle(at,rad,Color("f02b4e66"))
		draw_arc(at,rad,0,TAU,44,RED,2)
		draw_arc(at,rad*prog,0,TAU,44,CREAM,1.6)
		if e.move==3:
			for i in 10:diamond(at+Vector2.from_angle(TAU*i/10)*rad,3,GOLD)
	else:
		var end=p+p.direction_to(e.lock)*(151 if e.move==2 else 192)
		draw_line(p,end,Color("ff303d60"),38 if e.move==2 else 5)
		draw_line(p,p.lerp(end,prog),RED,2)

func actor(e):
	var big=e.kind==5
	var p=e.p
	var step=int(7*elapsed+e.seed)%4
	var key="raja"+str(region) if big else ("lumut"+str(step) if e.kind==0 else ("sayap"+str(step) if e.kind==1 else "iblis"+str((e.kind+region)%8)))
	var w=29 if big else (17 if e.elite else 12)
	shadow(p,w)
	var tint=Color.WHITE
	if e.hurt>0:tint=Color(2.6,1.85,1.65)
	elif e.slow>0:tint=Color(.55,1.4,1.6)
	elif e.wind>0:tint=Color(1.6,.68,.61)
	elif e.elite and not big:tint=Color(1.68,1.12,.68)
	if big and (p.y>pos.y and p.y-pos.y<92 and abs(p.x-pos.x)<49):tint.a=.63
	var scale_m=1.28 if e.elite and not big else 1.0
	if e.wind>0:scale_m+=sin(clock*32)*.035
	var hover=(5+sin(elapsed*4)*4 if big or e.kind==1 else abs(sin(elapsed*6+e.seed))*3)
	pic(key,p-Vector2(0,hover),tint,pos.x<p.x,Vector2.ONE*scale_m)
	if not big:
		var y=p.y-texture(key).get_height()*scale_m-11
		rect(p.x-15,y,30,4,NIGHT)
		rect(p.x-14,y+1,28.0*e.hp/e.max,2,GOLD if e.elite else RED)
		if e.elite:
			for i in range(-1,2):diamond(Vector2(p.x+i*5,y-5-3*(1-abs(i))),4,GOLD)

func player():
	var c=TINT[role]
	shadow(pos,13)
	if dash>0:
		for i in range(1,4):avatar(role,pos-face*i*9,face,1,1,Color(c,.45-i*.1))
	avatar(role,pos,face,int(gait)%4 if moving else 0,1,Color(1,1,1,.58) if guard>0 and int(guard*16)%2==0 else Color.WHITE)
	if swing>0 and role<=1:
		var pt=pos-Vector2(0,14)
		var a=face.angle()
		var b=(1.0-swing/.18)*2.55-1.275
		if combo==2:b=-b
		var rad=41 if role==0 else 53
		draw_arc(pt,rad,a-1.41,a+1.41,24,Color(c,.63),6)
		draw_arc(pt,rad,a+b-.56,a+b+.56,16,CREAM,2.5)
		draw_line(pt+face*7,pt+Vector2.from_angle(a+b)*rad,NIGHT,5)
		draw_line(pt+face*9,pt+Vector2.from_angle(a+b)*rad,CREAM,3)

func field():
	world_transform()
	scenery()
	for z in zones:
		var f=1.0-z[3]/z[4]
		draw_circle(z[0],z[1],Color(z[2],.24))
		draw_arc(z[0],z[1]*f,0,TAU,42,CREAM,2)
		draw_arc(z[0],z[1],0,TAU,42,z[2],1.5)
	for e in foes:warning(e)
	var order=foes.duplicate()
	order.sort_custom(func(a,b):return a.p.y<b.p.y)
	var done=false
	for e in order:
		if not done and pos.y<e.p.y:
			player()
			done=true
		actor(e)
	if not done:player()
	for b in shots:
		var p=b.p-Vector2(0,11)
		var col=RED if b.kind==0 else TINT[role]
		glow(p,20,Color(col,.82))
		if b.kind>=3:
			var end=p-b.v.normalized()*18
			draw_line(p,end,NIGHT,4)
			draw_line(p,end,GOLD,2)
		else:draw_circle(p,6,col)
		diamond(p,4,CREAM)
	for a in sparks:rect(a[0].x,a[0].y,2.4,2.4,a[3])
	draw_set_transform(Vector2.ZERO,0,Vector2(2,2))
	motes(region,elapsed)
	draw_set_transform(Vector2.ZERO)
	for a in notes:
		var p=(a[0]-cam)*2
		text(a[1],p.x,p.y,16,a[2],1,4)
	hud()

func direction_marker(at,c):
	var p=(at-cam)*2
	if Rect2(32,97,896,348).has_point(p):return
	var q=p.clamp(Vector2(38,114),Vector2(922,431))
	var v=(p-q).normalized()
	var u=v.orthogonal()
	draw_circle(q,15,NIGHT)
	draw_colored_polygon(PackedVector2Array([q+v*11,q-v*7+u*8,q-v*5,q-v*7-u*8]),c)

func objective():
	match task:
		0:return "Gelombang %d / 2   •   %d musuh"%[waves,foes.size()]
		1:return "Segel %d / 3   •   %d musuh"%[3-seals.size(),foes.size()]
		2:return "Lentera %d%%   •   Gelombang %d / 3"%[maxi(0,beacon_hp),waves]
		3:return "Kirana %d%%   •   %d m lagi"%[maxi(0,beacon_hp),ceili((581-beacon.x)/5.0)]
		4:return "Sisa %d musuh"%foes.size()
		_:return BOSS[region]

func hud():
	var c=TINT[role]
	frame(18,15,291,74,c)
	pic("wajah"+str(role),Vector2(55,82),Color.WHITE,false,Vector2.ONE*.55)
	text(ROLES[role],94,42,18,c)
	text("Lv. "+str(run.lv),290,42,16,CREAM,2)
	rect(94,51,197,17,Color("51213b"))
	rect(94,51,197.0*hp/max_hp(),17,Color("d44359"))
	rect(94,51,197.0*hp/max_hp(),4,RED)
	text("%d / %d"%[hp,max_hp()],192,65,14,CREAM,1,2)
	rect(94,75,197,5,Color("3c4154"))
	rect(94,75,1.97*run.xp,5,TEAL)
	if task==5 and boss!=null:
		frame(346,15,595,74,RED)
		text(BOSS[region]+"   •   Lv. "+str(enemy_lv),364,44,18)
		text("%d / %d"%[boss.hp,boss.max],921,44,16,RED,2)
		rect(365,59,555,12,Color("3f2434"))
		rect(365,59,555.0*boss.hp/boss.max,12,RED)
	else:
		frame(586,15,356,74)
		text(("Perburuan" if trial else "Ep. %02d  ·  %d/2"%[ep+1,phase+1])+"    "+TASKS[task],603,44,17,GOLD)
		text(objective(),603,73,17)
		text("M   Peta       Esc   Jeda",922,114,15,CREAM,2,4)
	if task==1:
		for p in seals:
			direction_marker(p,TEAL)
			if pos.distance_to(p)<38:text("E   Pulihkan segel",480,437,19,TEAL,1,5)
	if task in [2,3]:
		direction_marker(beacon,TEAL)
		if task==3 and pos.distance_to(beacon)>=100 and beacon.x<580:text("Dekati Kirana",480,436,18,TEAL,1,4)
	for e in foes:direction_marker(e.p,RED)
	frame(18,477,126,46)
	pic("obat",Vector2(43,516),Color.WHITE,false,Vector2.ONE*1.2)
	text("Q   × "+str(pots),65,507,18)
	var keys=[["J",STYLE[role],hit_cd,.5],["K","Elak",dodge_cd,1.05],["L",SKILL[role],skill_cd,[3.3,4.5,5.4,3.9][role]]]
	for i in 3:
		var a=keys[i]
		var x=[385,578,716][i]
		var w=[183,128,225][i]
		frame(x,477,w,46)
		rect(x+10,488,26,24,c if a[2]<=0 else PALE)
		text(a[0],x+23,506,16,NIGHT,1)
		text(a[1],x+46,506,16)
		if a[2]>0:rect(x+6,515,(w-12)*clampf(1-a[2]/a[3],0,1),4,TEAL)

func draw_map():
	frame(105,40,750,458)
	text("Peta    /    "+PLACE[region],143,92,25,GOLD)
	text("Lv. "+str(enemy_lv),809,91,18,RED,2)
	var org=Vector2(228,109)
	draw_texture_rect(texture("medan"+str(region)),Rect2(org,Vector2(504,297)),false,Color(.65,.66,.69))
	for e in foes:diamond(org+e.p*.70,8,RED)
	if task==1:
		for p in seals:diamond(org+p*.70,8,TEAL)
	if task in [2,3]:diamond(org+beacon*.7,9,TEAL)
	diamond(org+pos*.70,10,NIGHT)
	diamond(org+pos*.70,7,CREAM)
	text(instruction(),480,440,18,CREAM,1)
	text("Putih   Kamu      Merah   Musuh      Hijau   Sasaran      M   Tutup",480,476,16,PALE,1)

func _draw():
	match mode:
		"title":title()
		"roles":role_screen()
		"story":cinematic()
		"camp":camp_screen()
		"village","visit":draw_village()
		"battle":field()
		"pause","lost","map":
			field()
			overlay()
		_:
			backdrop(region,clock)
			draw_set_transform(Vector2.ZERO)
			overlay()
	if mode!="roles":panel_buttons()
	if mode in ["lost","pause"]:text("H   Kesulitan   •   "+DANGER[run.danger],480,506,18,GOLD,1,4)
	if info_timer>0 and mode in ["battle","camp"]:
		text(banner,480,408 if mode=="battle" else 526,18,GOLD,1,5)
	if writing_error:text("Penyimpanan gagal. Periksa ruang disk.",480,28,17,RED,1,4)
	elif saved_flash>0 and mode=="battle":text("Tersimpan",26,114,15,CREAM,0,4)
	if fade>0:rect(0,0,960,540,Color(.055,.069,.12,minf(1,fade/.32)))

func village():
	pos=Vector2(308,255)
	face=Vector2.DOWN
	guard=0
	dash=0
	swing=0
	screen("village")
	village_update(0)

func can_walk(p):
	for w in walls:
		if w.has_point(p):return false
	return true

func village_update(dt):
	var v=movement()
	moving=v!=Vector2.ZERO
	if moving:
		gait+=dt*10
		face=v
		for d in [Vector2(v.x,0),Vector2(0,v.y)]:
			var future=pos+d*115*dt
			if can_walk(future):pos=future.clamp(Vector2(20,86),Vector2(780,429))
	cam=(pos-Vector2(240,161)).clamp(Vector2.ZERO,Vector2(320,210)).round()

func village_talk():
	var j=run.home
	var available=j<=region and j<8
	if available and run.favor==1 and pos.distance_to(PLACES[j])<39:
		run.favor=2
		village_speaker="Titipan ditemukan"
		village_msg="Kau menemukan "+KEEPSAKES[j]+". Bawa ke Nyi Sari di depan lentera desa."
		save()
	elif pos.distance_to(HOME_SARI)<39:
		village_speaker="Nyi Sari"
		if not available:village_msg="Semua titipan sudah sampai. Terima kasih sudah menyusuri jalan-jalan ini bersamaku." if j==8 else "Titipan lainnya akan datang saat kau tiba di wilayah berikutnya. Temui aku lagi nanti."
		elif run.favor==2:
			village_msg=MEMORIES[j]+"   (+80 XP, +70 emas)"
			award(80,70)
			run.home+=1
			run.favor=0
			save()
		else:
			run.favor=1
			village_msg="Bisakah kau mencari "+KEEPSAKES[j]+"? Terakhir kulihat "+HINT[j]+". Tekan E untuk mengambilnya lalu bawakan kepadaku."
			save()
	elif pos.distance_to(HOME_AYU)<39:
		village_speaker="Ayu"
		village_msg=["Lompati musuh dengan L dan segera berbalik menyerang. Kau kebal sebentar setelah melompat.","Jurus L memulihkan nyawamu untuk tiap musuh yang kena. Tunggu sampai mereka mengepungmu.","Cari musuh yang berkelompok. Bola sihir akan meledak dan L bisa membekukan seluruh kawanan.","Dari dekat, beberapa anak panah jurus L bisa mengenai musuh yang sama. Sesudahnya, cepat mengelak."][role]
	else:return
	sound.fx("ambil")
	screen("visit")

func draw_village():
	world_transform()
	draw_texture(texture("map0"),Vector2.ZERO)
	var props=[]
	for prop in village_map.props:props.append([prop[0],Vector2(prop[1],prop[2])])
	props.append(["sari",HOME_SARI])
	props.append(["ayu",HOME_AYU])
	props.append(["hero",pos])
	props.sort_custom(func(a,b):return a[1].y<b[1].y)
	for a in props:
		var n=a[0]
		var p=a[1]
		if not Rect2(cam-Vector2(74,16),Vector2(630,390)).has_point(p):continue
		if n=="hero":player()
		else:
			var c=Color.WHITE
			if n!="sari" and n!="ayu" and pos.y<p.y and abs(p.x-pos.x)<texture(n).get_width()*.6 and p.y-pos.y<texture(n).get_height()+23:c.a=.42
			pic(n,p,c)
	if run.favor==1:
		var pt=PLACES[run.home]
		glow(pt-Vector2(0,9),31,Color("ffd25aa6"))
		pic("api",pt-Vector2(0,3*sin(clock*3)))
	draw_set_transform(Vector2.ZERO)
	for a in [["Nyi Sari",HOME_SARI],["Ayu",HOME_AYU]]:
		var at=(a[1]-cam)*2
		text(a[0],at.x,at.y-85,16,GOLD,1,4)
	if mode=="visit":
		frame(55,351,850,162)
		text(village_speaker,83,389,20,GOLD)
		paragraph(village_msg,83,424,780,17)
		text("E   Lanjut",874,492,15,TEAL,2)
	else:
		var goal="Temui Nyi Sari"
		if run.favor==1:
			goal="Cari "+KEEPSAKES[run.home]
			direction_marker(PLACES[run.home],GOLD)
		elif run.home>region:goal="Titipan selesai"
		else:direction_marker(HOME_SARI,GOLD)
		frame(25,17,340,69)
		text("Kemuning   /   Titipan %d dari 8"%run.home,43,45,17,GOLD)
		text(goal,43,72,17,CREAM)
		text("E   Bicara / ambil          Esc   Kembali ke kemah",480,510,18,CREAM,1,5)

func story_action(kind,t):
	var z=fposmod(t/3.7,1.0)
	if ep==0 and kind==3:
		for j in 54:
			var p=Vector2(fposmod(j*103-t*55,490),fposmod(j*89+t*120,180))
			draw_line(p,p+Vector2(-3,7),Color("b6e6ff70"),1)
		if role==1 or role==2:
			var h=clampf(t/2.7,0,1)
			for x in range(0,480,3):
				var y=185-(18+4*sin(x*.08+t*4)+7*cos(x*.04-t*2))*h
				rect(x,y,3,186-y,Color("4765a6aa"))
				rect(x,y,3,2,TEAL)
		if role==3 or role==0:
			for j in range(2 if role==0 else 1):
				var x=510-clampf((t-.6-j*.38)*1.12,0,1)*346
				var pt=Vector2(x,120-j*34)
				if t<1.6+j*.38:
					draw_line(pt,pt+Vector2(69,0),GOLD,2)
					diamond(pt,5,CREAM)
				elif t<2.3+j*.38:glow(Vector2(160,pt.y),48,Color(TINT[role],.9))
	if kind==3:return
	if region in [1,4] or ep==13:
		for i in 27:
			var xx=190+sin(i*59)*270
			var yy=fposmod(i*79-29*t,192)
			draw_arc(Vector2(xx,yy),1+i%4,0,TAU,12,Color("c1ffff88"),1)
		if region==1 and kind==2:pic("relik1",Vector2(426-z*169,172+sin(5*t)*3))
	elif region==2:
		for i in 11:rect(fposmod(t*23+i*181,620)-140,93+i*8,147,11,Color("ffdbf11a"))
	elif region==3:
		for j in 47:
			var v=fposmod(t*.47+j*.13,1)
			diamond(Vector2(241+v*sin(j*23)*219,182-v*95),2,Color(GOLD,1-v))
	elif region==5:
		for j in 4:pic("relik5",Vector2(53+j*124,69+sin(t+j)*11),Color(1,1,1,.68),false,Vector2.ONE*.44)
	elif region==6:
		var anchor=Vector2(306+42*sin(t*.7),74+sin(t*1.7)*13)
		draw_line(anchor,Vector2(435,181),Color("fff4ccc5"),1)
		pic("relik6",anchor+Vector2(0,11),Color.WHITE,false,Vector2.ONE*.61)
	elif region==7 and kind==0:
		for j in 3:
			var p=Vector2(371,90)
			var v=fposmod(j*.33+t*.46,1)
			draw_arc(p,52*v,0,TAU,38,Color(GOLD,1-v),1.5)
		pic("relik7",Vector2(371+sin(t*3)*6,106),Color.WHITE,false,Vector2.ONE*.78)
	if kind==2 and ep%5==4:
		for i in 17:
			var v=fposmod(i*.5+t*.35,1)
			diamond(Vector2(335+sin(i*5)*v*74,158-v*99),2,Color(CREAM,1-v))
