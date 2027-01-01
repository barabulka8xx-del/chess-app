extends Control

const Core = preload("res://scripts/core/chess_core.gd")
const AudioMgr = preload("res://scripts/audio/phonk_manager.gd")
const TRACKS = ["Lua na Praça", "Направление", "Uranium", "Perigosa", "Rebola", "Райя", "Зора", "Mysterious Game"]
const PIECE_CODES := ["wP","wN","wB","wR","wQ","wK","bP","bN","bB","bR","bQ","bK"]
const MASTERY_PIECES := ["wP","wN","wB","wR","wQ","wK"]
const PALETTES = [
	["#5b203a","#d9b99b","#ef345b"], ["#16336b","#a8dfff","#39c9ff"],
	["#1e4938","#dce9c2","#a8ff1e"], ["#512018","#f3b15d","#ff7040"],
	["#35134d","#e5a6ff","#d45bff"], ["#3b2b68","#d8ceff","#a58aff"],
	["#12434a","#a9f2dc","#37e4c0"], ["#1b1932","#d8d5ef","#e6a6ff"]
]
const MASTERY_NAMES = ["ПЕШКА","РЫЦАРЬ","ЕПИСКОП","ЛАДЬЯ","КОРОЛЕВА","КОРОЛЬ"]
const MASTERY_GOALS = [8,2,6,1,8,3]
const MASTERY_EVENTS = ["captures_pawn","forks","captures_bishop","rook_sacrifice","checks_queen","captures_king"]

var game = Core.new()
var audio: Node
var screen := "title"
var selected := Vector2i(-1,-1)
var moves: Array[Vector2i] = []
var track := 0
var white_track := 0
var black_track := 2
var hype := 0.0
var hype_boost := false
var bot := false
var bot_side := "b"
var difficulty := "Medium"
var threats := false
var notice := ""
var notice_time := 0.0
var board_rect := Rect2()
var mastery := {"P":0,"N":0,"B":0,"R":0,"Q":0,"K":0}
var stats := {"captures_pawn":0,"forks":0,"captures_bishop":0,"rook_sacrifice":0,"checks_queen":0,"captures_king":0}
var buttons: Array[Dictionary] = []
var inventory_tab := "Фонк"
var inventory_filter := "Все"
var inventory_selected := 0
var vs_time := 0.0
var vs_mode := "ЛОКАЛЬНАЯ ПАРТИЯ"
var edit_time := 0.0
var edit_text := ""
var edit_color := Color.WHITE
var edit_elapsed := 0.0
var edit_attacker := "wN"
var edit_victim := "bP"
var sprite_cache: Dictionary = {}
var turn_track := -1
var arena_bg: ColorRect
var hype_fx: ColorRect
var edit_fx: ColorRect

func _ready() -> void:
	game.reset()
	audio = AudioMgr.new()
	add_child(audio)
	arena_bg = ColorRect.new()
	arena_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	arena_bg.z_index = -1
	arena_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(arena_bg)
	hype_fx = ColorRect.new()
	hype_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hype_fx.z_index = 0
	var hype_material := ShaderMaterial.new()
	hype_material.shader = load("res://shaders/hype_fire_ice.gdshader")
	hype_fx.material = hype_material
	hype_fx.visible = false
	add_child(hype_fx)
	edit_fx = ColorRect.new()
	edit_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	edit_fx.z_index = 2
	var edit_material := ShaderMaterial.new()
	edit_material.shader = load("res://shaders/edit_vortex.gdshader")
	edit_fx.material = edit_material
	edit_fx.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	edit_fx.visible = false
	add_child(edit_fx)
	_sync_arena_shader()
	_load()
	_sync_arena_shader()
	get_viewport().size_changed.connect(queue_redraw)
	_play_turn_track()
	queue_redraw()

func _process(delta: float) -> void:
	if notice_time > 0.0:
		notice_time -= delta
		if notice_time <= 0.0:
			notice = ""
	if vs_time > 0.0:
		vs_time -= delta
		if vs_time <= 0.0:
			screen = "game"
			_play_turn_track()
	if edit_time > 0.0:
		edit_time -= delta
		edit_elapsed += delta
		if edit_time <= 0.0 and edit_fx != null: edit_fx.visible = false
	queue_redraw()

