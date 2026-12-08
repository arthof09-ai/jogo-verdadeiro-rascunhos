extends "res://testes/agua_mestre.gd"
## Volta de Código 10, item 4 (follow-up da conferência da Volta 7): a água no ecrã do Mestre — QUANTIFICAR a
## sobreposição. No guião da VC7 (testes/agua_mestre.gd, que fica como estava) a soma corpo + anel+nome difere da
## figura inteira em ≤ 0,3 %, sem se saber de quê. Aqui, a mesma mesa, a mesma câmara e o mesmo método (antes → sem a
## parte → depois, só os píxeis ESTÁVEIS, na zona da figura), mas cada contagem guarda O CONJUNTO dos píxeis, não só
## quantos são. Por figura:
##   C = corpo (Marcador/Pivo); A = anel + nome (Marcador/Anel + Rotulo transparente; na da vez, + AnelDaVez);
##   K = contacto sozinho (Marcador/Contacto, a sombra no chão); W = figura inteira (corpo + anel + contacto + nome).
## E regista: |C ∩ A| (a zona de contacto/sobreposição: o píxel muda ao esconder o corpo E ao esconder as marcas),
## |W \ (C ∪ A)| (só muda com tudo escondido), |(C ∪ A) \ W| (contou numa parte e não na inteira), e o mesmo para K.
## Identidade fechada, conferida píxel a píxel: C + A − W = |C ∩ A| − |W \ (C ∪ A)| + |(C ∪ A) \ W|.
## Não mexe em valores da água nem em FLUTUA_M: só lê.
## CONTAGENS=<ficheiro> grava a tabela; CAPTURAS=<pasta> grava a máscara. Código de saída 0 se tudo passa.


## Como _diferentes (agua_mestre.gd), mas devolve o CONJUNTO dos píxeis (índice y * largura + x → true).
static func _conjunto(com_a: Image, sem: Image, com_b: Image, zona: Rect2i) -> Dictionary:
	var s := {}
	var w := com_a.get_width()
	for y in range(zona.position.y, zona.end.y):
		for x in range(zona.position.x, zona.end.x):
			var ca := com_a.get_pixel(x, y)
			var cb := com_b.get_pixel(x, y)
			if absf(ca.r - cb.r) + absf(ca.g - cb.g) + absf(ca.b - cb.b) > ESTAVEL:
				continue
			var cs := sem.get_pixel(x, y)
			if absf(ca.r - cs.r) + absf(ca.g - cs.g) + absf(ca.b - cs.b) > LIMIAR and absf(cb.r - cs.r) + absf(cb.g - cs.g) + absf(cb.b - cs.b) > LIMIAR:
				s[y * w + x] = true
	return s


func _conjunto_da_parte(esconder: Callable, mostrar: Callable, zona: Rect2i) -> Dictionary:
	var com_a: Image = await _imagem()
	esconder.call()
	await _quadros(2)
	var sem: Image = await _imagem()
	mostrar.call()
	await _quadros(2)
	var com_b: Image = await _imagem()
	return _conjunto(com_a, sem, com_b, zona)


static func _inter(a: Dictionary, b: Dictionary) -> Dictionary:
	var r := {}
	for k in a:
		if b.has(k):
			r[k] = true
	return r


static func _uniao(a: Dictionary, b: Dictionary) -> Dictionary:
	var r := a.duplicate()
	r.merge(b)
	return r


static func _menos(a: Dictionary, b: Dictionary) -> Dictionary:
	var r := {}
	for k in a:
		if not b.has(k):
			r[k] = true
	return r


## A caixa (px reais do ecrã) de um conjunto de píxeis; Rect2i vazio se não há nenhum.
static func _caixa(s: Dictionary, largura: int) -> Rect2i:
	if s.is_empty():
		return Rect2i()
	var x0 := 1 << 30
	var y0 := 1 << 30
	var x1 := -1
	var y1 := -1
	for k in s:
		var x := int(k) % largura
		var y := int(k) / largura
		x0 = mini(x0, x)
		y0 = mini(y0, y)
		x1 = maxi(x1, x)
		y1 = maxi(y1, y)
	return Rect2i(x0, y0, x1 - x0 + 1, y1 - y0 + 1)


