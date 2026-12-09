extends SceneTree
## Plano 2, F3 (núcleo decidido): as FOTOS do que a jogadora vê de novo, na arena a sério (arena.tscn com o HUD, o
## Estado e a Rede, sem servidor — as mensagens têm a forma exacta do servidor: sala.js partesDoDano/formulaDoAtaque,
## contador-vd.js; os testes do servidor provam que ele as gera assim).
##
##  1. Item 1 + 2: um ataque que ACERTA (dano partido por tipo + fórmula) e um que ERRA (fórmula com Desvantagem 1),
##     a 1920×1080 e no ecrã de telemóvel (844×390; a V1.0 do telemóvel do Mestre [FALTA] — RESOLUCOES=LxA,LxA muda).
##     Cada foto tira-se 500 ms depois do evento (P3 §B3).
##  2. Item 3: a caixa V/D nos casos das P-VD-1..4 (painel aberto), e os dois vermelhos juntos (§1.4).
##  3. A bateria do OCR: 20 fotos a 500 ms, 5 em cada um de 4 fundos (dia, noite, neve, nevoeiro) — com o que se espera
##     ler em ESPERADO.json (o OCR do Windows corre fora, ferramentas/ocr.ps1 + conferir-ocr.py da sede).
##
## Só com janela. CAPTURAS=<pasta> (obrigatório). Código de saída 0 se tudo o que se confere aqui passa.

const CASA_DELA := Vector2i(24, 24)
const CASA_ORC := Vector2i(25, 24)
const ESPERA_S := 0.5

var _total := 0
var _falhas := 0
var _rede: Node
var _seq := 0
var _pasta := ""
var _arena
var _hud
var _esperado: Array = []
var _rev := 6


func _init() -> void:
	process_frame.connect(_correr, CONNECT_ONE_SHOT)


func _ok(cond: bool, nome: String) -> void:
	_total += 1
	if cond:
		print("  ok    ", nome)
	else:
		_falhas += 1
		printerr("  FALHA ", nome)


func _receber(msg: Dictionary) -> void:
	msg["v"] = 2
	msg["roomId"] = "sala-teste"
	_rede._ao_receber(JSON.stringify(msg))


func _evento(tipo: String, dados: Dictionary) -> void:
	_seq += 1
	_receber({"type": "ROOM_EVENT", "seq": _seq, "revision": _rev, "ts": "2026-12-08T06:00:00.000Z", "tipo": tipo, "dados": dados})


func _figura(id: String, nome: String, lado: String, c: Vector2i, orientacao: String) -> Dictionary:
	return {"id": id, "nomePublico": nome, "lado": lado, "x": c.x, "y": c.y, "orientacao": orientacao, "visivel": "de_pe",
		"visual": {"glb": null, "alturaM": 2.25 if lado == "jogadora" else 2.6, "marcador": "marcador"}}


func _quadros(n: int) -> void:
	for i in n:
		await process_frame


## O rectângulo de um Control em píxeis REAIS da janela (a transformação final do ecrã × a do controlo).
func _rect_real(c: Control) -> Rect2:
	return root.get_final_transform() * c.get_global_transform_with_canvas() * Rect2(Vector2.ZERO, c.size)


## Recorta `zona` (px reais, com folga) da imagem e grava-a a 2× — o que o OCR lê (a linha da fórmula; os números).
func _recorte(img: Image, zona: Rect2, folga: float, nome: String) -> String:
	var r := Rect2i(zona.grow(folga)).intersection(Rect2i(Vector2i.ZERO, img.get_size()))
	if not r.has_area():
		return ""
	var corte := img.get_region(r)
	corte.resize(r.size.x * 2, r.size.y * 2, Image.INTERPOLATE_CUBIC)
	var caminho := _pasta.path_join(nome + ".png")
	corte.save_png(caminho)
	return caminho.get_file()


func _foto(nome: String) -> String:
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	var caminho := _pasta.path_join(nome + ".png")
	img.save_png(caminho)
	print("  foto  ", caminho, "  ", img.get_size())
	return caminho