func _draw() -> void:
	buttons.clear()
	var s := get_viewport_rect().size
	if hype_fx != null: hype_fx.visible = screen=="game"
	if edit_fx != null: edit_fx.visible = edit_time>0.0
	_draw_backdrop(s)
	match screen:
		"title": _title(s)
		"lobby": _lobby(s)
		"setup": _setup(s)
		"vs": _vs(s)
		"game": _game(s)
		"inventory": _inventory(s)
		"mastery": _mastery(s)

func _draw_backdrop(s: Vector2) -> void:
	var palette: Array = PALETTES[track]
	for i in range(18):
		var x := fposmod(float(i)*157.0 + float(Time.get_ticks_msec())*0.009,s.x+240.0)-120.0
		draw_line(Vector2(x,0),Vector2(x-300,s.y),Color(palette[0],0.16),2.0)
	draw_circle(Vector2(s.x*0.82,s.y*0.20),s.y*0.26,Color(palette[0],0.10))
	for i in range(36):
		var seed := float(i*7919)
		var p := Vector2(fposmod(seed*1.37,s.x),fposmod(seed*2.17,s.y))
		draw_circle(p,1.0+fposmod(seed,2.0),Color(1,1,1,0.16))

func _title(s: Vector2) -> void:
	# Tilted chess pattern and animated phonk vortex.
	for i in range(-5,14):
		var x := float(i)*76.0
		draw_line(Vector2(x,0),Vector2(x-250,s.y),Color("#744a9f",0.20),1.5)
		draw_line(Vector2(x+38,0),Vector2(x-212,s.y),Color("#744a9f",0.11),1.0)
	var center := Vector2(s.x*0.73,s.y*0.49)
	for i in range(8):
		var radius := s.y*(0.12+float(i)*0.025)
		draw_arc(center,radius,0.0,TAU,96,Color("#b13bce",0.42-float(i)*0.035),3.0)
	draw_circle(center,s.y*0.18,Color("#8c3caa",0.22))
	_text(Vector2(58,s.y*0.36),"ФОНК",66,Color.WHITE)
	_text(Vector2(58,s.y*0.47),"ШАХМАТЫ",66,Color("#a8ff1e"))
	_text(Vector2(64,s.y*0.55),"CHESS  /  PHONK  /  OFFLINE",16,Color("#aaa7c6"))
	_draw_piece("wN",Rect2(center+Vector2(-116,-92),Vector2(176,176)))
	_draw_piece("bR",Rect2(center+Vector2(46,-102),Vector2(82,82)),0.10)
	_draw_piece("wP",Rect2(center+Vector2(110,54),Vector2(66,66)),-0.14)
	draw_circle(center+Vector2(-53,-52),5,Color("#ff294f"))
	draw_line(center+Vector2(-60,-52),center+Vector2(-46,-52),Color("#ff294f"),2.0)
	_btn(Rect2(64,s.y*0.69,290,64),"ИГРАТЬ  »","go_lobby",true)

func _lobby(s: Vector2) -> void:
	_text(Vector2(34,47),"ФОНК ШАХМАТЫ",29,Color.WHITE)
	_text(Vector2(36,76),"OFFLINE PHONK CHESS",11,Color("#8885a8"))
	_btn(Rect2(35,116,195,52),"ИНВЕНТАРЬ","inventory")
	_btn(Rect2(35,180,195,52),"МАСТЕРСТВА","mastery")
	var side := minf(s.y*0.60,s.x*0.42)
	var r := Rect2(Vector2(s.x*0.34,(s.y-side)*0.5+10),Vector2(side,side))
	_track_plate(Rect2(r.position.x,r.position.y-49,r.size.x,38),black_track,"ЧЁРНЫЕ")
	_board(r,false)
	_track_plate(Rect2(r.position.x,r.end.y+10,r.size.x,38),white_track,"БЕЛЫЕ")
	var rx := s.x-250.0
	_btn(Rect2(rx,s.y*0.34,215,76),"ИГРАТЬ","local",true)
	_btn(Rect2(rx,s.y*0.47,215,76),"СЫГРАТЬ С БОТОМ","setup",false,Color("#315d91"))
	_text(Vector2(rx+5,s.y*0.60),"ЛОКАЛЬНО · БЕЗ СЕТИ",11,Color("#9692b4"))
	_btn(Rect2(35,s.y-60,130,40),"НАЗАД","title")

