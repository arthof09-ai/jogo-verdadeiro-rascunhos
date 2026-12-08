extends SceneTree
## D-AUD-02 (Plano 2, F5 §5): a figura vê-se na água. Uma rodada com 3 figuras no lago (como a `r-37z` da auditoria:
## a heroína, o orc e o lobo), na arena da jogadora a sério (arena.tscn, sem servidor). Prova:
##   0. o ANTES: com o pé no leito (a `pegada` que as arenas usavam), na funda cada uma das 3 ficava toda debaixo
##      de água — era isso que as fazia desaparecer;
##   1. agora cada uma BÓIA (base no nível − FLUTUA_M, o valor de sempre: 1,25 m), o corpo fura a tona e o anel de
##      identificação está à tona, dentro da imagem;
##   2. o FLUTUA_M não mudou (1,25) — o resíduo (quanto afunda, o custo da água) é do Mestre; e o ecrã do Mestre
##      usa a mesma regra (pegada_na_agua);
##   3. (com janela) os PÍXEIS: escondida cada figura, a imagem muda onde ela está — nenhuma desapareceu.
## Com CAPTURAS=<pasta> e com janela (sem --headless), grava as capturas nessa pasta.
## Código de saída 0 se tudo passa, 1 se algo falha.

const LagoFloresta := preload("res://mapa/floresta/lago_floresta.gd")
const Relevo := preload("res://mapa/floresta/relevo_floresta.gd")
const Assentamento := preload("res://cenas/arena/assentamento.gd")
const ModeloFigura := preload("res://cenas/comum/modelo_figura.gd")

var _total := 0
var _falhas := 0
var _rede: Node
var _seq := 0
var _capturas := ""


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


func _quadros(n: int) -> void:
	for i in n:
		await process_frame


func _com_janela() -> bool:
	return DisplayServer.get_name() != "headless"


func _imagem() -> Image:
	await RenderingServer.frame_post_draw
	return root.get_texture().get_image()


func _capturar(nome: String) -> void:
	if _capturas == "" or not _com_janela():
		return
	var img: Image = await _imagem()
	var caminho := _capturas.path_join(nome + ".jpg")
	img.save_jpg(caminho, 0.9)
	print("  captura: ", caminho)