## A forma exacta do servidor (contador-vd.js contadorVD).
func _vd(fontes: Array) -> Dictionary:
	var v := 0
	var d := 0
	var lista: Array = []
	for f in fontes:
		var lado: String = "vantagem" if f[0] in ["elevado", "flanco", "oportunidade"] else "desvantagem"
		if lado == "vantagem":
			v += int(f[1])
		else:
			d += int(f[1])
		lista.append({"fonte": f[0], "lado": lado, "niveis": int(f[1])})
	var liq := v - d
	return {"estado": "vantagem" if liq > 0 else "desvantagem" if liq < 0 else "neutro", "numero": absi(liq), "liquido": liq,
		"vantagem": v, "desvantagem": d, "anula": mini(v, d), "fontes": lista}


## Um ataque DELA, como o servidor o manda à própria (+ o dano por tipo se acerta). Devolve o que o OCR tem de ler.
func _ataque(acerta: bool, faces: Array, bonus: int, niveis: int, partes: Array) -> Dictionary:
	var ajuste := 2 * niveis
	var resultados: Array = []
	for c in faces:
		var soma := 0
		for x in c:
			soma += int(x)
		resultados.append(soma + bonus + ajuste)  # (só para MONTAR a mensagem de prova, como o motor a monta)
	var total: int = resultados[0]
	for r in resultados:
		total = maxi(total, r) if niveis > 0 else mini(total, r) if niveis < 0 else total
	var formula := {"expressao": "1d20+%d" % bonus, "conjuntos": faces, "bonus": bonus, "ajusteVD": ajuste, "niveisVD": niveis,
		"resultados": resultados, "total": total}
	_evento("ataque", {"atacanteId": "j1", "alvoId": "c1", "arma": "chicote-teste", "resultado": "acerto" if acerta else "erro",
		"ataqueDeOportunidade": false, "total": total, "faces": faces[0], "expressao": formula.expressao, "formula": formula})
	var valor := 0
	if acerta:
		for p in partes:
			valor += int(p.valor)
		var tipos: Array = []
		for p in partes:
			tipos.append(p.tipo)
		_evento("dano", {"alvoId": "c1", "autorId": "j1", "valor": valor, "tipos": tipos, "partes": partes})
	var numeros: Array = []
	for p in partes if acerta else []:
		numeros.append(str(p.valor))
	return {"formula": formula.expressao, "total": "Total %d" % total, "faces": faces, "danos": numeros, "aviso": _hud._aviso.text}


func _limpar_numeros() -> void:
	for c in _hud._numeros.get_children():
		c.free()


