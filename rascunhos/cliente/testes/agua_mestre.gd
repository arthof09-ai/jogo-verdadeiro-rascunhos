extends SceneTree
## Volta de Código 7, item 4 (follow-up da conferência da Volta 4; D-AUD-02 no ecrã do MESTRE). A Volta 4 provou com
## píxeis que a figura se vê na água no ecrã da JOGADORA (testes/figuras_no_lago.gd); o do Mestre só se conferiu
## estaticamente (o código usa pegada_na_agua). Aqui: o ecrã do Mestre a sério (cenas/mestre/mestre.tscn, com a
## arena num SubViewport), numa RODADA ABERTA (combate, rodada 4, a vez da heroína), com 3 figuras na funda do lago
## (a heroína, o orc e o lobo da fixture do servidor). Prova:
##   1. cada uma bóia (a base no nível − FLUTUA_M), o anel dela e o anel da vez estão à tona;
##   2. (com janela) os PÍXEIS, SEPARADOS: escondido só o CORPO (Marcador/Pivo), e escondidos só o ANEL + o NOME
##      (Marcador/Anel + Rotulo, este transparente; e, na figura da vez, o AnelDaVez), quantos píxeis do ecrã mudam.
##      E a figura inteira (corpo + anel + contacto + nome).
##      A água anda com TIME (não pára): cada contagem é antes → sem a parte → depois, e só contam os píxeis ESTÁVEIS
##      (iguais antes e depois) que mudam sem a parte, na zona da figura no ecrã (px reais); o ruído mede-se com a mesma
##      sequência sem esconder nada.
## As contagens são em píxeis reais (todos, sem amostragem).
## CAPTURAS=<pasta> grava a captura e as máscaras; CONTAGENS=<ficheiro> grava a tabela.
## Código de saída 0 se tudo passa, 1 se algo falha.

const CENA := "res://cenas/mestre/mestre.tscn"
const LagoFloresta := preload("res://mapa/floresta/lago_floresta.gd")
const Relevo := preload("res://mapa/floresta/relevo_floresta.gd")
const ModeloFigura := preload("res://cenas/comum/modelo_figura.gd")
const LIMIAR := 0.12  # a diferença de cor (soma RGB) que conta como «mudou» (a de figuras_no_lago.gd)
const ESTAVEL := 0.03  # abaixo disto, o píxel é o mesmo nas duas capturas «com» (estável: não é a água a andar)
const FOLGA_PX := 60  # a folga à volta da zona projectada da figura (o nome tem contorno; o recorte da vista)

var _total := 0
var _falhas := 0
var _rede: Node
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


func _quadros(n: int) -> void:
	for i in n:
		await process_frame


func _imagem() -> Image:
	await RenderingServer.frame_post_draw
	return root.get_texture().get_image()


func _fixture() -> Dictionary:
	var p := ProjectSettings.globalize_path("res://").path_join("../servidor/dados-exemplo/mesa-mestre.json")
	var d = JSON.parse_string(FileAccess.get_file_as_string(p))
	return d if d is Dictionary else {}


## Píxeis que mudam ao esconder a parte, dentro de `zona`, contando só os ESTÁVEIS: iguais (≤ ESTAVEL) na captura
## de ANTES e na de DEPOIS de a esconder (`com_a`, `com_b`), e diferentes (> LIMIAR) de ambas na captura SEM ela.
## A água anda com TIME (não pára); um píxel de água que mexe entre o antes e o depois fica de fora. Um píxel que a
## parte tapava e passa a mostrar água conta (antes e depois era a parte, estável). Todos os píxeis, sem amostragem.
static func _diferentes(com_a: Image, sem: Image, com_b: Image, zona: Rect2i, mascara: Image = null, cor := Color.WHITE) -> int:
	var n := 0
	for y in range(zona.position.y, zona.end.y):
		for x in range(zona.position.x, zona.end.x):
			var ca := com_a.get_pixel(x, y)
			var cb := com_b.get_pixel(x, y)
			if absf(ca.r - cb.r) + absf(ca.g - cb.g) + absf(ca.b - cb.b) > ESTAVEL:
				continue
			var cs := sem.get_pixel(x, y)
			if absf(ca.r - cs.r) + absf(ca.g - cs.g) + absf(ca.b - cs.b) > LIMIAR and absf(cb.r - cs.r) + absf(cb.g - cs.g) + absf(cb.b - cs.b) > LIMIAR:
				n += 1
				if mascara != null:
					mascara.set_pixel(x, y, cor)
	return n


## Conta os píxeis da parte: captura antes, esconde (`esconder`), captura sem ela, mostra (`mostrar`), captura depois.
func _contar(esconder: Callable, mostrar: Callable, zona: Rect2i, mascara: Image = null, cor := Color.WHITE) -> int:
	var com_a: Image = await _imagem()
	esconder.call()
	await _quadros(2)
	var sem: Image = await _imagem()
	mostrar.call()
	await _quadros(2)
	var com_b: Image = await _imagem()
	return _diferentes(com_a, sem, com_b, zona, mascara, cor)


