extends SceneTree
## Volta de Código 7, item 2 (follow-up da conferência da Volta 4): a prova REAL dos números de dano.
## A prova «28–36 px» da Volta 4 era aritmética (tamanho_numero_dano × hud._escala). Aqui MEDE-SE o que a janela
## desenha. Em cada resolução, na arena a sério (arena.tscn com o HUD, o Estado e a Rede, sem servidor):
##   1. a janela muda para a resolução; confere-se o tamanho real da janela e da textura do ecrã;
##   2. chega o evento `dano` (valor 7) e o HUD desenha o número pelo caminho do jogo (hud._ao_dano);
##      com o tempo parado (Engine.time_scale = 0), o número fica no sítio;
##   3. RASTERIZAÇÃO: só para a medida, o preenchimento do número passa a uma cor-sonda (magenta puro, que o cenário
##      não tem) — a forma, a fonte, o tamanho e o contorno ficam os do jogo. Captura-se o ecrã; os píxeis magenta
##      dentro do rectângulo real do rótulo, a maior componente ligada deles, são a tinta do «7». Mede-se a caixa dela
##      em píxeis reais. (Comparar com e sem o número não serve: sobre o chão creme, o preenchimento creme não muda o
##      píxel, e o anti-aliasing do contorno sobre o chão claro dá pontos soltos com a cor do preenchimento.)
##   4. REFERÊNCIA: o mesmo «7», com a mesma fonte e a cor-sonda, num SubViewport SEM escala, sobre a cor do
##      contorno, a cada tamanho inteiro de 20 a 44 px. O tamanho real medido é o da referência cuja tinta é igual
##      (a menor diferença de altura + largura). Tem de estar em 28–36.
##   5. reforço sobre hud._escala: a escala do HUD tem de ser a da janela (a transformação final do ecrã), e
##      font_size × _escala tem de dar o mesmo que a medida (±1 px).
## Só com janela: sem renderizador (headless) não há píxeis e o guião sai com 0 a dizer que não mediu.
## MEDIDAS=<ficheiro> grava a tabela; CAPTURAS=<pasta> grava os recortes. Código de saída 0 se tudo passa.

const Apresentacao := preload("res://dados/apresentacao.gd")
const CASA_DELA := Vector2i(24, 24)
const CASA_ORC := Vector2i(25, 24)
const RESOLUCOES := [Vector2i(1280, 720), Vector2i(1920, 1080), Vector2i(2560, 1440)]
const TAM_REF_MIN := 20
const TAM_REF_MAX := 44
const COR_SONDA := Color(1, 0, 1)

var _total := 0
var _falhas := 0
var _rede: Node
var _seq := 0
var _linhas: PackedStringArray = []


func _init() -> void:
	process_frame.connect(_correr, CONNECT_ONE_SHOT)


func _ok(cond: bool, nome: String) -> void:
	_total += 1
	if cond:
		print("  ok    ", nome)
	else:
		_falhas += 1
		printerr("  FALHA ", nome)


func _registo(t: String) -> void:
	print(t)
	_linhas.append(t)


func _receber(msg: Dictionary) -> void:
	msg["v"] = 2
	msg["roomId"] = "sala-teste"
	_rede._ao_receber(JSON.stringify(msg))


func _figura(id: String, nome: String, lado: String, c: Vector2i, orientacao: String) -> Dictionary:
	return {"id": id, "nomePublico": nome, "lado": lado, "x": c.x, "y": c.y, "orientacao": orientacao, "visivel": "de_pe",
		"visual": {"glb": null, "alturaM": 2.25 if lado == "jogadora" else 2.6, "marcador": "marcador"}}


func _quadros(n: int) -> void:
	for i in n:
		await process_frame


func _captura(vp: Viewport) -> Image:
	await RenderingServer.frame_post_draw
	return vp.get_texture().get_image()