func _correr() -> void:
	if DisplayServer.get_name() == "headless":
		print("fotos_plano2_f3: sem janela não há fotos. Correr com janela.")
		quit(0)
		return
	_pasta = OS.get_environment("CAPTURAS")
	if _pasta == "":
		printerr("CAPTURAS=<pasta> em falta")
		quit(2)
		return
	DirAccess.make_dir_recursive_absolute(_pasta)
	var resolucoes: Array = [Vector2i(1920, 1080), Vector2i(844, 390)]
	var pedido := OS.get_environment("RESOLUCOES")
	if pedido != "":
		resolucoes = []
		for r in pedido.split(","):
			var p := r.split("x")
			resolucoes.append(Vector2i(int(p[0]), int(p[1])))
	_rede = root.get_node("Rede")
	root.size = resolucoes[0]
	await process_frame
	_rede.persistir = false
	_rede.papel = "jogadora"
	_rede._ativo = true  # a arena chama Rede.iniciar(): sem isto, ia ligar-se a um servidor
	_rede.estado_ligacao = _rede.Ligacao.NA_MESA
	_rede._ws = WebSocketPeer.new()
	_receber({"type": "ROOM_WELCOME", "seatId": "s1", "seatToken": "t", "papel": "jogadora"})
	_arena = (load("res://cenas/arena/arena.tscn") as PackedScene).instantiate()
	root.add_child(_arena)
	await _quadros(4)
	_seq += 1
	_receber({
		"type": "ROOM_SNAPSHOT", "seq": _seq, "revision": 5, "ts": "2026-12-08T06:00:00.000Z", "fase": "combate",
		"mapa": {"largura": 50, "altura": 50, "casaM": 1.5},
		"figuras": [_figura("j1", "Arqueira de Bancada", "jogadora", CASA_DELA, "E"), _figura("c1", "Orc 1", "criatura", CASA_ORC, "W")],
		"iniciativa": ["j1", "c1"], "vezId": "j1", "rodada": 1,
		"ambiente": {"clima": "limpo", "luz": "dia"}, "fogo": {"casas": [], "aArder": []},
		"propria": {"figuraId": "j1", "vidaActual": 22, "vidaTotal": 22, "paLivre": 6, "paTotal": 6, "estadoMorte": null,
			"armaCaida": false, "armaQuebrada": false, "corpoPartido": false, "ficha": {}, "vd": _vd([])},
	})
	await _quadros(6)
	_arena.camera.focar((_arena.centro_casa(CASA_DELA) + _arena.centro_casa(CASA_ORC)) * 0.5)
	_arena.camera.definir_zoom(2.2)
	_arena.camera._saltar()
	await _quadros(6)
	_hud = _arena.hud

	print("== 1. itens 1 e 2: o ataque que acerta e o que erra ==")
	for res in resolucoes:
		root.size = res
		await _quadros(8)
		var tag := "%dx%d" % [res.x, res.y]
		_evento("estado", {"figuraId": "j1", "visivel": "de_pe", "vidaActual": 22, "paLivre": 6, "estadoMorte": null, "vd": _vd([])})
		_limpar_numeros()
		var a := _ataque(true, [[15]], 4, 0, [{"tipo": "cortante", "valor": 6}, {"tipo": "fogo", "valor": 3}])
		await create_timer(ESPERA_S).timeout
		await _foto("%s-1-acerta" % tag)
		_ok(_hud._aviso.visible and _hud._aviso.text == "Acertou! 1d20+4: [15] +4. Total 19.", "%s acerta: «%s»" % [tag, _hud._aviso.text])
		_ok(_hud._numeros.get_child_count() == 2, "%s acerta: dois números (cortante 6, fogo 3)" % tag)
		# O erro com Desvantagem 1 (ela Fraca): a caixa diz DESVANTAGEM 1, a fórmula mostra os 2 conjuntos.
		_evento("estado", {"figuraId": "j1", "visivel": "de_pe", "vidaActual": 2, "paLivre": 6, "estadoMorte": null, "vd": _vd([["fraca", 1]])})
		_limpar_numeros()
		await create_timer(0.4).timeout
		var e := _ataque(false, [[12], [5]], 4, -1, [])
		await create_timer(ESPERA_S).timeout
		await _foto("%s-2-erra" % tag)
		_ok(_hud._aviso.text == "Errou. 1d20+4 com Desvantagem 1: [12] +4 -2 = 14 | [5] +4 -2 = 7. Total 7.", "%s erra: «%s»" % [tag, _hud._aviso.text])
		_ok(_hud.contador_mostrado().estado == "desvantagem" and _hud.contador_mostrado().numero == 1, "%s: a caixa diz DESVANTAGEM 1 (= os níveis da fórmula)" % tag)

	print("== 2. item 3: a caixa nos casos das P-VD-1..4 ==")
	for res in resolucoes:
		root.size = res
		await _quadros(8)
		var tag := "%dx%d" % [res.x, res.y]
		_hud._aviso.visible = false
		_limpar_numeros()
		# repouso, neutro
		_evento("estado", {"figuraId": "j1", "visivel": "de_pe", "vidaActual": 22, "paLivre": 6, "estadoMorte": null, "vd": _vd([])})
		await create_timer(0.4).timeout
		await _foto("%s-3-vd-repouso-neutro" % tag)
		# P-VD-1 (usam-se todas, sem tecto): o máximo que o jogo de hoje dá em repouso — caída + Fraca + corpo partido
		# (as fontes de +3 do tiro são do capítulo C-42, por construir); e os dois vermelhos juntos (§1.4).
		_evento("estado", {"figuraId": "j1", "visivel": "caida", "vidaActual": 2, "paLivre": 6, "estadoMorte": null, "corpoPartido": true,
			"vd": _vd([["caida", 1], ["fraca", 1], ["corpoPartido", 1]])})
		await create_timer(0.4).timeout
		_hud.contador().definir_sobre(true)
		await _quadros(3)
		await _foto("%s-4-vd-pvd1-desvantagem3-dois-vermelhos" % tag)
		_ok(_hud.contador_mostrado().numero == 3 and _hud.contador_mostrado().painel, "%s P-VD-1: DESVANTAGEM 3 com o painel" % tag)
		_hud.contador().definir_sobre(false)
		# P-VD-1, a soma acima de 4: a caixa como o servidor a mandaria (contadorVD) — no jogo de hoje não há fontes que
		# lá cheguem; a foto mostra que a caixa não pára no 4 (alimentada à mão, rotulada).
		_hud.declarar_vd("c1", _vd([["caida", 5], ["fraca", 4], ["elevado", 2]]))
		_hud.contador().definir_sobre(true)
		await create_timer(0.4).timeout
		await _foto("%s-5-vd-pvd1-soma-inteira-9-menos-2-(forma-do-servidor-a-mao)" % tag)
		_ok(_hud.contador_mostrado().numero == 7, "%s P-VD-1: 11 de Desv. − 2 de Vant. = DESVANTAGEM 7, sem tecto" % tag)
		_hud.contador().definir_sobre(false)
		_hud.declarar_vd("", {})
		# P-VD-2/4: ela uma casa acima do orc, corpo-a-corpo → VANTAGEM 1 em declaração, pelo caminho a sério: as opções
		# do servidor trazem a `vd` de cada alvo e o Ataque aberto com UM alvo é a declaração (arena._marcar_alvo_unico).
		_evento("estado", {"figuraId": "j1", "visivel": "de_pe", "vidaActual": 22, "paLivre": 6, "estadoMorte": null, "corpoPartido": false, "vd": _vd([])})
		_rev += 1
		_receber({"type": "ROOM_OPTIONS", "revision": _rev, "vezId": "j1", "orcamentoM": 0, "mover": [], "curas": [], "consumiveis": [], "acoes": ["encerrar"], "reacoes": [],
			"ataques": [{"alvoId": "c1", "arma": "chicote-teste", "vd": _vd([["elevado", 1]])}]})
		await _quadros(2)
		_arena.definir_modo(_arena.Modo.ATAQUE)
		await create_timer(0.4).timeout
		_hud.contador().definir_sobre(true)
		await _quadros(3)
		await _foto("%s-6-vd-pvd2-4-ela-em-cima-vantagem1" % tag)
		var c: Dictionary = _hud.contador_mostrado()
		_ok(c.modo == "declaracao" and c.estado == "vantagem" and c.numero == 1 and c.linhas_painel.has("— você está por cima dele · Vantagem 1"),
			"%s P-VD-2/4: VANTAGEM 1 (você está por cima dele), em declaração" % tag)
		_hud.contador().definir_sobre(false)
		# P-VD-3: ela EM BAIXO ataca normal — a opção traz NEUTRO.
		_rev += 1
		_receber({"type": "ROOM_OPTIONS", "revision": _rev, "vezId": "j1", "orcamentoM": 0, "mover": [], "curas": [], "consumiveis": [], "acoes": ["encerrar"], "reacoes": [],
			"ataques": [{"alvoId": "c1", "arma": "chicote-teste", "vd": _vd([])}]})
		await create_timer(0.4).timeout
		_hud.contador().definir_sobre(true)
		await _quadros(3)
		await _foto("%s-7-vd-pvd3-ela-em-baixo-neutro" % tag)
		_ok(_hud.contador_mostrado().estado == "neutro" and _hud.contador_mostrado().modo == "declaracao", "%s P-VD-3: em baixo, NEUTRO 0" % tag)
		_hud.contador().definir_sobre(false)
		_arena.definir_modo(_arena.Modo.NENHUM)
		await _quadros(2)

	print("== 3. a bateria do OCR: 20 fotos a 500 ms sobre 4 fundos ==")
	root.size = Vector2i(1920, 1080)
	await _quadros(8)
	# Os 4 fundos são 4 sítios do mapa (o evento `ambiente` não muda a luz da arena da jogadora): a relva clara, a água
	# do lago, a sombra da colina e o alto da colina. As figuras mudam-se para lá por um snapshot (como o servidor faz).
	var fundos := [["relva", Vector2i(24, 24)], ["agua", Vector2i(35, 10)], ["sombra", Vector2i(16, 22)], ["colina", Vector2i(36, 37)]]
	var n := 0
	for f in fundos:
		var ela: Vector2i = f[1]
		var orc: Vector2i = ela + Vector2i(1, 0)
		_seq += 1
		_receber({
			"type": "ROOM_SNAPSHOT", "seq": _seq, "revision": _rev, "ts": "2026-12-08T06:00:00.000Z", "fase": "combate",
			"mapa": {"largura": 50, "altura": 50, "casaM": 1.5},
			"figuras": [_figura("j1", "Arqueira de Bancada", "jogadora", ela, "E"), _figura("c1", "Orc 1", "criatura", orc, "W")],
			"iniciativa": ["j1", "c1"], "vezId": "j1", "rodada": 1,
			"ambiente": {"clima": "limpo", "luz": "dia"}, "fogo": {"casas": [], "aArder": []},
			"propria": {"figuraId": "j1", "vidaActual": 22, "vidaTotal": 22, "paLivre": 6, "paTotal": 6, "estadoMorte": null,
				"armaCaida": false, "armaQuebrada": false, "corpoPartido": false, "ficha": {}, "vd": _vd([])},
		})
		await _quadros(6)
		_arena.camera.focar((_arena.centro_casa(ela) + _arena.centro_casa(orc)) * 0.5)
		_arena.camera._saltar()
		await create_timer(1.0).timeout
		for i in 5:
			n += 1
			_limpar_numeros()
			_hud._aviso.visible = false
			await _quadros(2)
			var acerta := true  # cada foto do OCR tem o dano E a fórmula (o erro sem dano está nas fotos do ponto 1)
			var face := 3 + (n * 7) % 17
			if i == 3:  # o ataque com Desvantagem 1: a caixa dela diz o mesmo (ela Fraca), como no jogo
				_evento("estado", {"figuraId": "j1", "visivel": "de_pe", "vidaActual": 2, "paLivre": 6, "estadoMorte": null, "vd": _vd([["fraca", 1]])})
			elif i == 4:
				_evento("estado", {"figuraId": "j1", "visivel": "de_pe", "vidaActual": 22, "paLivre": 6, "estadoMorte": null, "vd": _vd([])})
			var esperado := _ataque(acerta, [[face]] if i != 3 else [[face], [20 - face]], 3 + i, 0 if i != 3 else -1,
				[{"tipo": "cortante", "valor": 4 + n % 5}, {"tipo": "fogo", "valor": 1 + (n * 3) % 4 + (5 if n % 2 else 0)}])
			await create_timer(ESPERA_S).timeout
			await RenderingServer.frame_post_draw
			var img := root.get_texture().get_image()
			var caminho := await _foto("ocr-%02d-%s" % [n, f[0]])
			var zona_numeros := Rect2()
			for c in _hud._numeros.get_children():
				var r := _rect_real(c as Control)
				zona_numeros = r if not zona_numeros.has_area() else zona_numeros.merge(r)
			esperado["recorte_formula"] = _recorte(img, _rect_real(_hud._aviso), 6.0, "ocr-%02d-%s-formula" % [n, f[0]])
			# Os números lêem-se onde estão: à volta do alvo (o OCR do Windows não lê 2 algarismos soltos num recorte justo).
			var alvo := Rect2(zona_numeros.get_center() - Vector2(250, 60), Vector2(500, 160))
			esperado["recorte_dano"] = _recorte(img, alvo, 0.0, "ocr-%02d-%s-dano" % [n, f[0]])
			esperado["ficheiro"] = caminho.get_file()
			esperado["fundo"] = f[0]
			esperado["aviso"] = _hud._aviso.text
			_esperado.append(esperado)
	var fa := FileAccess.open(_pasta.path_join("ESPERADO.json"), FileAccess.WRITE)
	fa.store_string(JSON.stringify(_esperado, "  "))
	fa.close()
	_ok(_esperado.size() == 20, "20 fotos do OCR (4 fundos × 5)")

	print("")
	print("%d de %d verificações passaram." % [_total - _falhas, _total])
	quit(0 if _falhas == 0 else 1)