## Três casas FUNDAS do lago (sem pé), afastadas umas das outras, perto do meio da funda.
func _casas_fundas(arena) -> Array:
	var fundas: Array = []
	for y in arena.altura:
		for x in arena.largura:
			var c := Vector2i(x, y)
			var p: Vector3 = arena.centro_casa(c)
			if LagoFloresta.a_nadar(p.x, p.z) and arena.pes_recusados().is_empty():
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
	_capturas = OS.get_environment("CAPTURAS")
	if _capturas != "":
		DirAccess.make_dir_recursive_absolute(_capturas)
	_rede = root.get_node("Rede")
	root.size = Vector2i(1280, 720)
	await process_frame
	_rede.persistir = false
	_rede.papel = "jogadora"
	_rede._ativo = true
	_rede.estado_ligacao = _rede.Ligacao.NA_MESA
	_rede._ws = WebSocketPeer.new()
	_receber({"type": "ROOM_WELCOME", "seatId": "s1", "seatToken": "t", "papel": "jogadora"})
	var arena = (load("res://cenas/arena/arena.tscn") as PackedScene).instantiate()
	root.add_child(arena)
	await _quadros(4)
	_seq += 1
	_receber({"type": "ROOM_SNAPSHOT", "seq": _seq, "revision": 5, "ts": "2026-12-08T05:30:00.000Z", "fase": "combate",
		"mapa": {"largura": 50, "altura": 50, "casaM": 1.5}, "figuras": [], "iniciativa": [], "vezId": "", "rodada": 4,
		"ambiente": {"clima": null, "luz": null}, "fogo": {"casas": [], "aArder": []}})
	await _quadros(3)
	var casas := _casas_fundas(arena)
	_ok(casas.size() == 3, "há 3 casas fundas (sem pé) no lago para a rodada %s" % [casas])
	if casas.size() < 3:
		_fim(arena)
		return
	var figs := [
		{"id": "j1", "nomePublico": "Heroína Teste", "lado": "jogadora", "visual": {"glb": null, "alturaM": 2.25, "marcador": "marcador"}},
		{"id": "c1", "nomePublico": "Orc 1", "lado": "criatura", "visual": {"glb": null, "alturaM": 3.6, "marcador": "marcador"}},
		{"id": "c2", "nomePublico": "Lobo 1", "lado": "criatura", "visual": {"glb": null, "alturaM": 1.35, "marcador": "marcador-lobo"}},
	]
	for i in 3:
		figs[i]["x"] = (casas[i] as Vector2i).x
		figs[i]["y"] = (casas[i] as Vector2i).y
		figs[i]["orientacao"] = "S"
		figs[i]["visivel"] = "de_pe"
	_seq += 1
	_receber({"type": "ROOM_SNAPSHOT", "seq": _seq, "revision": 6, "ts": "2026-12-08T05:30:01.000Z", "fase": "combate",
		"mapa": {"largura": 50, "altura": 50, "casaM": 1.5}, "figuras": figs, "iniciativa": ["j1", "c1", "c2"], "vezId": "j1",
		"rodada": 4, "ambiente": {"clima": null, "luz": null}, "fogo": {"casas": [], "aArder": []},
		"propria": {"figuraId": "j1", "vidaActual": 22, "vidaTotal": 22, "paLivre": 6, "paTotal": 6, "estadoMorte": null,
			"armaCaida": false, "armaQuebrada": false, "corpoPartido": false, "ficha": {}}})
	await _quadros(4)
	var meio := Vector3.ZERO
	for c in casas:
		meio += arena.centro_casa(c)
	arena.camera.focar(meio / 3.0)
	arena.camera.definir_zoom(2.2)
	arena.camera._saltar()
	await create_timer(0.6).timeout  # os tweens do pé (0,25 s) assentam
	var nivel := Relevo.nivel_lago()

	print("== 0. o ANTES: com o pé no leito (a regra que as arenas usavam), quem ficava toda debaixo de água ==")
	var submersas := 0
	for i in 3:
		var p: Vector3 = arena.centro_casa(casas[i])
		var leito := float(Assentamento.pegada(p.x, p.z, Assentamento.raio_pegada(arena.casa_m))["y"])
		var altura := float(figs[i]["visual"]["alturaM"])
		var debaixo := leito + altura < nivel
		if debaixo:
			submersas += 1
		print("  antes %s: leito a %.2f m da tona, corpo de %.2f m — %s" % [figs[i]["nomePublico"], nivel - leito, altura,
			"TODA SUBMERSA (desaparecia)" if debaixo else "só o cimo (%.2f m) furava" % (leito + altura - nivel)])
	_ok(submersas >= 2, "antes: %d das 3 figuras ficavam toda debaixo de água no leito (o defeito D-AUD-02 reproduz-se)" % submersas)

	print("== 1. agora: bóia, o corpo fura a tona, o anel está à tona e na imagem ==")
	var cam: Camera3D = arena.camera
	var tam := root.get_visible_rect().size
	for i in 3:
		var id := str(figs[i]["id"])
		var no := arena._nos.get(id) as Node3D
		_ok(no != null, "%s está na arena" % figs[i]["nomePublico"])
		if no == null:
			continue
		var m := no.get_node("Marcador") as Node3D
		var base_y := no.global_position.y
		_ok(absf(base_y - (nivel - LagoFloresta.FLUTUA_M)) < 0.01, "%s bóia: a base a %.3f m da tona (FLUTUA_M %.2f)" % [figs[i]["nomePublico"], nivel - base_y, LagoFloresta.FLUTUA_M])
		var caixa := _caixa_global(m.get_node("Pivo"))
		var fora_agua := caixa.end.y - nivel
		_ok(fora_agua > 0.05, "%s: o corpo fura a tona (%.2f m acima da água)" % [figs[i]["nomePublico"], fora_agua])
		var anel := m.get_node("Anel") as Node3D
		_ok(absf(anel.global_position.y - (nivel + ModeloFigura.ALTURA_ANEL)) < 0.01, "%s: o anel de identificação está à tona" % figs[i]["nomePublico"])
		var e := cam.unproject_position(anel.global_position)
		_ok(not cam.is_position_behind(anel.global_position) and Rect2(Vector2.ZERO, tam).has_point(e), "%s: o anel está na imagem (%.0f, %.0f)" % [figs[i]["nomePublico"], e.x, e.y])
		var rotulo := no.get_node("Nome") as Label3D
		var er := cam.unproject_position(rotulo.global_position)
		_ok(rotulo.is_visible_in_tree() and rotulo.text == str(figs[i]["nomePublico"]) and rotulo.global_position.y > nivel and Rect2(Vector2.ZERO, tam).has_point(er),
			"%s: o nome está acima da água e na imagem (%.0f, %.0f)" % [figs[i]["nomePublico"], er.x, er.y])

	print("== 2. os valores não mudaram ==")
	_ok(is_equal_approx(LagoFloresta.FLUTUA_M, 1.25), "FLUTUA_M continua 1,25 m (o resíduo é decisão do Mestre)")
	for ecra in ["res://cenas/arena/arena.gd", "res://cenas/mestre/arena_mestre.gd"]:
		var src := FileAccess.get_file_as_string(ecra)
		_ok(src.contains("Assentamento.pegada_na_agua(") and not src.contains("Assentamento.pegada("),
			"%s: o pé da figura usa a regra da água (pegada_na_agua), a mesma nos dois ecrãs" % ecra.get_file())

	await _capturar("lago-3-figuras-rodada-4")
	print("== 3. os píxeis: escondida cada figura, a imagem muda onde ela está ==")
	if _com_janela():
		var com: Image = await _imagem()
		for i in 3:
			var no := arena._nos.get(str(figs[i]["id"])) as Node3D
			if no == null:
				continue
			no.visible = false
			await _quadros(2)
			var sem: Image = await _imagem()
			no.visible = true
			await _quadros(2)
			var n := _pixeis_diferentes(com, sem)
			_ok(n >= 150, "%s: a imagem muda em %d píxeis sem ela (≥ 150: vê-se)" % [figs[i]["nomePublico"], n])
	else:
		print("  (sem janela: os píxeis medem-se só com janela — ver provas/vc4-f5-agua/)")
	_fim(arena)


func _fim(arena) -> void:
	arena.queue_free()
	await _quadros(2)
	print("")
	print("%d de %d verificações passaram." % [_total - _falhas, _total])
	quit(1 if _falhas > 0 else 0)


static func _caixa_global(no: Node) -> AABB:
	var caixa := AABB()
	var tem := false
	for mi in no.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		if m.mesh == null:
			continue
		var c: AABB = m.global_transform * m.mesh.get_aabb()
		caixa = c if not tem else caixa.merge(c)
		tem = true
	if no is MeshInstance3D and (no as MeshInstance3D).mesh != null:
		var c0: AABB = (no as MeshInstance3D).global_transform * (no as MeshInstance3D).mesh.get_aabb()
		caixa = c0 if not tem else caixa.merge(c0)
	return caixa


static func _pixeis_diferentes(a: Image, b: Image) -> int:
	var n := 0
	for y in range(0, a.get_height(), 2):
		for x in range(0, a.get_width(), 2):
			var ca := a.get_pixel(x, y)
			var cb := b.get_pixel(x, y)
			if absf(ca.r - cb.r) + absf(ca.g - cb.g) + absf(ca.b - cb.b) > 0.12:
				n += 1
	return n
