extends SceneTree
# Godot --headless --path game --script <absolute path to this file>
var game
var failures=0
var checks=0

func _initialize():
	call_deferred("exercise")

func expect(ok, label):
	checks+=1
	if not ok:
		push_error(label)
		failures+=1

func key(k):
	var ev=InputEventKey.new()
	ev.keycode=k
	ev.pressed=true
	game._input(ev)

func at(p):
	game.pos=p
	game.refresh_sector(true)
	game.combat_lock=0
	game.refresh_focus()

func exercise():
	seed(811)
	game=load("res://Dunia.tscn").instantiate()
	game.tests=true
	var dir=OS.get_environment("TEMP")
	if dir.is_empty():dir="user://"
	game.save_dir=dir.path_join("LenteraTest-%s-%s/"%[OS.get_process_id(),Time.get_ticks_usec()])
	if DirAccess.make_dir_recursive_absolute(game.save_dir)!=OK:
		quit(1)
		return
	root.add_child(game)
	game.set_process(false)
	game.sound.muted=true
	await process_frame
	key(KEY_ENTER)
	key(KEY_ENTER)
	expect(game.mode=="story","Prolog")
	game.advance_story(true)
	expect(game.mode=="wild" and game.run.prologue==1,"Open world")
	var ev=InputEventKey.new()
	ev.keycode=KEY_D
	ev.pressed=true
	Input.parse_input_event(ev)
	Input.flush_buffered_events()
	for j in 10:game.wild_update(.04)
	ev=ev.duplicate()
	ev.pressed=false
	Input.parse_input_event(ev)
	Input.flush_buffered_events()
	expect(game.pos.x>game.SAVE_DEFAULTS.wx+60,"Keyboard movement")
	for row in 3:
		for seam in [1,2]:
			for y in [240,560]:
				var p=Vector2(1200*seam,800*row+y)
				var dx=Vector2(60,0)
				expect(game.move_actor(p-dx,2*dx).is_equal_approx(p+dx),"EW bridge "+str(p))
			for x in [300,900]:
				var p=Vector2(1200*row+x,800*seam)
				var dy=Vector2(0,60)
				expect(game.move_actor(p-dy,2*dy).is_equal_approx(p+dy),"NS bridge "+str(p))
	expect(not game.walkable(Vector2(1200,325)),"Blocked river")
	key(KEY_M)
	key(KEY_RIGHT)
	key(KEY_T)
	expect(game.mode=="atlas" and game.atlas_cursor==1,"No fast travel to a cold post")
	key(KEY_M)
	for i in 9:
		at(game.sites[i]+Vector2(0,28))
		expect(game.focus=="post","Post "+str(i))
		key(KEY_E)
		expect(game.run.homepos==i and game.hp==game.max_hp(),"Rest "+str(i))
	for i in 9:
		key(KEY_M)
		game.atlas_cursor=i
		key(KEY_T)
		expect(game.mode=="wild" and game.sector==i and game.run.homepos==i,"Travel "+str(i))
	game.combat_lock=1
	key(KEY_M)
	game.atlas_cursor=0
	key(KEY_T)
	expect(game.mode=="atlas","Combat blocks travel")
	game.combat_lock=0
	key(KEY_T)
	for i in 18:
		at(game.caches[i])
		key(KEY_E)
		expect(game.run.loot&(1<<i),"Chest "+str(i))
		var gold=game.run.gold
		key(KEY_E)
		expect(game.run.gold==gold,"Chest double loot "+str(i))
	for i in 27:
		at(game.plants[i])
		key(KEY_E)
		expect(game.run.seeds&(1<<i),"Flower "+str(i))
	expect(game.run.potions==13 and game.run.herbs==1,"Crafted potions")
	game.pots=0
	game.hp=1
	key(KEY_Q)
	expect(game.run.potions==12 and game.hp>1,"Reserve potion")
	for i in 8:
		at(game.HOME_SARI)
		key(KEY_E)
		expect(game.mode=="dialogue" and game.run.favor==1,"Errand "+str(i))
		key(KEY_E)
		at(game.PLACES[i])
		key(KEY_E)
		expect(game.mode=="dialogue" and game.run.favor==2,"Find "+str(i))
		key(KEY_E)
		at(game.HOME_SARI)
		key(KEY_E)
		expect(game.run.home==i+1 and game.run.favor==0,"Delivery "+str(i))
		key(KEY_E)
	at(game.nests[0][0])
	game.refresh_patrols()
	var mob=game.near_enemy()
	var before=mob.hp
	key(KEY_J)
	expect(mob.hp<before and game.combat_lock>0,"Hit in open world")
	game.day=149.98
	game.wild_update(.04)
	expect(game.night and mob.level==4,"Night buff for existing enemy")
	game.day=224.98
	game.wild_update(.04)
	expect(not game.night and mob.level==1,"Dawn")
	var old_kills=game.run.kills
	var id=mob.uid
	game.wound(mob,mob.hp+100)
	game.refresh_patrols()
	expect(game.run.kills==old_kills+1 and game.foes.all(func(e):return e.uid!=id),"Respawn delay")
	game.elapsed+=71
	game.refresh_patrols()
	expect(game.foes.any(func(e):return e.uid==id),"Regular enemy respawn")
	for i in 9:
		at(game.wardens[i])
		game.refresh_patrols()
		var king=game.near_enemy()
		expect(king.kind==5,"Warden "+str(i))
		game.wound(king,king.max+1)
		game.elapsed+=71
		game.refresh_patrols()
		expect(game.foes.all(func(e):return e.kind!=5),"Persistent defeat "+str(i))
	game.hp=0
	game.wild_update(.01)
	expect(game.mode=="lost","Defeat")
	key(KEY_ENTER)
	expect(game.mode=="wild" and game.pos.distance_to(game.sites[0])<40 and game.hp==game.max_hp(),"Respawn")
	key(KEY_ESCAPE)
	key(KEY_H)
	expect(game.run.danger==2,"Nightmare")
	game.load_profiles()
	expect(game.profiles[0].crowns==511 and game.profiles[0].way==511 and game.profiles[0].loot==262143 and game.profiles[0].seeds==134217727,"Persistence")
	# v1.0 slot, mid-episode, without new exploration fields.
	var slot={"version":2,"role":1,"ep":14,"phase":1,"lv":27,"xp":91,"gold":7,"gear":4,"kills":160,"ending":-1,"hunts":3,"wins":14,"home":2,"favor":1,"danger":2}
	var f=FileAccess.open(game.save_dir+"jejak1.json",FileAccess.WRITE)
	f.store_string(JSON.stringify(slot))
	f.close()
	game.load_profiles()
	game.screen("roles")
	game.choose(1)
	expect(game.mode=="wild" and game.sector==0 and game.run.phase==1 and game.run.lv==27 and game.run.danger==2 and game.run.home==2,"Old save")
	at(game.landmarks[14])
	key(KEY_E)
	expect(game.mode=="story" and game.cut==1 and game.ep==14,"Resume old progress")
	print("World checks: ",checks," failures: ",failures)
	quit(failures)