func _setup(s: Vector2) -> void:
	_modal(s,"СЫГРАТЬ С БОТОМ","Настрой матч перед стартом")
	_text(Vector2(s.x*0.32,s.y*0.32),"ВАША СТОРОНА",15,Color("#bdb9d8"))
	_btn(Rect2(s.x*0.32,s.y*0.35,145,48),"БЕЛЫЕ","white",bot_side=="b")
	_btn(Rect2(s.x*0.51,s.y*0.35,145,48),"ЧЁРНЫЕ","black",bot_side=="w")
	_text(Vector2(s.x*0.32,s.y*0.48),"СЛОЖНОСТЬ",15,Color("#bdb9d8"))
	for i in range(3):
		var labels := ["EASY","MEDIUM","HARD"]
		_btn(Rect2(s.x*0.32+float(i)*153.0,s.y*0.51,140,45),labels[i],"diff"+str(i),difficulty==["Easy","Medium","Hard"][i])
	_btn(Rect2(s.x*0.32,s.y*0.61,445,44),"ПОКАЗЫВАТЬ УГРОЗЫ: "+("ВКЛ" if threats else "ВЫКЛ"),"threat",threats)
	_btn(Rect2(s.x*0.32,s.y*0.70,445,58),"НАЧАТЬ ИГРУ","start",true)
	_btn(Rect2(28,s.y-58,130,40),"ОТМЕНА","lobby")

func _vs(s: Vector2) -> void:
	draw_rect(Rect2(0,0,s.x*0.5,s.y),Color("#12345d",0.68))
	draw_rect(Rect2(s.x*0.5,0,s.x*0.5,s.y),Color("#681f3a",0.68))
	for i in range(7):
		var y := float(i)*120.0-80.0
		draw_line(Vector2(s.x*0.5-100,y),Vector2(s.x*0.5+100,y+150),Color("#e8ddff",0.14),3.0)
	draw_line(Vector2(s.x*0.5-4,0),Vector2(s.x*0.5+4,s.y),Color("#d8caff",0.9),3.0)
	_draw_piece("wK",Rect2(Vector2(s.x*0.18-48,s.y*0.43-78),Vector2(96,96)))
	_draw_piece("bK",Rect2(Vector2(s.x*0.72-48,s.y*0.43-78),Vector2(96,96)))
	_text(Vector2(s.x*0.12,s.y*0.65),"ИГРОК",23,Color.WHITE)
	_text(Vector2(s.x*0.68,s.y*0.65),("Игрок 2" if not bot else difficulty+" bot"),23,Color.WHITE)
	_text(Vector2(s.x*0.43,s.y*0.52),"ПРОТИВ",26,Color("#e6dbff"))
	_text(Vector2(s.x*0.43,45),vs_mode,16,Color("#b6ff2e"))

func _game(s: Vector2) -> void:
	var active_track := white_track if game.turn=="w" else black_track
	track = active_track
	_text(Vector2(28,34),"●  "+("ШАХ" if game.is_in_check(game.turn) else ("ВАШ ХОД" if not bot or game.turn!=bot_side else "ХОД БОТА")),19,Color("#b6ff2e"))
	_text(Vector2(s.x-260,34),TRACKS[active_track],17,Color("#e1c2ff"))
	var side := minf(s.y-142.0,s.x*0.61)
	board_rect=Rect2(Vector2((s.x-side)*0.5,(s.y-side)*0.5+12),Vector2(side,side))
	_captured_rows(s)
	_board(board_rect,true)
	hype_fx.position = Vector2(board_rect.position.x-66,board_rect.position.y)
	hype_fx.size = Vector2(22,side)
	var hm := hype_fx.material as ShaderMaterial
	if hm != null: hm.set_shader_parameter("fill",clampf(hype/100.0,0.0,1.0))
	_btn(Rect2(board_rect.position.x-91,board_rect.end.y-43,72,37),"1.5×","boost",hype_boost)
	_text(Vector2(board_rect.position.x-91,board_rect.position.y-13),"HYPE",11,Color.WHITE)
	_btn(Rect2(board_rect.end.x+20,board_rect.end.y-43,100,38),"МУЗЫКА","inventory")
	_btn(Rect2(24,s.y-56,132,38),"В ЛОББИ","lobby")
	if threats: _draw_threat_legend()
	if notice!="" or edit_time>0.0:
		draw_rect(Rect2(Vector2.ZERO,s),Color(0.03,0.02,0.08,0.67))
		if edit_time>0.0:
			_draw_edit_scene(s)
		_text(s*0.5+Vector2(-190,s.y*0.80),notice if notice!="" else edit_text,30,edit_color)

