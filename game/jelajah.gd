extends "res://dunia.gd"

# Koordinat dunia selalu dalam piksel, termasuk ketika kamera melintasi batas wilayah.
const SIZE=Vector2(3600,2400)
const TILE=Vector2(1200,800)
const NAMES_MAP=["Kemuning","Muara Nila","Bukit Seruni","Dapur Gunung","Balai Salin","Kota Topeng","Tangga Awan","Menara Merah","Pusaran Sunyi"]
const LEVELS=[1,10,20,30,40,50,60,70,85]
const SKY=[Color("11153600"),Color("25165220"),Color("14144953"),Color("27113c28")]
const TIME_NAMES=["Siang","Senja","Malam","Fajar"]
const MAP_TOP=Vector2(32,32)
const MAP_SIZE=Vector2(720,480)
const ORIGINS=[Vector2.ZERO,Vector2(1200,0),Vector2(2400,0),Vector2(2400,800),Vector2(2400,1600),Vector2(1200,1600),Vector2(0,1600),Vector2(0,800),Vector2(1200,800)]
const SAVE_DEFAULTS={"wx":323,"wy":276,"way":1,"loot":0,"crowns":0,"seeds":0,"sun":0,"homepos":0,"fieldhp":-1,"stock":-1,"prologue":1,"herbs":0,"potions":0,"favor":0,"home":0,"danger":1}
var tiles=[]
var landmarks=[]
var sites=[]
var caches=[]
var plants=[]
var nests=[]
var wardens=[]
var cooldowns={}
var atlas_cursor=0
var atlas_origin="wild"
var pin=Vector2.ZERO
var sector=0
var update_save=0.0
var patrol_time=0.0
var day=0.0
var night=false
var prompt=""
var focus=""
var wild_loaded=false
var wild_lost=false
var combat_lock=0.0
var region_cd=0.0
var region_banner=""
var target_ref=null

func dmg():
	return super()*(1.0+.01*bit_count(run.get("crowns",0)))

func _ready():
	super()
	var data=JSON.parse_string(FileAccess.get_file_as_string("res://atlas/bumi.json"))
	tiles.resize(9)
	landmarks.resize(40)
	sites.resize(9)
	caches.resize(18)
	plants.resize(27)
	wardens.resize(9)
	for row in data:
		var i=int(row.id)
		var origin=ORIGINS[i]
		var chunk={"num":i,"origin":origin,"blocks":[],"props":[]}
		for b in row.blocks:
			chunk.blocks.append(Rect2(origin+Vector2(b[0],b[1]),Vector2(b[2],b[3])).grow(3))
		for a in row.props:chunk.props.append([a[0],origin+Vector2(a[1],a[2])])
		if i==0:
			chunk.props.append(["sari",HOME_SARI])
			chunk.props.append(["ayu",HOME_AYU])
		for j in 5:
			if i<8:landmarks[i*5+j]=origin+point(row.markers[j])
		for j in 2:caches[i*2+j]=origin+point(row.chests[j])
		for j in 3:plants[i*3+j]=origin+point(row.flowers[j])
		sites[i]=origin+point(row.hearth)
		wardens[i]=origin+point(row.elite)
		for j in 6:
			var p=origin+point(row.mobs[j])
			nests.append([p,i,(j+i)%5,false])
			nests.append([p+Vector2(31,23),i,(j+i+2)%5,false])
		nests.append([wardens[i],i,5,true])
		tiles[int(origin.y/800)*3+int(origin.x/1200)]=chunk
	for n in ["peta","peti0","peti1","gerbang","arah","warung","roda","crystal0","crystal1","crystal2"]:
		art[n]=atlas_texture(n)

func atlas_texture(n):
	var file="res://atlas/"+n+".png"
	if ResourceLoader.exists(file):return load(file)
	var img=Image.new()
	img.load_png_from_buffer(FileAccess.get_file_as_bytes(file))
	return ImageTexture.create_from_image(img)

func point(pair):
	return Vector2(pair[0],pair[1])

func chunk_at(p):
	return tiles[clampi(int(p.y/800),0,2)*3+clampi(int(p.x/1200),0,2)]

func load_profiles():
	super()
	for p in profiles:
		if not p.is_empty():p.merge(SAVE_DEFAULTS)