## A caixa (em píxeis) da tinta de cor `cor` em `com`: a maior componente ligada dos píxeis perto dessa cor, só dentro
## de `limite` (se tiver área). Marca-a em `mascara`, se a houver. Devolve Rect2i (tamanho 0 = nada).
static func caixa_da_tinta(com: Image, cor: Color, limite := Rect2i(), mascara: Image = null, tol := 0.25) -> Rect2i:
	var zona := Rect2i(Vector2i.ZERO, com.get_size())
	if limite.has_area():
		zona = zona.intersection(limite)
	var marcados := {}
	for y in range(zona.position.y, zona.end.y):
		for x in range(zona.position.x, zona.end.x):
			var c := com.get_pixel(x, y)
			if absf(c.r - cor.r) > tol or absf(c.g - cor.g) > tol or absf(c.b - cor.b) > tol:
				continue
			marcados[Vector2i(x, y)] = true
	# A tinta do algarismo é a MAIOR componente ligada (vizinhança 8). Os pontos soltos na borda de fora do contorno
	# (o anti-aliasing do contorno escuro sobre um chão claro dá uma cor perto do creme do preenchimento) ficam de fora.
	var melhor: Array = []
	var visto := {}
	for p in marcados:
		if visto.has(p):
			continue
		var comp: Array = []
		var pilha: Array = [p]
		visto[p] = true
		while not pilha.is_empty():
			var q: Vector2i = pilha.pop_back()
			comp.append(q)
			for dy in [-1, 0, 1]:
				for dx in [-1, 0, 1]:
					var v := q + Vector2i(dx, dy)
					if marcados.has(v) and not visto.has(v):
						visto[v] = true
						pilha.append(v)
		if comp.size() > melhor.size():
			melhor = comp
	if melhor.is_empty():
		return Rect2i()
	var x0 := 1 << 30
	var y0 := 1 << 30
	var x1 := -1
	var y1 := -1
	for q in melhor:
		x0 = mini(x0, q.x)
		y0 = mini(y0, q.y)
		x1 = maxi(x1, q.x)
		y1 = maxi(y1, q.y)
		if mascara != null:
			mascara.set_pixel(q.x - limite.position.x, q.y - limite.position.y, Color.WHITE)
	return Rect2i(x0, y0, x1 - x0 + 1, y1 - y0 + 1)


## A tinta do «7» de referência a cada tamanho inteiro, sem escala nenhuma (SubViewport 1:1).
func _referencias(fonte: Font, cor: Color, fundo: Color) -> Dictionary:
	var sv := SubViewport.new()
	sv.size = Vector2i(160, 160)
	sv.transparent_bg = false
	sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var bg := ColorRect.new()
	bg.color = fundo
	bg.size = Vector2(160, 160)
	sv.add_child(bg)
	var l := Label.new()
	l.text = "7"
	l.position = Vector2(30, 10)
	var ls := LabelSettings.new()
	ls.font = fonte
	ls.font_color = cor
	ls.outline_size = 0
	l.label_settings = ls
	sv.add_child(l)
	root.add_child(sv)
	var tabela := {}
	for t in range(TAM_REF_MIN, TAM_REF_MAX + 1):
		ls.font_size = t
		await _quadros(4)
		var img := await _captura(sv)
		tabela[t] = caixa_da_tinta(img, cor).size
	sv.queue_free()
	return tabela


## Os tamanhos de referência cuja tinta (L×A) mais se parece com `tinta` (a menor diferença L+A): [menor, maior,
## diferença]. Vários tamanhos podem dar a mesma tinta (p. ex. 30 e 31: 15×22); conta-se o intervalo todo, sem desempate.
static func _gama(c: Array) -> String:
	return str(c[0]) if c[0] == c[1] else "%d–%d" % [c[0], c[1]]


