extends Node2D
const CREAM = Color("fff2cc")
const GOLD = Color("ffce68")
const TEAL = Color("74f3d4")
const RED = Color("ff7272")
const NIGHT = Color("15172a")
const PALE = Color("b5c7d2")
var art = {}
var licenses
var cam=Vector2.ZERO
func texture(n):
	if not art.has(n):
		var path="res://art/"+n+".png"
		if ResourceLoader.exists(path):
			art[n]=load(path)
		else:
			var img=Image.new()
			img.load_png_from_buffer(FileAccess.get_file_as_bytes(path))
			art[n]=ImageTexture.create_from_image(img)
	return art[n]

func show_licenses():
	licenses = TextEdit.new()
	licenses.position = Vector2(50,42)
	licenses.size = Vector2(860,456)
	licenses.editable = false
	licenses.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	var credits = "LENTERA RIMBA     /     Godot Engine     /     Esc untuk kembali\n\n"+Engine.get_license_text()
	for component in Engine.get_copyright_info():
		credits += "\n\n"+component.name+"\n"
		for part in component.parts:
			credits += "\n".join(part.copyright)+"\n"+part.license+"\n"
	var texts = Engine.get_license_info()
	for name_key in texts: credits+="\n\n"+name_key+"\n"+texts[name_key]
	licenses.text=credits
	add_child(licenses)
	licenses.grab_focus()

func rect(x,y,w,h,c):
	draw_rect(Rect2(x,y,w,h),c)

func text(s,x,y,size=18,c=CREAM,align=0,outline=0):
	var font = ThemeDB.fallback_font
	var w = font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	var p=Vector2(round(x-w*align*.5),y)
	if outline>0: draw_string_outline(font,p,s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,outline,NIGHT)
	draw_string(font,p,s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,c)

func frame(x,y,w,h,border=Color("a98962"),bg=Color("161a30f5")):
	rect(x+4,y+6,w,h,Color("0d12288a"))
	rect(x-2,y+4,w+4,h-8,NIGHT)
	rect(x+3,y-2,w-6,h+4,NIGHT)
	rect(x,y+3,w,h-6,border)
	rect(x+3,y,w-6,h,border)
	rect(x+2,y+5,w-4,h-10,bg)
	rect(x+5,y+2,w-10,h-4,bg)
	for a in [x+3,x+w-6]:
		for b in [y+3,y+h-6]:rect(a,b,3,3,CREAM)

func diamond(p,s,c):
	draw_colored_polygon(PackedVector2Array([p+Vector2.UP*s,p+Vector2.RIGHT*s,p+Vector2.DOWN*s,p+Vector2.LEFT*s]),c)

func pic(n,p,col=Color.WHITE,flip=false,scale_xy=Vector2.ONE):
	var t=texture(n)
	var sz=t.get_size()*scale_xy
	var org=(p-Vector2(sz.x*.5,sz.y)).round()
	draw_texture_rect(t,Rect2(org,Vector2(-sz.x if flip else sz.x,sz.y)),false,col)

func glow(p,s,c):
	draw_texture_rect(texture("glow"),Rect2(p-Vector2.ONE*s,Vector2.ONE*2*s),false,c)

func shadow(p,w):
	draw_set_transform((p-cam)*2,0,Vector2(2,0.75))
	draw_circle(Vector2.ZERO,w,Color("17263669"))
	world_transform()

func world_transform():
	draw_set_transform(-cam*2,0,Vector2(2,2))