func new_journey(i):
	wild_loaded=false
	cooldowns.clear()
	pin=Vector2.ZERO
	super(i)
	run.merge(SAVE_DEFAULTS)
	run.prologue=0
	save()

func _notification(what):
	if what==NOTIFICATION_WM_CLOSE_REQUEST and mode=="wild":save()
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and mode=="wild" and not tests:camp()

func save():
	if mode=="wild":
		run.wx=roundi(pos.x)
		run.wy=roundi(pos.y)
		run.stock=pots
		run.fieldhp=hp
		run.sun=int(day)
	super()

func advance_story(skip=false):
	if not replay and ep==0 and cut==0 and run.get("prologue",1)==0 and (skip or shot+1>=movie.size()):
		run.prologue=1
		save()
		enter_world()
		notice("WASD untuk berjalan   •   Tekan E di dekat Kirana")
		return
	var leave=not replay and cut==2 and ep<39 and (skip or shot+1>=movie.size())
	super(skip)
	if leave:
		run.fieldhp=max_hp()
		run.stock=[3,2,1][run.danger]
		enter_world()
		save()
		notice("Episode %02d selesai   •   Titik berikutnya ditandai emas."%ep)

func camp():
	if mode=="wild":save()
	super()

func choose(i):
	if mode=="roles":
		pin=Vector2.ZERO
		cooldowns.clear()
		wild_loaded=false
		if not profiles[i].is_empty():
			role=i
			run=profiles[i]
			if run.get("prologue",1)==0:play_story(0,0)
			else:enter_world()
			return
	if mode=="camp" and i==0:
		enter_world()
		return
	if mode=="camp" and i==5:
		open_atlas()
		return
	if mode=="lost" and wild_lost:
		wild_lost=false
		if i==0:enter_world()
		else:camp()
		return
	super(i)

func start_field(part,hunt=false):
	wild_loaded=false
	wild_lost=false
	super(part,hunt)

func enter_world():
	run.merge(SAVE_DEFAULTS)
	ep=run.ep
	trial=false
	replay=false
	task=-1
	wild_lost=false
	day=float(run.sun)
	night=period()==2
	pos=Vector2(run.wx,run.wy)
	if not walkable(pos):
		# Avoid moving the player back to the village if rounding puts a save inside a wall.
		for v in [Vector2.RIGHT,Vector2.DOWN,Vector2.LEFT,Vector2.UP]:
			if walkable(pos+v):
				pos+=v
				break
		if not walkable(pos):pos=sites[run.homepos]+Vector2(0,28)
	hp=max_hp() if run.fieldhp<1 else mini(run.fieldhp,max_hp())
	pots=[3,2,1][run.danger] if run.stock<0 else mini(run.stock,[3,2,1][run.danger])
	face=Vector2.DOWN
	update_save=0.0
	moving=false
	if not wild_loaded:guard=1.2
	shake=0
	if not wild_loaded:
		foes.clear()
		shots.clear()
		zones.clear()
		sparks.clear()
		notes.clear()
		combat_lock=0
		skill_cd=0
		dodge_cd=0
		hit_cd=0
		patrol_time=0
		boss=null
	swing=0
	dash=0
	fade=.22
	screen("wild")
	refresh_sector(true)
	sync_patrols()
	refresh_patrols()
	target_ref=null
	refresh_focus()
	world_camera()
	wild_loaded=true

func period():
	return int(day/75.0)%4

func refresh_sector(force=false):
	var next=chunk_at(pos).num
	if next!=sector or force:
		sector=next
		region=mini(sector,7)
		enemy_lv=LEVELS[sector]+(3 if night else 0)
		region_banner=NAMES_MAP[sector]+"   •   Lv. "+str(enemy_lv)
		region_cd=1.85
		if not force:save()

func walkable(p):
	if not Rect2(40,40,SIZE.x-80,SIZE.y-80).has_point(p):return false
	for b in chunk_at(p).blocks:
		if b.has_point(p):return false
	return true

func move_actor(p,v):
	if mode!="wild":return super(p,v)
	var steps=maxi(1,ceili(v.length()/6.0))
	var result=p
	for i in steps:
		var a=result+Vector2(v.x/steps,0)
		if walkable(a):result=a
		a=result+Vector2(0,v.y/steps)
		if walkable(a):result=a
	return result