## A zona da figura no ecrã: a caixa projectada do corpo, do anel (e do anel da vez) e do nome, com folga.
static func _zona_da_figura(cam: Camera3D, no: Node3D, extra: Array, para_ecra: Transform2D, limite: Rect2i) -> Rect2i:
	var pts: Array = []
	for mi in no.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		if m.mesh == null or not m.is_visible_in_tree():
			continue
		var c: AABB = m.global_transform * m.mesh.get_aabb()
		for i in 8:
			pts.append(c.get_endpoint(i))
	for e in extra:
		pts.append(e)
	var r := Rect2()
	var tem := false
	for p in pts:
		if cam.is_position_behind(p):
			continue
		var s := para_ecra * cam.unproject_position(p)
		r = Rect2(s, Vector2.ZERO) if not tem else r.expand(s)
		tem = true
	var z := Rect2i(r.position.floor(), r.size.ceil()).grow(FOLGA_PX)
	return z.intersection(limite)


## Três casas FUNDAS do lago (sem pé), afastadas, perto do meio da funda (como figuras_no_lago.gd).
static func _casas_fundas(arena, largura: int, altura: int) -> Array:
	var fundas: Array = []
	for y in altura:
		for x in largura:
			var c := Vector2i(x, y)
			var p: Vector3 = arena.centro_da_casa(c)
			if LagoFloresta.a_nadar(p.x, p.z):
				fundas.append(c)
	if fundas.is_empty():
		return []
	var meio := Vector2.ZERO
	for c in fundas:
		meio += Vector2(c)
	meio /= float(fundas.size())
	fundas.sort_custom(func(a, b): return Vector2(a).distance_to(meio) < Vector2(b).distance_to(meio))
	var escolhidas: Array = [fundas[0]]
	for c in fundas:
		if escolhidas.size() == 3:
			break
		var longe := true
		for e in escolhidas:
			if Vector2(c).distance_to(Vector2(e)) < 2.0:
				longe = false
		if longe:
			escolhidas.append(c)
	return escolhidas


