extends RefCounted
var board: Array = []
var turn := "w"
var ep := Vector2i(-1, -1)
var castle := {"wK":true,"wQ":true,"bK":true,"bQ":true}
var history: Array[Dictionary] = []

func reset() -> void:
	board = []
	var back := ["R","N","B","Q","K","B","N","R"]
	for y in range(8):
		var row: Array[String] = []
		for x in range(8):
			var p := ""
			if y == 0: p = "b" + back[x]
			elif y == 1: p = "bP"
			elif y == 6: p = "wP"
			elif y == 7: p = "w" + back[x]
			row.append(p)
		board.append(row)
	turn = "w"
	ep = Vector2i(-1,-1)
	castle = {"wK":true,"wQ":true,"bK":true,"bQ":true}
	history.clear()

func piece_at(p: Vector2i) -> String:
	if p.x < 0 or p.x > 7 or p.y < 0 or p.y > 7: return ""
	return board[p.y][p.x]

func legal_moves(from: Vector2i) -> Array[Vector2i]:
	var piece := piece_at(from)
	var out: Array[Vector2i] = []
	if piece == "" or piece[0] != turn: return out
	for y in range(8):
		for x in range(8):
			var to := Vector2i(x,y)
			if _pseudo(from,to,piece) and _safe_after(from,to): out.append(to)
	return out

func _pseudo(a: Vector2i,b: Vector2i,p: String) -> bool:
	if a == b: return false
	var dx := b.x-a.x
	var dy := b.y-a.y
	var target := piece_at(b)
	if target != "" and target[0] == p[0]: return false
	match p[1]:
		"P":
			var d := -1 if p[0] == "w" else 1
			if dx == 0 and target == "":
				if dy == d: return true
				if dy == 2*d and a.y == (6 if p[0] == "w" else 1) and piece_at(Vector2i(a.x,a.y+d)) == "": return true
			if abs(dx)==1 and dy==d and (target!="" or b==ep): return true
		"N": return abs(dx)*abs(dy)==2
		"K":
			if max(abs(dx),abs(dy))==1: return true
			if dy==0 and abs(dx)==2 and not is_in_check(turn):
				var side := p[0]
				var king_side := dx>0
				var key := side+("K" if king_side else "Q")
				var rook_x := 7 if king_side else 0
				if not castle[key] or piece_at(Vector2i(rook_x,a.y)) != side+"R": return false
				var step := 1 if king_side else -1
				for x in range(a.x+step,rook_x,step):
					if piece_at(Vector2i(x,a.y))!="": return false
				return not is_square_attacked(Vector2i(a.x+step,a.y),_opp(side)) and not is_square_attacked(Vector2i(a.x+2*step,a.y),_opp(side))
		"B":
			if abs(dx)!=abs(dy): return false
		"R":
			if dx!=0 and dy!=0: return false
		"Q":
			if dx!=0 and dy!=0 and abs(dx)!=abs(dy): return false
	if p[1] in ["B","R","Q"]:
		var step := Vector2i(sign(dx),sign(dy))
		var at := a+step
		while at!=b:
			if piece_at(at)!="": return false
			at += step
		return true
	return false

func _safe_after(a: Vector2i,b: Vector2i) -> bool:
	var snap := _snapshot()
	_apply(a,b)
	var safe := not is_in_check(turn)
	_restore(snap)
	return safe

func all_legal_moves() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for y in range(8):
		for x in range(8):
			var a := Vector2i(x,y)
			for b in legal_moves(a): out.append({"from":a,"to":b})
	return out

func is_square_attacked(sq: Vector2i, by: String) -> bool:
	for y in range(8):
		for x in range(8):
			var a := Vector2i(x,y)
			var p := piece_at(a)
			if p!="" and p[0]==by and _attacks(a,sq,p): return true
	return false

func _attacks(a: Vector2i,b: Vector2i,p: String) -> bool:
	var dx:=b.x-a.x
	var dy:=b.y-a.y
	match p[1]:
		"P": return abs(dx)==1 and dy==(-1 if p[0]=="w" else 1)
		"N": return abs(dx)*abs(dy)==2
		"K": return max(abs(dx),abs(dy))==1
		"B":
			if abs(dx)!=abs(dy): return false
		"R":
			if dx!=0 and dy!=0: return false
		"Q":
			if dx!=0 and dy!=0 and abs(dx)!=abs(dy): return false
	var step:=Vector2i(sign(dx),sign(dy))
	var at:=a+step
	while at!=b:
		if piece_at(at)!="": return false
		at+=step
	return true

func is_in_check(side: String) -> bool:
	for y in range(8):
		for x in range(8):
			if piece_at(Vector2i(x,y))==side+"K":
				return is_square_attacked(Vector2i(x,y),_opp(side))
	return false

func make_move(a: Vector2i,b: Vector2i) -> Dictionary:
	if not legal_moves(a).has(b): return {"ok":false}
	var moving:=piece_at(a)
	var captured:=piece_at(b)
	var special:=""
	if moving[1]=="P" and b==ep and captured=="":
		var cap:=Vector2i(b.x,b.y+(1 if moving[0]=="w" else -1))
		captured=piece_at(cap)
		board[cap.y][cap.x]=""
		special="en_passant"
	if moving[1]=="K" and abs(b.x-a.x)==2:
		var rx:=7 if b.x==6 else 0
		var nx:=5 if b.x==6 else 3
		board[a.y][nx]=board[a.y][rx]
		board[a.y][rx]=""
		special="castle"
	_apply(a,b)
	if moving[1]=="P" and b.y in [0,7]:
		board[b.y][b.x]=moving[0]+"Q"
		special="promotion"
	if moving=="wK": castle.wK=false; castle.wQ=false
	if moving=="bK": castle.bK=false; castle.bQ=false
	if a==Vector2i(0,7) or b==Vector2i(0,7): castle.wQ=false
	if a==Vector2i(7,7) or b==Vector2i(7,7): castle.wK=false
	if a==Vector2i(0,0) or b==Vector2i(0,0): castle.bQ=false
	if a==Vector2i(7,0) or b==Vector2i(7,0): castle.bK=false
	ep=Vector2i(a.x,(a.y+b.y)/2) if moving[1]=="P" and abs(b.y-a.y)==2 else Vector2i(-1,-1)
	history.append({"from":a,"to":b,"piece":moving,"captured":captured,"special":special})
	turn=_opp(turn)
	var moves:=all_legal_moves()
	return {"ok":true,"piece":moving,"captured":captured,"special":special,"check":is_in_check(turn),"mate":is_in_check(turn) and moves.is_empty(),"stalemate":not is_in_check(turn) and moves.is_empty()}

func _apply(a:Vector2i,b:Vector2i)->void:
	board[b.y][b.x]=board[a.y][a.x]
	board[a.y][a.x]=""

func _snapshot()->Dictionary:
	return {"board":board.duplicate(true),"turn":turn,"ep":ep,"castle":castle.duplicate()}

func _restore(s:Dictionary)->void:
	board=s.board; turn=s.turn; ep=s.ep; castle=s.castle

func _opp(s:String)->String: return "b" if s=="w" else "w"