func projectile_inside(p):
	if mode!="wild":return super(p)
	return walkable(p)

func world_camera():
	cam=(pos-Vector2(240,149)).clamp(Vector2.ZERO,SIZE-Vector2(480,270)).round()
	if shake>0:cam+=Vector2(randi_range(-2,2),randi_range(-2,2))

func rescale_enemy(e):
	# Keep the same fraction of health as day, night or difficulty changes.
	e.level=LEVELS[e.biome]+(4 if e.kind==5 else 0)+(3 if night else 0)
	e.elite=e.kind==5 or (e.uid%7==4 and e.biome>0) or (night and e.uid%3==0)
	var life=mob_health(e.kind,e.elite,e.level,mini(e.biome,7))
	if e.kind==5:life=int(life*(1.3 if e.biome==8 else .82))
	e.hp=clampi(ceili(float(e.hp)*life/e.max),1,life)
	e.max=life

func sync_patrols():
	for e in foes:rescale_enemy(e)

func refresh_patrols():
	var active={}
	for e in foes.duplicate():
		if e.home.distance_to(pos)>565 or (e.kind==5 and run.crowns&(1<<e.biome)):
			foes.erase(e)
		else:active[e.uid]=true
	for id in nests.size():
		var row=nests[id]
		if pos.distance_squared_to(row[0])>440*440 or active.has(id):continue
		var i=row[1]
		var king=row[3]
		if king and run.crowns&(1<<i):continue
		if cooldowns.get(id,0)>elapsed:continue
		var p=row[0]
		if not walkable(p):p+=Vector2(-30,-15)
		if not walkable(p):continue
		spawn_mob(row[2],p,king)
		var e=foes.back()
		e.merge({"uid":id,"home":p,"biome":i,"level":1,"aggro":false,"rage":false,"final":false})
		rescale_enemy(e)
		boss=null

func wound(e,amount):
	if mode!="wild":return super(e,amount)
	if e.hp<=0:return
	e.aggro=true
	combat_lock=3
	var n=roundi(amount)
	e.hp-=n
	e.hurt=.11
	floating(e.p,str(n),GOLD)
	burst(e.p,5,TINT[role])
	sound.fx("hantam")
	if e.hp>0:return
	foes.erase(e)
	cooldowns[e.uid]=elapsed+70
	burst(e.p,18,TEAL)
	run.kills+=1
	var king=e.kind==5
	var xp=145 if king else (24 if e.elite else 12)
	if not king and run.lv>e.level+12:xp=maxi(2,int(xp*.3))
	award(xp,115 if king else (14 if e.elite else 6))
	if king:
		run.crowns|=1<<e.biome
		notice("Penjaga %d/9   •   +1%% serangan permanen   •   +145 XP   +115 emas"%bit_count(run.crowns))
		sound.fx("retak")
		shake=.2
	else:floating(e.p-Vector2(0,15),"+%d XP"%xp,TEAL)
	save()

func patrols(dt):
	target_ref=null
	var quiet=pos.distance_to(sites[sector])<72 or (sector==0 and pos.distance_to(Vector2(365,253))<137)
	if quiet:shots.clear()
	for e in foes:
		var delta=e.p.distance_to(pos)
		var home_dist=e.home.distance_to(pos)
		var king=e.kind==5
		if quiet or home_dist>(296 if king else 265):
			e.aggro=false
			e.wind=0
			e.charge=0
			e.hp=minf(e.max,e.hp+dt*e.max*.075)
		elif delta<(186 if night or king else 142):e.aggro=true
		if not e.aggro:
			e.hurt-=dt
			var offset=Vector2(sin(elapsed*.7+e.seed),cos(elapsed*.54+e.seed))*(10 if king else 36)
			var to=e.home+offset
			if e.p.distance_to(to)>3:
				e.p=move_actor(e.p,e.p.direction_to(to)*dt*32)
			continue
		if delta<225:combat_lock=2.7
		var saved_lv=enemy_lv
		var saved_region=region
		enemy_lv=e.level
		region=mini(7,e.biome)
		if king:
			target_ref=e
			if e.hp<e.max*.55 and not e.rage:
				e.rage=true
				for u in [-1,0,1]:zone(pos+Vector2(68*u,0),37,RED,1.23)
			if e.hp<e.max*.25 and not e.final:
				e.final=true
				for j in 14:projectile(e.p,Vector2.from_angle(j*TAU/14)*143,23,0)
				zone(e.p,82,RED,1.2)
		ai(e,dt)
		enemy_lv=saved_lv
		region=saved_region
	if quiet:guard=maxf(.1,guard)