func _board(r: Rect2, interactive: bool) -> void:
	var cell := r.size.x/8.0
	for y in range(8):
		for x in range(8):
			var p := Vector2i(x,y)
			var rect := Rect2(r.position+Vector2(x,y)*cell,Vector2.ONE*cell)
			var palette: Array = PALETTES[track]
			var light := Color(palette[1]) if (x+y)%2==0 else Color(palette[0])
			draw_rect(rect,light)
			if interactive and selected==p: draw_rect(rect,Color("#a8ff1e",0.48))
			if interactive and moves.has(p): draw_circle(rect.get_center(),cell*0.105,Color("#a8ff1e",0.82))
			if interactive and threats and _square_threatened(p):
				draw_rect(rect,Color("#ff8b32",0.34))
			var piece := game.piece_at(p)
			if piece!="":
				_draw_piece(piece,Rect2(rect.position+Vector2(cell*0.08,cell*0.06),Vector2.ONE*(cell*0.84)))

func _square_threatened(p: Vector2i) -> bool:
	var piece := game.piece_at(p)
	return piece!="" and game.is_square_attacked(p,"b" if piece[0]=="w" else "w")

func _draw_threat_legend() -> void:
	_text(Vector2(board_rect.position.x,board_rect.end.y+27),"ОРАНЖЕВЫЙ — ФИГУРА ПОД УГРОЗОЙ",10,Color("#ff9a45"))

func _hype_bar(r: Rect2) -> void:
	draw_rect(r,Color("#25213c"),true,8)
	var fill_h := r.size.y*clampf(hype/100.0,0.0,1.0)
	draw_rect(Rect2(r.position.x,r.end.y-fill_h,r.size.x,fill_h),Color("#ff663e"),true,7)
	draw_rect(Rect2(r.position.x,r.position.y,r.size.x,r.size.y*0.28),Color("#42a9ff",0.72),true,7)
	draw_circle(Vector2(r.get_center().x,r.end.y-fill_h),12,Color("#b44bff"))
	draw_circle(Vector2(r.get_center().x,r.end.y-fill_h),6,Color("#f3dcff"))

func _captured_rows(s: Vector2) -> void:
	var white_taken := 0
	var black_taken := 0
	for h in game.history:
		if h.captured!="":
			if h.piece[0]=="w": white_taken+=1
			else: black_taken+=1
	_text(Vector2(board_rect.position.x,board_rect.position.y-28),"ВЗЯТО: "+str(black_taken),11,Color("#c9c5d9"))
	_text(Vector2(board_rect.position.x,board_rect.end.y+16),"ВЗЯТО: "+str(white_taken),11,Color("#c9c5d9"))
	var top_x := board_rect.position.x+104.0
	var bottom_x := board_rect.position.x+104.0
	for h in game.history:
		if h.captured != "":
			var icon_size := Vector2(23,23)
			if h.piece[0]=="w":
				_draw_piece(h.captured,Rect2(Vector2(top_x,board_rect.position.y-35),icon_size))
				top_x += 24.0
			else:
				_draw_piece(h.captured,Rect2(Vector2(bottom_x,board_rect.end.y+1),icon_size))
				bottom_x += 24.0

func _track_plate(r: Rect2,index: int,side_name: String) -> void:
	draw_rect(r,Color("#211e3b"),true,10)
	_text(r.position+Vector2(12,25),side_name,10,Color("#9d98bd"))
	_text(r.position+Vector2(100,25),TRACKS[index],14,Color("#f0edff"))
	for i in range(5):
		var h := 5.0+float((i*3+index*2)%9)
		draw_rect(Rect2(r.end.x-68+float(i)*9,r.position.y+r.size.y-h-5,4,h),Color("#b6ff2e",0.8),true,2)
	_btn(Rect2(r.end.x-31,r.position.y+4,26,28),"▶","track"+str(index))

