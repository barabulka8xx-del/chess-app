extends Control
const Core = preload("res://scripts/core/chess_core.gd")
const AudioMgr = preload("res://scripts/audio/phonk_manager.gd")
const TRACKS = ["Lua na Praça","Направление","Uranium","Perigosa","Rebola","Райя","Зора","Mysterious Game"]
const GLYPHS = {"wK":"♔","wQ":"♕","wR":"♖","wB":"♗","wN":"♘","wP":"♙","bK":"♚","bQ":"♛","bR":"♜","bB":"♝","bN":"♞","bP":"♟"}
const PALETTES = [ ["#5b203a","#d9b99b"], ["#16336b","#a8dfff"], ["#1e4938","#dce9c2"], ["#512018","#f3b15d"], ["#35134d","#e5a6ff"], ["#3b2b68","#d8ceff"], ["#12434a","#a9f2dc"], ["#1b1932","#d8d5ef"] ]
var game = Core.new()
var audio: Node
var screen := "title"
var selected := Vector2i(-1,-1)
var moves: Array[Vector2i] = []
var track := 0
var hype := 0.0
var bot := false
var bot_side := "b"
var difficulty := "Medium"
var threats := false
var notice := ""
var notice_time := 0.0
var board_rect := Rect2()
var mastery := {"P":0,"N":0,"B":0,"R":0,"Q":0,"K":0}
var buttons: Array[Dictionary] = []

func _ready():
	audio=AudioMgr.new(); add_child(audio)
	_load()
	get_viewport().size_changed.connect(queue_redraw)
	queue_redraw()

func _process(delta):
	if notice_time>0:
		notice_time-=delta
		if notice_time<=0: notice=""
	queue_redraw()

func _draw():
	buttons.clear()
	var s=get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO,s),Color("#141326"))
	for i in range(15):
		var x=fposmod(i*157.0+Time.get_ticks_msec()*0.012,s.x+160)-80
		draw_line(Vector2(x,0),Vector2(x-260,s.y),Color(PALETTES[track][0],0.18),2)
	match screen:
		"title": _title(s)
		"lobby": _lobby(s)
		"setup": _setup(s)
		"game": _game(s)
		"inventory": _inventory(s)
		"mastery": _mastery(s)

func _title(s):
	_text(Vector2(65,s.y*0.38),"ФОНК",64,Color.WHITE)
	_text(Vector2(65,s.y*0.49),"ШАХМАТЫ",64,Color("#a8ff1e"))
	_text(Vector2(68,s.y*0.56),"CHESS  /  PHONK  /  OFFLINE",16,Color("#aaa7c6"))
	draw_circle(Vector2(s.x*.72,s.y*.5),s.y*.28,Color("#65369b",.35))
	_text(Vector2(s.x*.61,s.y*.66),"♞",190,Color("#f5f2ff"))
	_btn(Rect2(68,s.y*.69,280,62),"ИГРАТЬ", "lobby")

func _lobby(s):
	_text(Vector2(38,55),"ФОНК ШАХМАТЫ",30,Color.WHITE)
	_btn(Rect2(40,90,200,48),"ИНВЕНТАРЬ","inventory")
	_btn(Rect2(40,150,200,48),"МАСТЕРСТВА","mastery")
	_board(Rect2(s.x*.37,s.y*.18, s.y*.62,s.y*.62),false)
	_text(Vector2(s.x*.38,s.y*.13),"♫  "+TRACKS[track],18,Color("#b6ff2e"))
	_btn(Rect2(s.x-275,s.y*.34,230,60),"ИГРАТЬ ВДВОЁМ","local")
	_btn(Rect2(s.x-275,s.y*.46,230,60),"СЫГРАТЬ С БОТОМ","setup")
	_btn(Rect2(40,s.y-65,140,42),"НАЗАД","title")