func wild_update(dt):
	elapsed+=dt
	day=fposmod(day+dt,300.0)
	var dark=period()==2
	if dark!=night:
		night=dark
		refresh_sector(true)
		sync_patrols()
		notice("Malam tiba. Monster lebih waspada dan lebih kuat." if dark else "Fajar tiba di "+NAMES_MAP[sector]+".")
	update_save+=dt
	patrol_time-=dt
	region_cd-=dt
	combat_lock-=dt
	guard-=dt
	dash-=dt
	hit_cd-=dt
	dodge_cd-=dt
	skill_cd-=dt
	swing-=dt
	shake-=dt
	var v=movement()
	moving=v.length()>0
	if dash>0:
		pos=move_actor(pos,face*390*dt)
		burst(pos,1,TINT[role])
	elif moving:
		gait+=11*dt
		if swing<=0:face=v
		var speed=[143,121,126,134][role]
		if combat_lock<=0:speed+=46
		pos=move_actor(pos,v*speed*dt)
	refresh_sector()
	if patrol_time<=0:
		patrol_time=.42
		refresh_patrols()
	if held(KEY_J,KEY_SPACE) or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):strike()
	patrols(dt)
	update_shots(dt)
	update_particles(dt)
	world_camera()
	refresh_focus()
	if pin!=Vector2.ZERO and pin.distance_to(pos)<29:pin=Vector2.ZERO
	if hp<=0:
		wild_lost=true
		wild_loaded=false
		failed_reason="Tumbang di "+NAMES_MAP[sector]
		var campfire=sites[run.homepos]+Vector2(0,28)
		run.wx=int(campfire.x)
		run.wy=int(campfire.y)
		run.fieldhp=-1
		run.stock=-1
		screen("lost")
		save()
	elif update_save>6:
		update_save=0
		save()

func _process(dt):
	if mode=="wild":wild_update(minf(.05,dt))
	super(dt)

func route_goal():
	if pin!=Vector2.ZERO:return pin
	if run.ending<0:return landmarks[run.ep]
	for i in 9:
		if not (run.crowns&(1<<i)):return wardens[i]
	return sites[0]

func refresh_focus():
	prompt=""
	focus=""
	if run.ending<0 and pos.distance_to(landmarks[run.ep])<42:
		focus="quest"
		prompt="Episode %02d   •   "%(run.ep+1)+script_data[run.ep][0]
	elif run.favor==1 and run.home<8 and pos.distance_to(PLACES[run.home])<34:
		focus="sari"
		prompt="Ambil "+KEEPSAKES[run.home]
	elif pos.distance_to(HOME_SARI)<36:
		focus="sari"
		prompt="Bicara dengan Nyi Sari"
	elif pos.distance_to(HOME_AYU)<36:
		focus="ayu"
		prompt="Bicara dengan Ayu"
	elif pos.distance_to(sites[sector])<48:
		focus="post"
		prompt="Istirahat di pos" if run.way&(1<<sector) else "Nyalakan pos perjalanan"
	else:
		for i in range(sector*2,sector*2+2):
			if not run.loot&(1<<i) and pos.distance_to(caches[i])<34:
				focus="box"+str(i)
				prompt="Buka peti"
				return
		for i in range(sector*3,sector*3+3):
			if not run.seeds&(1<<i) and pos.distance_to(plants[i])<32:
				focus="leaf"+str(i)
				prompt="Petik bunga bara"
				return

