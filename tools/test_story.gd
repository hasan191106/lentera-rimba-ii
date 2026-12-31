extends SceneTree
# Each run visits all quest markers directly, simulates fights, then checks saves and replay.
# Retry on Petualang after two defeats and revert to Ganas for the next stage.

var g
var controls=[]
var failures=0

func _initialize():
	call_deferred("run")
func check(what,label):
	if not what:
		failures+=1
		print("FAIL ",label," ",g.mode," ep ",g.ep+1," role ",g.role)
func move(v):
	var keys=[]
	if v.x>.37: keys.append(KEY_D)
	if v.x<-.37: keys.append(KEY_A)
	if v.y>.37: keys.append(KEY_S)
	if v.y<-.37: keys.append(KEY_W)
	for k in controls:
		if k not in keys: press(k,false)
	for k in keys:
		if k not in controls: press(k,true)
	controls=keys
func press(k,value):
	var ev=InputEventKey.new()
	ev.keycode=k
	ev.pressed=value
	Input.parse_input_event(ev)
	Input.flush_buffered_events()
func key(k):
	press(k,true)
	press(k,false)
func play():
	var turns=0
	press(KEY_J,true)
	while g.mode=="battle" and turns<2200:
		var v=Vector2.ZERO
		var target=g.near_enemy()
		var nearest=INF
		if g.task==1:g.collect()
		if target:
			nearest=g.pos.distance_to(target.p)
			var approach=30 if g.role<2 else 117
			v=g.pos.direction_to(target.p)
			if nearest<approach:
				v=v.orthogonal() if nearest>20 else Vector2.ZERO
			if g.skill_cd<=0 and nearest<[220,96,240,95][g.role]:key(KEY_L)
		elif g.task==1 and g.seals.size():v=g.pos.direction_to(g.seals[0])
		if g.task==3 and (not target or nearest>120) and g.beacon.distance_to(g.pos)>60:v=g.pos.direction_to(g.beacon)
		if g.task==2 and target and g.role>1 and g.beacon.distance_to(g.pos)>80:v=g.pos.direction_to(g.beacon)
		if g.hp<g.max_hp()*.47 and g.pots>0:key(KEY_Q)
		if target and (target.wind>0 and target.wind<.19) and nearest<100 and g.dodge_cd<=0:key(KEY_K)
		move(v)
		g.battle(.04)
		turns+=1
	move(Vector2.ZERO)
	press(KEY_J,false)
	if turns>=2200:
		print("TIMEOUT",g.task," ",g.ep," ",g.role," ",g.pos," ",g.beacon," ",g.seals)
		return false
	return g.mode!="lost"
func run():
	seed(1804)
	g=load("res://Dunia.tscn").instantiate()
	var folder=OS.get_environment("TEMP")
	if folder.is_empty():folder="user://"
	g.save_dir=folder.path_join("JejakTest-%s-%s/"%[OS.get_process_id(),Time.get_ticks_usec()])
	if DirAccess.make_dir_recursive_absolute(g.save_dir)!=OK:
		quit(1)
		return
	g.tests=true
	root.add_child(g)
	g.set_process(false)
	g.sound.muted=true
	await process_frame
	for i in 4:
		g.new_journey(i)
		var deaths=0
		var seconds=0.0
		g.advance_story(true)
		for ep in 40:
			check(g.mode=="wild","WORLD")
			while g.run.gear<20 and g.run.gold>=g.price():g.upgrade()
			g.pos=g.landmarks[ep]
			g.refresh_sector(true)
			g.combat_lock=0
			g.interact_world()
			for part in 2:
				if ep!=0 or part!=0:
					check(g.mode=="story" and g.cut==part and g.ep==ep,"scene")
					g.advance_story(true)
				check(g.mode=="battle","field")
				var retries=0
				while not play():
					deaths+=1
					retries+=1
					if retries==2:
						print("Adjust ",i," ep ",ep+1," part ",part+1," ",g.failed_reason)
						key(KEY_H)
						key(KEY_H)
					if retries>=8:
						print("FAIL ",i," ep ",ep+1," part ",part+1," ",g.failed_reason)
						quit(1)
						return
					g.start_field(part)
				g.run.danger=1
				seconds+=g.mission_time
			check(g.cut==2 and g.mode=="story","close")
			g.advance_story(true)
			if ep%5==4:print("Route ",i," ep ",ep+1," Lv ",g.run.lv," gear ",g.run.gear," retries ",deaths)
		check(g.mode=="choice","choice")
		g.choose(i%2)
		check(g.mode=="story" and g.cut==3,"epilogue")
		g.advance_story()
		check(g.mode=="finish" and g.run.wins==40,"finish")
		print("DONE ",i," seconds=",int(seconds)," deaths=",deaths," lvl=",g.run.lv)
		g.camp()
		g.open_book()
		g.book=7
		key(KEY_ENTER)
		for j in 3:g.advance_story(true)
		check(g.mode=="book","replay")
		for j in 3:
			g.camp()
			g.choose(1)
			g.choose(j)
			play()
			check(g.mode in ["lost","loot"],"hunt end")
			print("hunt ",i," ",j," ",g.mode)
		g.load_profiles()
		check(g.profiles[i].wins==40 and g.profiles[i].ending==i%2,"save")
	print("TOTAL ERRORS ",failures)
	quit(failures)