func _setup(s):
	_panel(s,"СЫГРАТЬ С БОТОМ")
	_btn(Rect2(s.x*.32,s.y*.28,150,50),"БЕЛЫЙ","white")
	_btn(Rect2(s.x*.52,s.y*.28,150,50),"ЧЁРНЫЙ","black")
	for i in range(3): _btn(Rect2(s.x*.31+i*145,s.y*.42,130,46),["EASY","MEDIUM","HARD"][i],"diff"+str(i))
	_btn(Rect2(s.x*.4,s.y*.55,240,48),"УГРОЗЫ: "+("ВКЛ" if threats else "ВЫКЛ"),"threat")
	_btn(Rect2(s.x*.4,s.y*.68,240,56),"НАЧАТЬ","start")
	_btn(Rect2(30,s.y-60,130,42),"НАЗАД","lobby")

func _game(s):
	_text(Vector2(30,38),"●  "+("ШАХ" if game.is_in_check(game.turn) else ("ВАШ ХОД" if (not bot or game.turn!=bot_side) else "ХОД БОТА")),20,Color("#b6ff2e"))
	_text(Vector2(s.x-270,38),TRACKS[track],18,Color("#d8aaff"))
	var side=minf(s.y-125,s.x*.62)
	board_rect=Rect2((s.x-side)*.5,(s.y-side)*.5+12,side,side)
	_board(board_rect,true)
	draw_rect(Rect2(board_rect.position.x-42,board_rect.position.y,14,side),Color("#25213c"),true,7)
	draw_rect(Rect2(board_rect.position.x-40,board_rect.position.y+side*(1-hype/100),10,side*hype/100),Color("#ff6b24"),true,5)
	_text(Vector2(board_rect.position.x-62,board_rect.end.y+22),"HYPE",12,Color.WHITE)
	_btn(Rect2(board_rect.end.x+20,board_rect.end.y-48,90,42),"1.5×","boost")
	_btn(Rect2(25,s.y-58,130,40),"В ЛОББИ","lobby")
	if notice!="":
		draw_rect(Rect2(0,0,s.x,s.y),Color(0.03,0.02,0.08,.62))
		_text(s*.5+Vector2(-170,12),notice,38,Color.WHITE)

func _board(r:Rect2,interactive:bool):
	var cell=r.size.x/8
	for y in range(8):
		for x in range(8):
			var pos=Vector2(x,y); var rect=Rect2(r.position+pos*cell,Vector2.ONE*cell)
			var light=Color(PALETTES[track][1]) if (x+y)%2==0 else Color(PALETTES[track][0])
			draw_rect(rect,light)
			if interactive and selected==Vector2i(x,y): draw_rect(rect,Color("#a8ff1e",.48))
			if interactive and moves.has(Vector2i(x,y)): draw_circle(rect.get_center(),cell*.11,Color("#a8ff1e",.8))
			var p=game.piece_at(Vector2i(x,y))
			if p!="":
				var col=Color("#f5f3ff") if p[0]=="w" else Color("#33313f")
				_text(rect.position+Vector2(cell*.12,cell*.82),GLYPHS[p],int(cell*.76),Color("#090812"))
				_text(rect.position+Vector2(cell*.08,cell*.77),GLYPHS[p],int(cell*.70),col)

func _inventory(s):
	_panel(s,"ИНВЕНТАРЬ  ·  ВСЁ ОТКРЫТО")
	for i in range(8):
		var x=55+(i%4)*205; var y=135+int(i/4)*175
		draw_rect(Rect2(x,y,180,135),Color("#211e3b"),true,14)
		draw_circle(Vector2(x+90,y+52),36,Color(PALETTES[i][0]))
		draw_circle(Vector2(x+90,y+52),26,Color("#141326"))
		_text(Vector2(x+12,y+116),TRACKS[i],14,Color.WHITE)
	_btn(Rect2(s.x-245,200,200,48),"ПРЕВЬЮ","preview")
	_btn(Rect2(s.x-245,260,200,48),"ВЫБРАТЬ","choose")
	_btn(Rect2(25,s.y-58,130,40),"НАЗАД","lobby")