func interact_world():
	refresh_focus()
	if focus=="":
		notice("M   Peta dan tujuan   •   Esc   Kemah")
		return
	if focus in ["quest","post","sari","ayu"] and combat_lock>0:
		notice("Jauhi atau kalahkan musuh dahulu.")
		return
	if focus=="quest":
		save()
		wild_loaded=false
		book=run.ep
		if run.ep==0 and run.phase==0:start_field(0)
		else:play_story(run.ep,run.phase)
		return
	if focus=="post":
		run.way|=1<<sector
		run.homepos=sector
		pots=[3,2,1][run.danger]
		hp=max_hp()
		notice("Pos aktif   •   Nyawa dan ramuan pulih   •   M untuk berpindah")
	elif focus in ["sari","ayu"]:
		save()
		village_talk()
		return
	elif focus.begins_with("box"):
		var i=int(focus.trim_prefix("box"))
		run.loot|=1<<i
		var coins=48+sector*7
		award(34,coins)
		notice("Peti penjelajah   •   +34 XP   +%d emas"%coins)
	elif focus.begins_with("leaf"):
		var i=int(focus.trim_prefix("leaf"))
		run.seeds|=1<<i
		run.herbs+=1
		if run.herbs>=2:
			run.herbs-=2
			run.potions+=1
			notice("Dua bunga diracik jadi ramuan cadangan   •   Q untuk minum")
		else:notice("Bunga bara 1/2   •   Petik satu lagi untuk meracik ramuan.")
	sound.fx("ambil")
	burst(pos,14,GOLD)
	save()
	refresh_focus()

func drink():
	if mode=="wild" and hp<max_hp() and pots<=0 and run.potions>0:
		pots+=1
		run.potions-=1
	super()
	if mode=="wild":save()

func open_atlas():
	info_timer=0
	atlas_origin=mode
	atlas_cursor=chunk_at(Vector2(run.wx,run.wy)).num if mode=="camp" else sector
	screen("atlas")

func travel():
	if not run.way&(1<<atlas_cursor):
		notice("Nyalakan pos ini dengan E saat mengunjunginya.")
		return
	if combat_lock>0 and wild_loaded:
		notice("Perjalanan terkunci selama bertarung.")
		return
	var p=sites[atlas_cursor]+Vector2(0,29)
	run.wx=int(p.x)
	run.wy=int(p.y)
	run.homepos=atlas_cursor
	run.stock=-1
	run.fieldhp=-1
	wild_loaded=false
	pin=Vector2.ZERO
	enter_world()
	save()
	sound.fx("ambil")
	notice("Tiba di "+NAMES_MAP[sector])

func _input(ev):
	var k=0
	var left=false
	var right=false
	if ev is InputEventKey and ev.pressed and not ev.echo:k=ev.keycode
	elif ev is InputEventMouseButton and ev.pressed:
		left=ev.button_index==MOUSE_BUTTON_LEFT
		right=ev.button_index==MOUSE_BUTTON_RIGHT
	if k in [KEY_F,KEY_V] or mode not in ["wild","atlas","dialogue"]:
		super(ev)
		return
	if mode=="dialogue":
		if left or right or k in [KEY_E,KEY_ESCAPE,KEY_ENTER,KEY_SPACE]:
			screen("wild")
			save()
			refresh_focus()
		return
	if mode=="atlas":
		if k in [KEY_ESCAPE,KEY_M,KEY_TAB] or right:
			screen(atlas_origin)
			info_timer=0
		elif k in [KEY_T,KEY_ENTER,KEY_E]:travel()
		elif k in [KEY_DELETE,KEY_BACKSPACE]:
			pin=Vector2.ZERO
			notice("Penanda dihapus.")
		elif k in [KEY_LEFT,KEY_A,KEY_UP,KEY_W,KEY_RIGHT,KEY_D,KEY_DOWN,KEY_S]:
			var i=tiles.find(chunk_at(ORIGINS[atlas_cursor]))
			var diff=-1 if k in [KEY_LEFT,KEY_A] else (1 if k in [KEY_RIGHT,KEY_D] else (-3 if k in [KEY_UP,KEY_W] else 3))
			atlas_cursor=tiles[posmod(i+diff,9)].num
		elif left and Rect2(MAP_TOP,MAP_SIZE).has_point(ev.position):
			pin=(ev.position-MAP_TOP)*5
			atlas_cursor=chunk_at(pin).num
			if pin.distance_to(sites[atlas_cursor])<58:pin=sites[atlas_cursor]
			notice("Penanda dipasang   •   T untuk pindah ke pos yang aktif")
		return
	if k==KEY_ESCAPE:camp()
	elif k in [KEY_M,KEY_TAB]:
		save()
		open_atlas()
	elif k in [KEY_K,KEY_SHIFT] or right:dodge()
	elif k==KEY_L:skill()
	elif k==KEY_Q:drink()
	elif k in [KEY_E,KEY_ENTER]:interact_world()
	elif k in [KEY_SPACE,KEY_J] or left:strike()