func _inventory(s: Vector2) -> void:
	_modal(s,"ИНВЕНТАРЬ","Весь контент открыт бесплатно · 120 BPM")
	var tabs := ["Фонк","Доски","Фигуры","Ауры"]
	for i in range(4):
		_btn(Rect2(s.x*0.16+float(i)*137,s.y*0.26,125,38),tabs[i],"tab"+str(i),inventory_tab==tabs[i])
	_btn(Rect2(s.x*0.16,s.y*0.33,105,34),"ВСЕ","filter_all",inventory_filter=="Все")
	_btn(Rect2(s.x*0.16+112,s.y*0.33,105,34),"БЕЛЫЙ","filter_white",inventory_filter=="Белый")
	_btn(Rect2(s.x*0.16+224,s.y*0.33,105,34),"ЧЁРНЫЙ","filter_black",inventory_filter=="Черный")
	if inventory_tab=="Фонк":
		for i in range(8):
			var x := s.x*0.16+float(i%4)*142
			var y := s.y*0.41+float(i/4)*105
			var card := Rect2(x,y,128,91)
			draw_rect(card,Color("#292442") if i!=inventory_selected else Color("#394d30"),true,10)
			draw_circle(Vector2(x+64,y+34),25,Color(PALETTES[i][0]))
			draw_circle(Vector2(x+64,y+34),17,Color("#141326"))
			draw_circle(Vector2(x+64,y+34),4,Color(PALETTES[i][2]))
			_text(Vector2(x+8,y+78),TRACKS[i],11,Color.WHITE)
			buttons.append({"rect":card,"action":"select_track"+str(i)})
	else:
		for i in range(8):
			var x := s.x*0.16+float(i%4)*142
			var y := s.y*0.41+float(i/4)*105
			draw_rect(Rect2(x,y,128,91),Color("#292442"),true,10)
			if inventory_tab=="Фигуры":
				_draw_piece(PIECE_CODES[i%PIECE_CODES.size()],Rect2(Vector2(x+39,y+5),Vector2(50,50)))
			else:
				_text(Vector2(x+12,y+42),["✦","▦","✧","✦"][i%4],26,Color(PALETTES[i][2]))
			_text(Vector2(x+8,y+78),inventory_tab+" "+str(i+1),11,Color.WHITE)
	var px := s.x*0.75
	draw_rect(Rect2(px,s.y*0.34,s.x*0.20,s.y*0.44),Color("#211e3b"),true,14)
	draw_circle(Vector2(px+s.x*0.10,s.y*0.48),s.y*0.10,Color(PALETTES[inventory_selected][0]))
	draw_circle(Vector2(px+s.x*0.10,s.y*0.48),s.y*0.075,Color("#141326"))
	_text(Vector2(px+18,s.y*0.65),TRACKS[inventory_selected],16,Color.WHITE)
	_text(Vector2(px+18,s.y*0.69),"120 BPM  ·  ВСЁ ОТКРЫТО",11,Color("#b6ff2e"))
	_btn(Rect2(px+12,s.y*0.72,s.x*0.18,37),"ПРЕВЬЮ ▶","preview")
	_btn(Rect2(px+12,s.y*0.79,s.x*0.18,37),"ЭКИПИРОВАТЬ","equip")
	_btn(Rect2(25,s.y-56,130,38),"НАЗАД","lobby")

func _mastery(s: Vector2) -> void:
	_modal(s,"МАСТЕРСТВА","Играй и открывай косметические награды — без покупок")
	for i in range(6):
		var x := s.x*0.15+float(i%3)*s.x*0.235
		var y := s.y*0.32+float(i/3)*s.y*0.25
		var w := s.x*0.215
		draw_rect(Rect2(x,y,w,s.y*0.19),Color("#292442"),true,12)
		_draw_piece(MASTERY_PIECES[i],Rect2(Vector2(x+w-62,y+10),Vector2(48,48)))
		_text(Vector2(x+15,y+34),MASTERY_NAMES[i],17,Color.WHITE)
		var value := int(stats[MASTERY_EVENTS[i]])
		_text(Vector2(x+15,y+60),str(mini(value,MASTERY_GOALS[i]))+" / "+str(MASTERY_GOALS[i]),12,Color("#b6ff2e"))
		draw_rect(Rect2(x+15,y+76,w-30,10),Color("#49445e"),true,5)
		draw_rect(Rect2(x+15,y+76,(w-30)*clampf(float(value)/float(MASTERY_GOALS[i]),0.0,1.0),10),Color("#a8ff1e"),true,5)
		if i==1 and value>=2:
			_text(Vector2(x+15,y+112),"СКИН «ПОЛДЕНЬ» ОТКРЫТ",10,Color("#ffd36b"))
	_btn(Rect2(25,s.y-56,130,38),"НАЗАД","lobby")