static func _casar(ref: Dictionary, tinta: Vector2i) -> Array:
	var dif := 1 << 30
	for t in ref:
		var r: Vector2i = ref[t]
		dif = mini(dif, absi(r.x - tinta.x) + absi(r.y - tinta.y))
	var lo := 1 << 30
	var hi := -1
	for t in ref:
		var r: Vector2i = ref[t]
		if absi(r.x - tinta.x) + absi(r.y - tinta.y) == dif:
			lo = mini(lo, t)
			hi = maxi(hi, t)
	return [lo, hi, dif]


func _correr() -> void:
	if DisplayServer.get_name() == "headless":
		print("medir_numero_dano: sem janela (headless) não há píxeis — nada medido. Correr com janela.")
		quit(0)
		return
	var saida_medidas := OS.get_environment("MEDIDAS")
	var capturas := OS.get_environment("CAPTURAS")
	if capturas != "":
		DirAccess.make_dir_recursive_absolute(capturas)
	_rede = root.get_node("Rede")
	root.size = RESOLUCOES[0]
	await process_frame
	_rede.persistir = false
	_rede.papel = "jogadora"
	_rede._ativo = true  # a arena chama Rede.iniciar(): sem isto, ia ligar-se a um servidor
	_rede.estado_ligacao = _rede.Ligacao.NA_MESA
	_rede._ws = WebSocketPeer.new()
	_receber({"type": "ROOM_WELCOME", "seatId": "s1", "seatToken": "t", "papel": "jogadora"})
	var arena = (load("res://cenas/arena/arena.tscn") as PackedScene).instantiate()
	root.add_child(arena)
	await _quadros(4)
	_seq += 1
	_receber({
		"type": "ROOM_SNAPSHOT", "seq": _seq, "revision": 5, "ts": "2026-12-08T05:00:00.000Z", "fase": "combate",
		"mapa": {"largura": 50, "altura": 50, "casaM": 1.5},
		"figuras": [_figura("j1", "Arqueira de Bancada", "jogadora", CASA_DELA, "E"), _figura("c1", "Orc 1", "criatura", CASA_ORC, "W")],
		"iniciativa": ["j1", "c1"], "vezId": "j1", "rodada": 1,
		"ambiente": {"clima": null, "luz": null}, "fogo": {"casas": [], "aArder": []},
		"propria": {"figuraId": "j1", "vidaActual": 22, "vidaTotal": 22, "paLivre": 6, "paTotal": 6, "estadoMorte": null,
			"armaCaida": false, "armaQuebrada": false, "corpoPartido": false, "ficha": {}},
	})
	await _quadros(6)
	arena.camera.focar((arena.centro_casa(CASA_DELA) + arena.centro_casa(CASA_ORC)) * 0.5)
	arena.camera.definir_zoom(3.0)
	arena.camera._saltar()
	await _quadros(4)
	var hud = arena.hud

	_registo("# VC7 item 2 — números de dano medidos na janela (Godot %s, %s, %s)" % [Engine.get_version_info()["string"], RenderingServer.get_video_adapter_name(), RenderingServer.get_current_rendering_method()])
	_registo("# ecrã do SO: %s" % [DisplayServer.screen_get_size()])
	_registo("# pedida | janela | textura | hud._escala | escala final | font_size (un.) | font_size×_escala | tinta «7» (L×A px) | referência casada (px) | dif. ref. | dentro de 28–36")
	var ref: Dictionary = {}
	var passo := 0
	for pedida in RESOLUCOES:
		passo += 1
		print("== %d. janela %s ==" % [passo, pedida])
		Engine.time_scale = 1.0
		root.size = pedida
		await _quadros(8)
		var janela: Vector2i = root.size
		var tex_img := await _captura(root)
		var textura := Vector2i(tex_img.get_width(), tex_img.get_height())
		_ok(janela == pedida and textura == pedida, "a janela e a textura do ecrã são %s (janela %s, textura %s)" % [pedida, janela, textura])
		# reforço sobre hud._escala: tem de ser a escala que o ecrã aplica de facto ao HUD (canvas_items + expand)
		var final := root.get_final_transform().get_scale()
		var esperada := minf(float(janela.x) / Apresentacao.LARGURA_BASE, float(janela.y) / Apresentacao.ALTURA_BASE)
		_ok(absf(float(hud._escala) - esperada) < 1e-4 and absf(final.x - hud._escala) < 1e-3 and absf(final.y - hud._escala) < 1e-3,
			"hud._escala (%.4f) é a escala que o ecrã aplica (%.4f × %.4f)" % [hud._escala, final.x, final.y])
		for c in hud._numeros.get_children():
			c.free()
		Engine.time_scale = 0.0  # o número fica parado (o tween não anda); o ecrã continua a desenhar
		_seq += 1
		_receber({"type": "ROOM_EVENT", "seq": _seq, "revision": 6, "ts": "2026-12-08T05:00:01.000Z", "tipo": "dano",
			"dados": {"alvoId": "c1", "autorId": "j1", "valor": 7, "tipos": ["perfurante"]}})
		await _quadros(3)
		var rotulo: Label = hud._numeros.get_child(0) if hud._numeros.get_child_count() > 0 else null
		_ok(rotulo != null and rotulo.text == "7", "o HUD desenhou o número «7» pelo evento `dano`")
		if rotulo == null:
			continue
		var ls: LabelSettings = rotulo.label_settings
		var cor_jogo := ls.font_color
		if ref.is_empty():
			var fonte: Font = ls.font if ls.font != null else rotulo.get_theme_font(&"font")
			ref = await _referencias(fonte, COR_SONDA, ls.outline_color)
		# o rectângulo do rótulo em píxeis REAIS (a transformação final do ecrã × a do rótulo); a tinta só se procura aí
		var real_rect := root.get_final_transform() * rotulo.get_global_transform_with_canvas() * Rect2(Vector2.ZERO, rotulo.size)
		var limite := Rect2i(real_rect.position.floor(), real_rect.size.ceil()).grow(2)
		var fonte_rot: Font = rotulo.get_theme_font(&"font")
		_registo("#   %s: rótulo %s un. → %s px reais; fonte %s; oversampling do ecrã %.4f; cor do jogo %s" % [pedida, rotulo.size, limite,
			fonte_rot.get_font_name(), root.get_oversampling(), cor_jogo.to_html(false)])
		var jogo := await _captura(root)
		ls.font_color = COR_SONDA
		await _quadros(2)
		var com := await _captura(root)
		ls.font_color = cor_jogo
		var mascara := Image.create(limite.size.x, limite.size.y, false, Image.FORMAT_RGB8)
		var caixa := caixa_da_tinta(com, COR_SONDA, limite, mascara)
		var tinta := caixa.size
		# CONTROLO: o mesmo «7» (fonte, font_size em unidades, cor-sonda) SEM contorno, numa camada do ecrã com a mesma
		# escala do HUD, sobre um fundo liso da cor do contorno. Separa o que é do contorno do que é da rasterização.
		var camada := CanvasLayer.new()
		camada.layer = 100
		var fundo := ColorRect.new()
		fundo.color = ls.outline_color
		fundo.position = Vector2(40, 40)
		fundo.size = Vector2(ls.font_size * 2.0, ls.font_size * 2.0)
		camada.add_child(fundo)
		var ctl := Label.new()
		ctl.text = "7"
		ctl.position = fundo.position + Vector2(ls.font_size * 0.4, ls.font_size * 0.2)
		var cls := LabelSettings.new()
		cls.font = fonte_rot
		cls.font_size = ls.font_size
		cls.font_color = COR_SONDA
		cls.outline_size = 0
		ctl.label_settings = cls
		camada.add_child(ctl)
		root.add_child(camada)
		await _quadros(3)
		var img_ctl := await _captura(root)
		var rc := root.get_final_transform() * Rect2(fundo.position, fundo.size)
		var tinta_ctl := caixa_da_tinta(img_ctl, COR_SONDA, Rect2i(rc.position.floor(), rc.size.ceil())).size
		camada.free()
		var ctl_ref := _casar(ref, tinta_ctl)
		_registo("#   controlo sem contorno (mesma fonte, %d un., na escala do ecrã): tinta %d×%d → referência %s px (dif. %d); contorno do jogo %d un. = %.2f px" % [
			ls.font_size, tinta_ctl.x, tinta_ctl.y, _gama(ctl_ref), ctl_ref[2], ls.outline_size, ls.outline_size * hud._escala])
		_ok(tinta.x > 0 and tinta.y > 0, "a tinta do «7» isolada no ecrã: %d × %d px em %s" % [tinta.x, tinta.y, caixa.position])
		var casado := _casar(ref, tinta)
		var lo: int = casado[0]
		var hi: int = casado[1]
		var dif: int = casado[2]
		var teorico := float(ls.font_size) * float(hud._escala)
		var dentro := lo >= 28 and hi <= 36
		_ok(dif <= 2, "a tinta casa com a referência de %s px (diferença %d px em L+A)" % [_gama(casado), dif])
		_ok(dentro, "o número MEDIDO tem %s px reais (o intervalo todo em 28–36)" % _gama(casado))
		# reforço sobre hud._escala: a conta do HUD (font_size × _escala) não pode ficar longe do que se mede
		_ok(teorico >= lo - 1.0 and teorico <= hi + 1.0, "font_size × hud._escala = %.2f px bate com a medida (%s px, ±1)" % [teorico, _gama(casado)])
		_registo("%s | %s | %s | %.4f | %.4f | %d | %.2f | %d×%d | %s | %d | %s" % [pedida, janela, textura, hud._escala, final.x,
			ls.font_size, teorico, tinta.x, tinta.y, _gama(casado), dif, "sim" if dentro else "NÃO"])
		if capturas != "":
			var m := 12
			var rr := Rect2i(caixa.position - Vector2i(m, m), caixa.size + Vector2i(2 * m, 2 * m)).intersection(Rect2i(Vector2i.ZERO, textura))
			jogo.get_region(rr).save_png(capturas.path_join("numero-%dx%d.png" % [pedida.x, pedida.y]))
			var rot := jogo.get_region(limite.intersection(Rect2i(Vector2i.ZERO, textura)))
			rot.resize(rot.get_width() * 8, rot.get_height() * 8, Image.INTERPOLATE_NEAREST)
			rot.save_png(capturas.path_join("rotulo-x8-%dx%d.png" % [pedida.x, pedida.y]))
			mascara.resize(mascara.get_width() * 8, mascara.get_height() * 8, Image.INTERPOLATE_NEAREST)
			mascara.save_png(capturas.path_join("tinta-x8-%dx%d.png" % [pedida.x, pedida.y]))
			jogo.save_jpg(capturas.path_join("ecra-%dx%d.jpg" % [pedida.x, pedida.y]), 0.85)
	_registo("# referência (SubViewport 1:1, a mesma fonte e cor; tinta do «7» L×A px):")
	var refs: PackedStringArray = []
	for t in ref:
		refs.append("%d:%d×%d" % [t, ref[t].x, ref[t].y])
	_registo("# " + " ".join(refs))
	Engine.time_scale = 1.0
	arena.queue_free()
	await _quadros(2)
	print("")
	print("%d de %d verificações passaram." % [_total - _falhas, _total])
	_registo("# %d de %d verificações passaram." % [_total - _falhas, _total])
	if saida_medidas != "":
		var f := FileAccess.open(saida_medidas, FileAccess.WRITE)
		f.store_string("\n".join(_linhas) + "\n")
		f.close()
	quit(0 if _falhas == 0 else 1)