func array_visible(p):
	return Rect2(cam-Vector2(72,38),Vector2(624,466)).has_point(p)

func world_props():
	var items=[]
	var view=Rect2(cam-Vector2(89,0),Vector2(660,421))
	for chunk in tiles:
		var i=chunk.num
		if not view.intersects(Rect2(chunk.origin,TILE)):continue
		var key="tanah"+str(i)
		if not art.has(key):art[key]=atlas_texture(key)
		draw_texture(texture(key),chunk.origin)
		for a in chunk.props:
			if array_visible(a[1]):items.append(a)
		for j in range(i*2,i*2+2):
			if array_visible(caches[j]):
				items.append(["peti1" if run.loot&(1<<j) else "peti0",caches[j]])
		for j in range(i*3,i*3+3):
			if array_visible(plants[j]) and not run.seeds&(1<<j):items.append(["bunga",plants[j]])
		if i<8:
			for j in range(i*5,i*5+5):
				var p=landmarks[j]
				if not array_visible(p):continue
				if j==run.ep and run.ending<0:items.append(["kirana",p])
				elif j%5==4:items.append(["gerbang",p])
				else:items.append(["lampu",p])
		if i==8:items.append(["roda",Vector2(1800,1260)])
	if run.favor==1 and run.home<8:items.append(["api",PLACES[run.home]])
	for e in foes:
		if array_visible(e.p):
			warning(e)
			items.append(["mob",e.p,e])
	for z in zones:
		var f=1.0-z[3]/z[4]
		draw_circle(z[0],z[1],Color(z[2],.25))
		draw_arc(z[0],z[1]*f,0,TAU,40,CREAM,1.5)
		draw_arc(z[0],z[1],0,TAU,40,z[2],1)
	items.append(["hero",pos])
	items.sort_custom(func(a,b):return a[1].y<b[1].y)
	for item in items:
		var p=item[1]
		var n=item[0]
		if n=="mob":actor(item[2])
		elif n=="hero":player()
		else:
			var color=Color.WHITE
			if p.y>pos.y and p.y-pos.y<texture(n).get_height()+15 and abs(p.x-pos.x)<texture(n).get_width()*.53:color.a=.42
			if n=="roda":
				draw_set_transform((p-cam)*2,clock*.4,Vector2(2,2))
				pic(n,Vector2(0,50))
				world_transform()
			else:pic(n,p,color)
			if n in ["peti0","bunga","api"]:glow(p-Vector2(0,18),21+sin(clock*5)*3,Color("ffd44d7a"))
			if n=="lampu":glow(p-Vector2(0,30),33+4*sin(clock*4),Color("ffba4b88"))
			if n=="altar":
				var i=chunk_at(p).num
				var active=run.way&(1<<i)
				var center=p-Vector2(0,37+2*sin(clock*3))
				glow(center,66,Color(TEAL if active else GOLD,.69))
				diamond(center,7,TEAL if active else GOLD)
				diamond(center,3,CREAM)
				if active:draw_arc(p,35,0,TAU,32,Color(TEAL,.52),1.4)
	if sector==1:
		for j in 5:pic("relik1",Vector2(1218,123+j*147+sin(clock)*4),Color.WHITE,false,Vector2(.76,.76))
	draw_projectiles()
	var tint=SKY[period()].lerp(SKY[(period()+1)%4],smoothstep(.78,1,fposmod(day,75)/75.0))
	rect(0,0,960,540,tint)
	if night:
		glow((pos-cam)*2-Vector2(0,16),162,Color("ffdd801f"))
		for j in 18:
			var p=Vector2(fposmod(j*147+clock*15,966),fposmod(j*103+sin(clock+j)*14,540))
			diamond(p,2,GOLD)
			glow(p,10,Color("fdde5a97"))