func _correr() -> void:
	if DisplayServer.get_name() == "headless":
		print("agua_mestre: sem janela (headless) não há píxeis — nada contado. Correr com janela.")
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

	# A rodada aberta: combate, rodada 4, a vez da heroína; o mapa da floresta (50 × 50, como a arena da jogadora).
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
	var figs: Array = []  # [id, nome no ecrã, casa]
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

	print("== 1. a rodada aberta no ecrã do Mestre: cada figura bóia, os anéis à tona ==")
	_ok(arena._anel.visible, "o anel da vez está visível (rodada %d, a vez da heroína)" % int(vista["rodada"]))
	_ok(absf(arena._anel.global_position.y - nivel) < 0.1, "o anel da vez está à tona (%.3f m da água)" % (arena._anel.global_position.y - nivel))
	for g in figs:
		var no := arena._nos.get(g[0]) as Node3D
		_ok(no != null, "%s está no tabuleiro" % g[1])
		if no == null:
			continue
		_ok(absf(no.global_position.y - (nivel - LagoFloresta.FLUTUA_M)) < 0.01,
			"%s bóia: a base a %.3f m da tona (FLUTUA_M %.2f)" % [g[1], nivel - no.global_position.y, LagoFloresta.FLUTUA_M])
		var anel := no.get_node("Marcador/Anel") as Node3D
		_ok(absf(anel.global_position.y - (nivel + ModeloFigura.ALTURA_ANEL)) < 0.01, "%s: o anel de identificação está à tona" % g[1])

	print("== 2. os píxeis, separados: corpo vs. anel + nome ==")
	# O tabuleiro em píxeis REAIS do ecrã: o rectângulo do contentor (em unidades do HUD) × a escala final do ecrã.
	# A câmara projecta em píxeis do SubViewport; para_ecra leva-os a píxeis reais.
	var fin := root.get_final_transform()
	var tab: Rect2 = fin * c._tabuleiro.get_global_rect()
	var zona := Rect2i(tab.position.round(), tab.size.round()).intersection(Rect2i(Vector2i.ZERO, root.size))
	var sv: SubViewport = arena.get_viewport()
	var para_ecra := Transform2D(0.0, tab.size / Vector2(sv.size), 0.0, tab.position)
	var cam: Camera3D = sv.get_camera_3d()
	var com: Image = await _imagem()
	if capturas != "":
		com.save_jpg(capturas.path_join("mestre-lago-3-figuras-rodada-4.jpg"), 0.9)
	await _quadros(2)
	var com2: Image = await _imagem()
	var ruido_bruto := 0
	for y in range(zona.position.y, zona.end.y):
		for x in range(zona.position.x, zona.end.x):
			var ca := com.get_pixel(x, y)
			var cb := com2.get_pixel(x, y)
			if absf(ca.r - cb.r) + absf(ca.g - cb.g) + absf(ca.b - cb.b) > LIMIAR:
				ruido_bruto += 1
	_registo("# VC7 item 4 — a água no ecrã do Mestre, rodada aberta (rodada 4, a vez: heroína). Godot %s, %s, %s; janela %s; tabuleiro %s" % [
		Engine.get_version_info()["string"], RenderingServer.get_video_adapter_name(), RenderingServer.get_current_rendering_method(), root.size, zona])
	_registo("# píxeis reais (todos) que mudam (soma RGB > %.2f) ao esconder a parte, só os ESTÁVEIS (iguais, ≤ %.2f, na captura de antes e na de depois de a esconder), na zona da figura" % [LIMIAR, ESTAVEL])
	_registo("# escala final do ecrã %s; SubViewport do tabuleiro %s px → %s px reais" % [fin.get_scale(), sv.size, zona])
	_registo("# ruído bruto no tabuleiro (duas capturas seguidas, sem filtro): %d px — é a água a andar (TIME)" % ruido_bruto)
	_registo("# figura | casa | zona no ecrã (px reais) | ruído na zona (o mesmo filtro, sem esconder nada) | corpo (Pivo) | anel + nome | figura inteira")
	var mascara := Image.create(com.get_width(), com.get_height(), false, Image.FORMAT_RGB8)
	for g in figs:
		var no := arena._nos.get(g[0]) as Node3D
		if no == null:
			continue
		var pivo := no.get_node("Marcador/Pivo") as Node3D
		var anel := no.get_node("Marcador/Anel") as Node3D
		var rotulo := no.get_node("Rotulo") as Node3D
		var da_vez: bool = g[0] == vez
		var extra: Array = [rotulo.global_position + Vector3(0, 0.3, 0), rotulo.global_position - Vector3(0, 0.3, 0)]
		if da_vez:
			extra.append(arena._anel.global_position)
		var zf := _zona_da_figura(cam, no, extra, para_ecra, zona)
		var nada := func(): pass
		var ruido: int = await _contar(nada, nada, zf)
		var n_corpo: int = await _contar(func(): pivo.visible = false, func(): pivo.visible = true, zf, mascara, Color(1, 0.3, 0.3))
		# O nome esconde-se TRANSPARENTE (modulate a 0), não invisível: arrumar_nomes salta os invisíveis e
		# arruma os outros de novo (o nome do orc mexia-se e contava como do lobo).
		var contacto := no.get_node("Marcador/Contacto") as Node3D
		var lbl := rotulo as Label3D
		var cor_nome := lbl.modulate
		var cor_contorno := lbl.outline_modulate
		var nome_off := func():
			lbl.modulate = Color(cor_nome, 0.0)
			lbl.outline_modulate = Color(cor_contorno, 0.0)
		var nome_on := func():
			lbl.modulate = cor_nome
			lbl.outline_modulate = cor_contorno
		var esconder_marcas := func():
			anel.visible = false
			nome_off.call()
			if da_vez:
				arena._anel.visible = false
		var mostrar_marcas := func():
			anel.visible = true
			nome_on.call()
			if da_vez:
				arena._anel.visible = true
		var n_marcas: int = await _contar(esconder_marcas, mostrar_marcas, zf, mascara, Color(0.3, 0.6, 1))
		var esconder_tudo := func():
			pivo.visible = false
			contacto.visible = false
			esconder_marcas.call()
		var mostrar_tudo := func():
			pivo.visible = true
			contacto.visible = true
			mostrar_marcas.call()
		var n_tudo: int = await _contar(esconder_tudo, mostrar_tudo, zf)
		_registo("#   %s: zona %s" % [g[1], zf])
		_registo("%s | %s | %s | %d | %d | %d%s | %d" % [g[1], g[2], zf, ruido, n_corpo, n_marcas, " (com o anel da vez)" if da_vez else "", n_tudo])
		_ok(n_tudo >= 150 and n_tudo > 5 * ruido, "%s: a figura vê-se — %d px mudam sem ela (ruído na zona %d)" % [g[1], n_tudo, ruido])
		_ok(n_marcas >= 150 and n_marcas > 5 * ruido, "%s: o anel + o nome veem-se — %d px (ruído na zona %d)" % [g[1], n_marcas, ruido])
		_ok(n_corpo > 5 * maxi(ruido, 1), "%s: o corpo fura a água e vê-se — %d px (ruído na zona %d)" % [g[1], n_corpo, ruido])
	if capturas != "":
		mascara.get_region(zona).save_png(capturas.path_join("mestre-lago-mascara-corpo-vermelho-anel-nome-azul.png"))
	_fim(c, saida)


func _fim(c, saida: String) -> void:
	c.queue_free()
	await _quadros(2)
	print("")
	print("%d de %d verificações passaram." % [_total - _falhas, _total])
	_linhas.append("# %d de %d verificações passaram." % [_total - _falhas, _total])
	if saida != "":
		var f := FileAccess.open(saida, FileAccess.WRITE)
		f.store_string("\n".join(_linhas) + "\n")
		f.close()
	quit(1 if _falhas > 0 else 0)