static func _pct(n: int, total: int) -> String:
	return "%.2f %%" % (100.0 * float(n) / float(maxi(total, 1)))


func _correr() -> void:
	if DisplayServer.get_name() == "headless":
		print("agua_mestre_sobreposicao: sem janela (headless) não há píxeis — nada contado. Correr com janela.")
		quit(0)
		return
	var capturas := OS.get_environment("CAPTURAS")
	var saida := OS.get_environment("CONTAGENS")
	if capturas != "":
		DirAccess.make_dir_recursive_absolute(capturas)
	root.size = Vector2i(1280, 720)
	await process_frame
	_rede = root.get_node("Rede")
	_rede.persistir = false
	_rede._room_id = "sala-teste"
	_rede.papel = "mestre"
	_rede.ultima_vista_mestre = {}
	_rede.cartao_ativo = {}
	var fx := _fixture()
	_ok(not fx.is_empty(), "a fixture do servidor lê-se")
	var c = (load(CENA) as PackedScene).instantiate()
	c.enviar_fn = func(_t, _campos, _rev): return "cmd"
	c.pedir_vista_fn = func(): pass
	root.add_child(c)
	await _quadros(3)
	if c._aviso_primeira.visible:
		c._aviso_entendido()
	var arena = c._arena

	# A mesma rodada aberta da VC7 (agua_mestre.gd): combate, rodada 4, a vez da heroína, floresta 50 × 50.
	var vista: Dictionary = (fx["mestre"]["vista"] as Dictionary).duplicate(true)
	vista["mapa"] = {"largura": 50, "altura": 50, "casaM": 1.5}
	vista["rodada"] = 4
	vista["fase"] = "combate"
	var so_mapa := vista.duplicate(true)
	for f in so_mapa["mestre"]["figuras"]:
		f["colocada"] = false
	c.aplicar_vista(so_mapa)
	await _quadros(3)
	var casas := _casas_fundas(arena, 50, 50)
	_ok(casas.size() == 3, "há 3 casas fundas (sem pé) no lago %s" % [casas])
	if casas.size() < 3:
		_fim(c, saida)
		return
	var nomes := {"heroina-teste": 0, "orc-teste": 1, "lobo-teste": 2}
	var figs: Array = []
	for f in vista["mestre"]["figuras"]:
		var k: Variant = nomes.get(str(f["fichaId"]))
		if k == null:
			f["colocada"] = false
			continue
		var casa: Vector2i = casas[int(k)]
		f["x"] = casa.x
		f["y"] = casa.y
		figs.append([str(f["id"]), str(f["nome"]), casa, str(f["fichaId"])])
	for f in vista.get("figuras", []):
		for g in figs:
			if str(f.get("id", "")) == g[0]:
				f["x"] = (g[2] as Vector2i).x
				f["y"] = (g[2] as Vector2i).y
	var vez := ""
	for g in figs:
		if g[3] == "heroina-teste":
			vez = g[0]
	vista["vezId"] = vez
	vista["mestre"]["vez"]["figuraId"] = vez
	vista["iniciativa"] = figs.map(func(g): return g[0])
	c.aplicar_vista(vista)
	await _quadros(4)
	var meio := Vector3.ZERO
	for g in figs:
		meio += arena.centro_da_casa(g[2])
	arena.camera.focar(meio / 3.0)
	arena.camera.definir_zoom(2.2)
	arena.camera._saltar()
	await create_timer(0.8).timeout
	var nivel := Relevo.nivel_lago()
	for g in figs:
		var no := arena._nos.get(g[0]) as Node3D
		_ok(no != null and absf(no.global_position.y - (nivel - LagoFloresta.FLUTUA_M)) < 0.01,
			"%s bóia a FLUTUA_M %.2f (valor lido, não mexido)" % [g[1], LagoFloresta.FLUTUA_M])

	var fin := root.get_final_transform()
	var tab: Rect2 = fin * c._tabuleiro.get_global_rect()
	var zona := Rect2i(tab.position.round(), tab.size.round()).intersection(Rect2i(Vector2i.ZERO, root.size))
	var sv: SubViewport = arena.get_viewport()
	var para_ecra := Transform2D(0.0, tab.size / Vector2(sv.size), 0.0, tab.position)
	var cam: Camera3D = sv.get_camera_3d()
	var largura := root.size.x
	_registo("# VC10 item 4 — a água no ecrã do Mestre: a sobreposição corpo × anel+nome, por figura (a mesa da VC7 item 4). Godot %s, %s, %s; janela %s; tabuleiro %s" % [
		Engine.get_version_info()["string"], RenderingServer.get_video_adapter_name(), RenderingServer.get_current_rendering_method(), root.size, zona])
	_registo("# o método da VC7 (agua_mestre.gd): píxeis reais que mudam (soma RGB > %.2f) ao esconder a parte, só os ESTÁVEIS (≤ %.2f antes/depois), na zona da figura; aqui guarda-se o CONJUNTO de cada contagem" % [LIMIAR, ESTAVEL])
	_registo("# C = corpo (Pivo); A = anel + nome (+ anel da vez); K = contacto (sombra) sozinho; W = figura inteira (corpo + anel + contacto + nome)")
	_registo("# figura | C | A | K | W | C+A | C+A−W | C∩A (sobreposição) | W\\(C∪A) | (C∪A)\\W | K\\(C∪A) | K∩W | W\\(C∪A∪K) | (C∪A∪K)\\W | identidade")
	var mascara := Image.create(root.size.x, root.size.y, false, Image.FORMAT_RGB8)
	for g in figs:
		var no := arena._nos.get(g[0]) as Node3D
		if no == null:
			continue
		var pivo := no.get_node("Marcador/Pivo") as Node3D
		var anel := no.get_node("Marcador/Anel") as Node3D
		var contacto := no.get_node("Marcador/Contacto") as Node3D
		var rotulo := no.get_node("Rotulo") as Node3D
		var da_vez: bool = g[0] == vez
		var extra: Array = [rotulo.global_position + Vector3(0, 0.3, 0), rotulo.global_position - Vector3(0, 0.3, 0)]
		if da_vez:
			extra.append(arena._anel.global_position)
		var zf := _zona_da_figura(cam, no, extra, para_ecra, zona)
		var lbl := rotulo as Label3D
		var cor_nome := lbl.modulate
		var cor_contorno := lbl.outline_modulate
		# «Mostrar» REPÕE o estado de origem de cada nó, não o liga à força. Na água o jogo esconde o Contacto (a sombra
		# no chão); a primeira corrida deste guião ligava-o ao repor e a contagem seguinte (W) apanhava ~800 px de uma
		# sombra que o jogo não desenha. (agua_mestre.gd liga-o também, mas na última contagem da figura: não pesa lá.)
		var vis_pivo := pivo.visible
		var vis_anel := anel.visible
		var vis_contacto := contacto.visible
		var vis_anel_vez: bool = arena._anel.visible
		var esconder_marcas := func():
			anel.visible = false
			lbl.modulate = Color(cor_nome, 0.0)
			lbl.outline_modulate = Color(cor_contorno, 0.0)
			if da_vez:
				arena._anel.visible = false
		var mostrar_marcas := func():
			anel.visible = vis_anel
			lbl.modulate = cor_nome
			lbl.outline_modulate = cor_contorno
			if da_vez:
				arena._anel.visible = vis_anel_vez
		var C: Dictionary = await _conjunto_da_parte(func(): pivo.visible = false, func(): pivo.visible = vis_pivo, zf)
		var A: Dictionary = await _conjunto_da_parte(esconder_marcas, mostrar_marcas, zf)
		var K: Dictionary = await _conjunto_da_parte(func(): contacto.visible = false, func(): contacto.visible = vis_contacto, zf)
		var esconder_tudo := func():
			pivo.visible = false
			contacto.visible = false
			esconder_marcas.call()
		var mostrar_tudo := func():
			pivo.visible = vis_pivo
			contacto.visible = vis_contacto
			mostrar_marcas.call()
		var W: Dictionary = await _conjunto_da_parte(esconder_tudo, mostrar_tudo, zf)
		var CA := _uniao(C, A)
		var CAK := _uniao(CA, K)
		var sobre := _inter(C, A)
		var so_w := _menos(W, CA)
		var fora_w := _menos(CA, W)
		var k_fora := _menos(K, CA)
		var k_em_w := _inter(K, W)
		var so_w_k := _menos(W, CAK)
		var fora_w_k := _menos(CAK, W)
		var soma := C.size() + A.size()
		var dif := soma - W.size()
		var identidade := sobre.size() - so_w.size() + fora_w.size()
		_registo("#   %s: zona %s%s; visível à partida: corpo %s, anel %s, contacto %s" % [g[1], zf, " (a da vez: A tem o anel da vez)" if da_vez else "",
			vis_pivo, vis_anel, vis_contacto])
		_registo("%s | %d | %d | %d | %d | %d | %d (%s de W) | %d (%s de C, %s de A) | %d | %d | %d | %d | %d | %d | %d = %d − %d + %d" % [
			g[1], C.size(), A.size(), K.size(), W.size(), soma, dif, _pct(absi(dif), W.size()),
			sobre.size(), _pct(sobre.size(), C.size()), _pct(sobre.size(), A.size()),
			so_w.size(), fora_w.size(), k_fora.size(), k_em_w.size(), so_w_k.size(), fora_w_k.size(),
			dif, sobre.size(), so_w.size(), fora_w.size()])
		_registo("#     onde: C∩A na caixa %s; C (corpo) na caixa %s; A (anel + nome) na caixa %s" % [
			_caixa(sobre, largura), _caixa(C, largura), _caixa(A, largura)])
		_ok(dif == identidade, "%s: C + A − W = |C∩A| − |W\\(C∪A)| + |(C∪A)\\W| (%d = %d − %d + %d), píxel a píxel" % [
			g[1], dif, sobre.size(), so_w.size(), fora_w.size()])
		_ok(W.size() > 0 and C.size() > 0 and A.size() > 0, "%s: as três contagens não são vazias (C %d, A %d, W %d)" % [g[1], C.size(), A.size(), W.size()])
		# A máscara: vermelho = só corpo; azul = só anel+nome; magenta = os dois (sobreposição); verde = contacto fora
		# de C∪A; amarelo = só na figura inteira (W fora de C∪A∪K); branco = em C∪A∪K e não em W.
		for k in CA:
			var cor := Color(1, 0, 1) if sobre.has(k) else (Color(1, 0.3, 0.3) if C.has(k) else Color(0.3, 0.6, 1))
			mascara.set_pixel(int(k) % largura, int(k) / largura, cor)
		for k in k_fora:
			mascara.set_pixel(int(k) % largura, int(k) / largura, Color(0.2, 0.9, 0.2))
		for k in so_w_k:
			mascara.set_pixel(int(k) % largura, int(k) / largura, Color(1, 1, 0))
		for k in fora_w_k:
			mascara.set_pixel(int(k) % largura, int(k) / largura, Color.WHITE)
	if capturas != "":
		mascara.get_region(zona).save_png(capturas.path_join("mestre-lago-sobreposicao-mascara.png"))
	_fim(c, saida)