func map_coord(p):return MAP_TOP+p/5

func atlas():
	rect(0,0,960,540,Color("0e1427"))
	frame(25,25,734,494)
	draw_texture(texture("peta"),MAP_TOP)
	var loc=Vector2(run.wx,run.wy)
	for i in 9:
		var org=map_coord(ORIGINS[i])
		var active=atlas_cursor==i
		var c=TEAL if run.way&(1<<i) else PALE
		rect(org.x,org.y,240,160,Color("10142844") if not active else Color("ffe68a11"))
		var p=map_coord(sites[i])
		draw_circle(p,10,NIGHT)
		diamond(p,7,c)
		diamond(p,3,NIGHT)
		if not (run.crowns&(1<<i)):
			var king=map_coord(wardens[i])
			draw_circle(king,8,NIGHT)
			for j in range(-1,2):diamond(king+Vector2(j*4,abs(j)*2),3,RED)
		for j in range(i*2,i*2+2):
			if not run.loot&(1<<j):pic("peti0",map_coord(caches[j])+Vector2(0,6),Color.WHITE,false,Vector2.ONE*.48)
		text(NAMES_MAP[i]+"   ·   "+str(LEVELS[i]),org.x+120,org.y+29,16,GOLD if active else CREAM,1,4)
		if active:draw_rect(Rect2(org+Vector2(3,3),Vector2(234,154)),GOLD,false,3)
	if run.ending<0:
		var q=map_coord(landmarks[run.ep])
		draw_arc(q,11,0,TAU,24,GOLD,3)
		diamond(q,5,GOLD)
	if run.favor!=0 and run.home<8:
		var goal=PLACES[run.home] if run.favor==1 else HOME_SARI
		diamond(map_coord(goal),8,NIGHT)
		diamond(map_coord(goal),6,Color("ff9ff7"))
	diamond(map_coord(loc),9,NIGHT)
	diamond(map_coord(loc),6,Color.WHITE)
	if pin!=Vector2.ZERO:draw_arc(map_coord(pin),14,0,TAU,32,Color("74faff"),3)
	text("Peta dunia",780,62,26,GOLD)
	text("Pos  %d/9   •   Peti  %d/18"%[bit_count(run.way),bit_count(run.loot)],781,90,15,PALE)
	var legend=[["Kamu",CREAM],["Cerita",GOLD],["Pos aktif",TEAL],["Penjaga  %d/9"%bit_count(run.crowns),RED],["Titipan",Color("ff9ff7")],["Peti",Color("ffba55")]]
	for i in legend.size():
		var y=130+i*28
		if i==5:pic("peti0",Vector2(791,y+2),Color.WHITE,false,Vector2.ONE*.47)
		else:diamond(Vector2(791,y-5),5,legend[i][1])
		text(legend[i][0],805,y,16,CREAM)
	text(NAMES_MAP[atlas_cursor],779,316,18,GOLD)
	text("Level "+str(LEVELS[atlas_cursor]),779,341,16)
	text("Pos aktif" if run.way&(1<<atlas_cursor) else "Pos padam",779,366,16,TEAL)
	text("Panah   Pilih pos",779,400,15,PALE)
	text("T   Pindah pos",779,424,15,PALE)
	text("Klik   Tandai",779,448,15,PALE)
	text("Del   Hapus tanda",779,472,15,PALE)
	text("M   Tutup",779,496,15,PALE)
	if info_timer>0:text(banner,395,496,16,CREAM,1,5)