func _modal(s: Vector2,title: String,subtitle: String) -> void:
	draw_rect(Rect2(Vector2(s.x*0.08,s.y*0.10),Vector2(s.x*0.84,s.y*0.82)),Color("#1e1c36"),true,22)
	_text(Vector2(s.x*0.13,s.y*0.19),title,30,Color("#b6ff2e"))
	_text(Vector2(s.x*0.13,s.y*0.225),subtitle,12,Color("#aaa6c4"))

func _text(pos: Vector2,text_value: String,size: int,color: Color) -> void:
	draw_string(ThemeDB.fallback_font,pos,text_value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

func _btn(rect: Rect2,label: String,action: String,active: bool=false,tint: Color=Color("#302b4b")) -> void:
	var color := Color("#a8ff1e") if active else tint
	draw_rect(rect,color,true,11)
	if active:
		for i in range(4):
			draw_line(rect.position+Vector2(float(i)*32,0),rect.position+Vector2(float(i)*32-18,rect.size.y),Color("#141326",0.08),1.0)
	var text_color := Color("#141326") if active else Color.WHITE
	_text(rect.position+Vector2(13,rect.size.y*0.66),label,15,text_color)
	buttons.append({"rect":rect,"action":action})

func _input(event: InputEvent) -> void:
	var pressed := false
	var point := Vector2.ZERO
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		pressed=true
		point=event.position
	elif event is InputEventScreenTouch and event.pressed:
		pressed=true
		point=event.position
	if not pressed: return
	for b in buttons:
		if b.rect.has_point(point):
			_action(str(b.action))
			return
	if screen=="game" and board_rect.has_point(point) and notice_time<=0.0 and edit_time<=0.0:
		var cell := board_rect.size.x/8.0
		var p := Vector2i(int((point.x-board_rect.position.x)/cell),int((point.y-board_rect.position.y)/cell))
		_move_click(p)

func _action(action: String) -> void:
	if action.begins_with("track"):
		var idx := int(action.trim_prefix("track"))
		audio.preview(idx)
		return
	if action.begins_with("select_track"):
		inventory_selected=int(action.trim_prefix("select_track"))
		queue_redraw()
		return
	match action:
		"title","lobby","inventory","mastery","setup":
			screen=action
		"go_lobby":
			screen="lobby"
		"local","start":
			bot=(action=="start")
			game.reset()
			selected=Vector2i(-1,-1)
			moves.clear()
			hype=0.0
			notice=""
			vs_mode="БОТ · "+difficulty.to_upper() if bot else "ЛОКАЛЬНАЯ ПАРТИЯ"
			screen="vs"
			vs_time=1.4
			if bot and bot_side=="w":
				_bot_move()
		"white":
			bot_side="b"
		"black":
			bot_side="w"
		"diff0":
			difficulty="Easy"
		"diff1":
			difficulty="Medium"
		"diff2":
			difficulty="Hard"
		"threat":
			threats=not threats
		"boost":
			hype_boost=not hype_boost
			hype=minf(100.0,hype*1.5) if hype_boost else hype
		"preview":
			audio.preview(inventory_selected)
		"equip":
			if inventory_filter=="Белый": white_track=inventory_selected
			elif inventory_filter=="Черный": black_track=inventory_selected
			else:
				white_track=inventory_selected
				black_track=inventory_selected
			_save()
			_play_turn_track()
		"filter_all":
			inventory_filter="Все"
		"filter_white":
			inventory_filter="Белый"
		"filter_black":
			inventory_filter="Черный"
		"tab0":
			inventory_tab="Фонк"
		"tab1":
			inventory_tab="Доски"
		"tab2":
			inventory_tab="Фигуры"
		"tab3":
			inventory_tab="Ауры"
	queue_redraw()

func _move_click(p: Vector2i) -> void:
	if selected.x<0:
		if game.piece_at(p)!="" and game.piece_at(p)[0]==game.turn:
			selected=p
			moves=game.legal_moves(p)
	else:
		if moves.has(p):
			var moving := game.piece_at(selected)
			var result: Dictionary=game.make_move(selected,p)
			selected=Vector2i(-1,-1)
			moves.clear()
			if result.ok:
				_register_move_events(moving,result)
				hype=minf(100.0,hype+(18.0 if result.captured!="" else 7.0)*(1.5 if hype_boost else 1.0))
				audio.play_drop(white_track if moving[0]=="w" else black_track)
				if result.mate:
					_show_edit("МАТ  ·  ♛",Color("#ffd36b"))
				elif result.check:
					_show_edit("ШАХ!",Color("#ff9b55"))
				elif result.captured!="":
					_show_edit("ВЗЯТИЕ!",Color("#b6ff2e"),moving,result.captured)
				elif result.get("event","")!="":
					_show_edit(str(result.event),Color("#d5a0ff"))
				elif result.special=="promotion":
					_show_edit("ПРЕВРАЩЕНИЕ  ·  ♛",Color("#ffd36b"))
				_save()
				_play_turn_track()
				if bot and game.turn==bot_side and not result.mate:
					_bot_move()
		else:
			selected=Vector2i(-1,-1)
			moves.clear()
	queue_redraw()

func _register_move_events(moving: String,result: Dictionary) -> void:
	if result.captured!="":
		var key := moving.substr(1,1)
		mastery[key]=int(mastery.get(key,0))+1
		if key=="P": stats.captures_pawn+=1
		if key=="B": stats.captures_bishop+=1
		if key=="K": stats.captures_king+=1
	if result.check and moving[1]=="Q":
		stats.checks_queen+=1
	if result.special=="promotion":
		_show_edit("ПРЕВРАЩЕНИЕ",Color("#ffd36b"))
	if moving[1]=="R" and result.captured!="":
		stats.rook_sacrifice+=1
	# A fork is counted when the moved piece attacks at least two valuable enemy pieces.
	var last: Dictionary=game.history.back()
	var origin: Vector2i=last.to
	var attacked := 0
	for y in range(8):
		for x in range(8):
			var p := Vector2i(x,y)
			var target := game.piece_at(p)
			if target!="" and target[0]!=moving[0] and target[1] in ["Q","R","K"] and game.is_square_attacked(p,moving[0]):
				attacked+=1
	if attacked>=2 and moving[1]=="N":
		stats.forks+=1
		result["event"]="ВИЛКА!"
	if result.mate:
		_show_edit("МАТ  ·  КОРОНА",Color("#ffd36b"))

func _show_edit(text_value: String,color: Color,attacker: String="wN",victim: String="bP") -> void:
	edit_text=text_value
	edit_color=color
	edit_attacker=attacker if attacker!="" else "wN"
	edit_victim=victim if victim!="" else "bP"
	edit_elapsed=0.0
	edit_time=1.15
	if edit_fx != null: edit_fx.visible = true
	notice=text_value
	notice_time=1.15

func _bot_move() -> void:
	var all := game.all_legal_moves()
	if all.is_empty(): return
	var best: Dictionary=all[randi()%all.size()]
	if difficulty!="Easy":
		var best_score := -9999.0
		for m in all:
			var captured := game.piece_at(m.to)
			var score := 0.0
			if captured!="":
				score=float({"P":1,"N":3,"B":3,"R":5,"Q":9,"K":20}.get(captured.substr(1,1),0))*10.0
			if difficulty=="Hard":
				var opponent_attacks := game.is_square_attacked(m.to,"w" if bot_side=="b" else "b")
				if opponent_attacks: score-=3.0
			score+=randf()*(2.0 if difficulty=="Medium" else 0.25)
			if score>best_score:
				best_score=score
				best=m
	var result: Dictionary=game.make_move(best.from,best.to)
	if result.ok:
		_register_move_events(best_piece_before(best.from),result)
		audio.play_drop(black_track if bot_side=="b" else white_track)
		if result.mate: _show_edit("БОТ: МАТ",Color("#ffd36b"))
		elif result.check: _show_edit("БОТ: ШАХ",Color("#ff9b55"))
		elif result.captured!="": _show_edit("БОТ: ВЗЯТИЕ",Color("#b6ff2e"),best_piece_before(best.from),result.captured)
		elif result.get("event","")!="": _show_edit(str(result.event),Color("#d5a0ff"))
		_play_turn_track()

func best_piece_before(from: Vector2i) -> String:
	# The bot piece is still present at its destination after the move.
	var to: Vector2i=game.history.back().to
	return game.piece_at(to)

func _play_turn_track() -> void:
	var idx := white_track if game.turn=="w" else black_track
	if turn_track!=idx:
		turn_track=idx
		track=idx
		_sync_arena_shader()
		audio.play_track(idx)

func _load() -> void:
	if not FileAccess.file_exists("user://save.json"): return
	var f := FileAccess.open("user://save.json",FileAccess.READ)
	var data=JSON.parse_string(f.get_as_text())
	if data is Dictionary:
		white_track=clampi(int(data.get("white_track",data.get("track",0))),0,7)
		black_track=clampi(int(data.get("black_track",2)),0,7)
		track=white_track
		var saved=data.get("mastery",mastery)
		if saved is Dictionary: mastery=saved
		var saved_stats=data.get("stats",stats)
		if saved_stats is Dictionary: stats=saved_stats

func _save() -> void:
	var f := FileAccess.open("user://save.json",FileAccess.WRITE)
	f.store_string(JSON.stringify({"track":white_track,"white_track":white_track,"black_track":black_track,"mastery":mastery,"stats":stats}))

func _sync_arena_shader() -> void:
	if arena_bg == null: return
	var shader_path := "res://shaders/arena_flow.gdshader"
	match track:
		0: shader_path = "res://shaders/eclipse.gdshader"
		1: shader_path = "res://shaders/crystal_tunnel.gdshader"
		2: shader_path = "res://shaders/galaxy.gdshader"
	var shader_resource = load(shader_path)
	if shader_resource is Shader:
		var material := ShaderMaterial.new()
		material.shader = shader_resource
		arena_bg.material = material


func _piece_texture(code: String) -> Texture2D:
	if sprite_cache.has(code):
		return sprite_cache[code] as Texture2D
	var path := "res://assets/pieces/" + code + ".svg"
	var texture := load(path) as Texture2D
	if texture != null:
		sprite_cache[code] = texture
	return texture

func _draw_piece(code: String, rect: Rect2, rotation: float=0.0) -> void:
	var texture := _piece_texture(code)
	if texture == null:
		return
	draw_set_transform(rect.get_center(),rotation,Vector2(rect.size.x/128.0,rect.size.y/128.0))
	draw_texture(texture,Vector2(-64,-64))
	draw_set_transform(Vector2.ZERO,0.0,Vector2.ONE)

func _draw_edit_scene(s: Vector2) -> void:
	var progress := clampf(1.0-edit_time/1.15,0.0,1.0)
	var impact := sin(progress*PI)
	var center := Vector2(s.x*0.5,s.y*0.43)
	var approach := clampf(progress/0.38,0.0,1.0)
	var recoil := clampf((progress-0.38)/0.62,0.0,1.0)
	var attacker_x := lerpf(-s.x*0.27,-18.0,approach) if progress<=0.38 else lerpf(-18.0,-s.x*0.13,recoil)
	var victim_x := lerpf(s.x*0.25,28.0,approach) if progress<=0.38 else lerpf(28.0,s.x*0.32,recoil)
	var attacker_pos := center+Vector2(attacker_x,sin(progress*TAU*2.0)*18.0)
	var victim_pos := center+Vector2(victim_x,sin(progress*TAU*2.0+0.8)*20.0)
	var attacker_size := Vector2(minf(154.0,s.y*0.28),minf(154.0,s.y*0.28))
	var victim_size := attacker_size*0.86
	var spin := sin(progress*PI*3.2)*0.62*(1.0-progress*0.35)
	_draw_piece(edit_attacker,Rect2(attacker_pos-attacker_size*0.5,attacker_size),spin)
	_draw_piece(edit_victim,Rect2(victim_pos-victim_size*0.5,victim_size),-spin*1.8)
	for i in range(18):
		var seed := float(i)*2.399
		var distance := 18.0+progress*115.0+fposmod(float(i*13),17.0)
		var p := center+Vector2(cos(seed),sin(seed))*distance
		draw_circle(p,maxf(1.2,4.0*(1.0-progress)),Color("#ffd36b",1.0-progress*0.55))
		if i%3==0:
			draw_line(p,p+Vector2(cos(seed+0.7),sin(seed+0.7))*12.0,Color("#ff6a9a",1.0-progress),2.0)
	draw_circle(center,22.0+impact*24.0,Color("#f6dcff",0.20+impact*0.32))