func _mastery(s):
	_panel(s,"МАСТЕРСТВА")
	var names=["ПЕШКА · 8 ВЗЯТИЙ","РЫЦАРЬ · 2 ВИЛКИ","ЕПИСКОП · 6 ВЗЯТИЙ","ЛАДЬЯ · ЖЕРТВА","КОРОЛЕВА · 8 ШАХОВ","КОРОЛЬ · 3 ВЗЯТИЯ"]
	for i in range(6):
		var x=65+(i%3)*370; var y=125+int(i/3)*205
		draw_rect(Rect2(x,y,330,150),Color("#211e3b"),true,14)
		_text(Vector2(x+18,y+42),names[i],19,Color.WHITE)
		draw_rect(Rect2(x+18,y+85,290,12),Color("#393451"),true,6)
		draw_rect(Rect2(x+18,y+85,290*minf(1.0,float(mastery.values()[i])/8),12),Color("#a8ff1e"),true,6)
	_btn(Rect2(25,s.y-58,130,40),"НАЗАД","lobby")

func _panel(s,title):
	draw_rect(Rect2(s*.12,s*.12,s*.76,s*.76),Color("#1e1c36"),true,22)
	_text(Vector2(s.x*.16,s.y*.22),title,30,Color("#b6ff2e"))

func _text(pos,text,size,color):
	draw_string(ThemeDB.fallback_font,pos,str(text),HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

func _btn(rect,label,action):
	draw_rect(rect,Color("#a8ff1e") if action in ["lobby","start"] else Color("#302b4b"),true,12)
	_text(rect.position+Vector2(13,rect.size.y*.66),label,17,Color("#141326") if action in ["lobby","start"] else Color.WHITE)
	buttons.append({"rect":rect,"action":action})

func _input(event):
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		for b in buttons:
			if b.rect.has_point(event.position): _action(b.action); return
		if screen=="game" and board_rect.has_point(event.position):
			var cell=board_rect.size.x/8
			var p=Vector2i(int((event.position.x-board_rect.position.x)/cell),int((event.position.y-board_rect.position.y)/cell))
			_move_click(p)

func _action(a):
	match a:
		"title","lobby","inventory","mastery","setup": screen=a
		"local","start":
			bot=(a=="start")
			game.reset(); selected=Vector2i(-1,-1); moves.clear(); hype=0; screen="game"
			if bot and bot_side=="w": _bot_move()
		"white": bot_side="b"
		"black": bot_side="w"
		"diff0": difficulty="Easy"
		"diff1": difficulty="Medium"
		"diff2": difficulty="Hard"
		"threat": threats=not threats
		"boost": hype=minf(100,hype*1.5)
		"preview": audio.preview(track)
		"choose": track=(track+1)%8; _save()
	queue_redraw()

func _move_click(p):
	if selected.x<0:
		if game.piece_at(p)!="" and game.piece_at(p)[0]==game.turn: selected=p; moves=game.legal_moves(p)
	else:
		if moves.has(p):
			var result=game.make_move(selected,p)
			selected=Vector2i(-1,-1); moves.clear()
			if result.ok:
				hype=minf(100,hype+ (18 if result.captured!="" else 7))
				audio.play_drop(track)
				if result.mate: notice="CHECKMATE  ·  ПОБЕДА"
				elif result.check: notice="CHECK!"
				elif result.captured!="": notice="CAPTURE!"
				notice_time=1.4
				if bot and game.turn==bot_side: _bot_move()
		else:
			selected=Vector2i(-1,-1); moves.clear()
	queue_redraw()

func _bot_move():
	var all=game.all_legal_moves()
	if all.is_empty(): return
	var best=all[randi()%all.size()]
	if difficulty!="Easy":
		var best_score=-9999
		for m in all:
			var captured=game.piece_at(m.to)
			var score=0
			if captured!="": score= {"P":1,"N":3,"B":3,"R":5,"Q":9,"K":20}.get(captured.substr(1,1),0)
			score+=randf()* (2.0 if difficulty=="Medium" else .4)
			if score>best_score: best_score=score; best=m
	var result=game.make_move(best.from,best.to)
	if result.check: notice="БОТ: ШАХ"; notice_time=1.0

func _load():
	if FileAccess.file_exists("user://save.json"):
		var f=FileAccess.open("user://save.json",FileAccess.READ)
		var data=JSON.parse_string(f.get_as_text())
		if data is Dictionary: track=int(data.get("track",0)); mastery=data.get("mastery",mastery)

func _save():
	var f=FileAccess.open("user://save.json",FileAccess.WRITE)
	f.store_string(JSON.stringify({"track":track,"mastery":mastery}))