func wild_hud():
	var goal=route_goal()
	var offset=(goal-cam)*2
	if not Rect2(24,196,912,237).has_point(offset):
		var at=offset.clamp(Vector2(42,156),Vector2(918,409))
		var delta=(offset-(pos-cam)*2).normalized()
		if delta==Vector2.ZERO:delta=Vector2.UP
		var orth=delta.orthogonal()
		draw_circle(at,16,NIGHT)
		draw_colored_polygon(PackedVector2Array([at+delta*11,at-delta*7+orth*9,at-delta*4,at-delta*7-orth*9]),TEAL if pin!=Vector2.ZERO else GOLD)
	else:
		var pt=offset-Vector2(0,101+sin(clock*3)*5)
		diamond(pt,17,NIGHT)
		diamond(pt,14,TEAL if pin!=Vector2.ZERO else GOLD)
		text("!",pt.x,pt.y+6,18,NIGHT,1)
	for a in [[HOME_SARI,"Nyi Sari"],[HOME_AYU,"Ayu"],[sites[sector],"Pos lentera"]]:
		if array_visible(a[0]):
			var p=(a[0]-cam)*2
			if p.x>50 and p.x<910:text(a[1],p.x,p.y-(166 if a[1]=="Pos lentera" else 82),15,CREAM,1,4)
	for e in foes:
		var p=(e.p-cam)*2
		if e.kind!=5 and pos.distance_to(e.p)<172:
			text("Lv. "+str(e.level),p.x,p.y-(143 if e.elite else 110),13,RED if e.level>run.lv+7 else CREAM,1,4)
	profile_bar()
	action_bar()
	if run.potions>0:text("+%d"%run.potions,155,506,17,TEAL,0,4)
	frame(643,15,298,85,Color("9a845f"))
	text(NAMES_MAP[sector],658,42,18,GOLD)
	text(TIME_NAMES[period()],926,42,14,PALE,2)
	var title="Ep. %02d  •  "%(run.ep+1)+script_data[run.ep][0] if run.ending<0 else "Penjaga   %d / 9"%bit_count(run.crowns)
	if pin!=Vector2.ZERO:title="Penanda pribadi"
	if ThemeDB.fallback_font.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x>269:title=title.replace("Ep. ","")
	text(title,658,69,15,CREAM)
	text("%d m     •     M  Peta     •     Esc  Kemah"%roundi(pos.distance_to(goal)/5),658,90,14,TEAL)
	if target_ref!=null and target_ref.hp>0:
		frame(321,16,307,62,RED)
		var n=BOSS[target_ref.biome] if target_ref.biome!=8 else "Jiwa Pusaran"
		text(n+"  Lv. "+str(target_ref.level),474,42,16,CREAM,1)
		rect(337,54,275,10,Color("472443"))
		rect(337,54,275.0*target_ref.hp/target_ref.max,10,RED)
	elif region_cd>0:text(region_banner,475,49,18,CREAM,1,5)
	else:
		text("%d emas    •    %d/2 bunga"%[run.gold,run.herbs],470,38,15,GOLD,1,4)
	if run.favor!=0 and run.home<8:
		var item=KEEPSAKES[run.home].capitalize() if run.favor==1 else "Kembali ke Nyi Sari"
		text(item,154 if run.potions==0 else 202,506,14,Color("ff9ff7"),0,4)
	if prompt!="":
		var width=ThemeDB.fallback_font.get_string_size(prompt,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x+78
		frame(480-width*.5,410,width,40,GOLD)
		text("E    "+prompt,480,436,16,CREAM,1)
	if info_timer>0:
		var w=ThemeDB.fallback_font.get_string_size(banner,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x+26
		rect(480-w*.5,104,w,31,Color("0e1427df"))
		text(banner,480,125,16,GOLD,1)
	if combat_lock>0:text("Bahaya",917,129,15,RED,2,4)
	if writing_error:text("Gagal menyimpan",35,114,15,RED,0,4)
	elif saved_flash>0:text("Tersimpan",35,114,15,PALE,0,4)

func bit_count(value):
	var n=0
	while value>0:
		n+=value&1
		value>>=1
	return n

func _draw():
	if mode=="atlas":
		atlas()
		return
	if mode=="lost" and wild_lost:
		world_transform()
		world_props()
		overlay()
		panel_buttons()
		text("H   Kesulitan   •   "+DANGER[run.danger],480,506,18,GOLD,1,4)
		return
	if mode not in ["wild","dialogue"]:
		super()
		return
	world_transform()
	world_props()
	if mode=="dialogue":
		frame(55,351,850,162)
		text(village_speaker,83,389,20,GOLD)
		paragraph(village_msg,83,424,780,17)
		text("E   Lanjut",874,492,15,TEAL,2)
	else:wild_hud()
	if fade>0:rect(0,0,960,540,Color(.055,.069,.12,minf(1,fade/.22)))
