extends SceneTree
## F4 (palavra do Mestre, 2026-12-14, guia de pendências itens 4 e 5): as FOTOS da entrega, com render de verdade.
## A arena a sério sobre o mapa da floresta, sem servidor: as mensagens com a forma do servidor; as opções de mover são
## as REAIS que o servidor manda na margem do lago (servidor/dados-exemplo/f4-agua-opcoes.json, gerada pelo teste do
## servidor). Só com janela:
##
##   CAPTURAS=<pasta> [RESOLUCOES=1920x1080,844x390] godot --path cliente -s res://testes/fotos_f4.gd
##
## Fotos: a lista de consumíveis aberta (itens de uma ficha de teste), a linha depois do uso, a lista na vez seguinte
## com a contagem baixada, e o Mover na margem do lago com o cursor numa casa a 2 passos EM SECO e a 2 passos NA ÁGUA
## (o rótulo é o custo do servidor: 3,0 m contra 6,0 m). Código de saída 0 se tirou todas e cada estado estava à vista.

var _rede: Node
var _estado: Node
var _pasta := ""
var _n := 0
var _rev := 5
var _falhas := 0

const ARQ_PREF := "user://preferencias.cfg"
const ITENS_FICHA := [
	{"itemId": "pocao-cura", "nome": "Poção de cura", "quantidade": 2, "local": "mochila"},
	{"itemId": "racao-viagem", "nome": "Ração de viagem", "quantidade": 1, "local": "anel-dimensao"},
]


func _init() -> void:
	process_frame.connect(_correr, CONNECT_ONE_SHOT)


func _quadros(n: int) -> void:
	for i in n:
		await process_frame


func _foto(nome: String) -> void:
	await _quadros(3)
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	_n += 1
	var arq := "%s/%02d-%s-%dx%d.png" % [_pasta, _n, nome, root.size.x, root.size.y]
	if img == null or img.save_png(arq) != OK:
		_falhas += 1
		printerr("FOTO FALHOU ", arq)
	else:
		print("foto ", arq)


func _exigir(cond: bool, o_que: String) -> void:
	if cond:
		print("estado ok: ", o_que)
	else:
		_falhas += 1
		printerr("ESTADO EM FALTA: ", o_que)


func _opcoes(mover: Array, consumiveis: Array, orc: float = 0.0) -> void:
	_estado.receber_opcoes({"v": 2, "type": "ROOM_OPTIONS", "revision": _rev, "vezId": "fA", "orcamentoM": orc,
		"mover": mover, "ataques": [], "consumiveis": consumiveis, "acoes": ["encerrar"], "reacoes": []})


func _ops_de(itens: Array) -> Array:
	var r: Array = []
	for c in itens:
		if int(c["quantidade"]) >= 1:
			var o: Dictionary = c.duplicate()
			o["alvos"] = []
			r.append(o)
	return r


func _textos_escolha(hud) -> Array:
	var r: Array = []
	for n in hud._caixa_escolha.get_children():
		if n is Button:
			r.append(n.text)
	return r


func _correr() -> void:
	_pasta = OS.get_environment("CAPTURAS")
	if _pasta == "":
		printerr("CAPTURAS=<pasta> é obrigatório")
		quit(2)
		return
	DirAccess.make_dir_recursive_absolute(_pasta)
	var resolucoes: Array = []
	for r in OS.get_environment("RESOLUCOES").split(",", false):
		var p := r.split("x")
		if p.size() == 2:
			resolucoes.append(Vector2i(int(p[0]), int(p[1])))
	if resolucoes.is_empty():
		resolucoes = [Vector2i(1920, 1080), Vector2i(844, 390)]
	_rede = root.get_node("Rede")
	_estado = root.get_node("Estado")
	_rede.persistir = false
	_rede._ativo = true
	_rede.papel = "jogadora"
	_rede.estado_ligacao = _rede.Ligacao.NA_MESA
	_rede._ws = WebSocketPeer.new()
	# As preferências deste aparelho não se sujam: a 360° e o zoom das fotos mudam-nas (hud._ao_camera grava-as);
	# guardam-se antes e repõem-se no fim, como em hud_prototipo.gd (sem isto, camera_segue corria depois na 360°).
	var pref_existia := FileAccess.file_exists(ARQ_PREF)
	var pref_antes := FileAccess.get_file_as_bytes(ARQ_PREF) if pref_existia else PackedByteArray()
	for tam in resolucoes:
		await _serie(tam)
	if pref_existia:
		var f := FileAccess.open(ARQ_PREF, FileAccess.WRITE)
		f.store_buffer(pref_antes)
		f.close()
	elif FileAccess.file_exists(ARQ_PREF):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(ARQ_PREF))
	_rede._ws = null
	print("%d fotos, %d falhas" % [_n, _falhas])
	quit(1 if _falhas > 0 else 0)


func _serie(tam: Vector2i) -> void:
	DisplayServer.window_set_size(tam)
	root.size = tam
	await _quadros(2)
	var fx = JSON.parse_string(FileAccess.get_file_as_string(
		ProjectSettings.globalize_path("res://").path_join("../servidor/dados-exemplo/f4-agua-opcoes.json")))
	_exigir(fx is Dictionary, "a fixture real do servidor carregou")
	if not (fx is Dictionary):
		return
	var her := Vector2i(int(fx["heroina"]["x"]), int(fx["heroina"]["y"]))
	_rev = 5
	_estado.limpar()
	_estado.aplicar_snapshot({
		"v": 2, "type": "ROOM_SNAPSHOT", "roomId": "sala-teste", "seq": 1, "revision": _rev, "fase": "combate",
		"mapa": {"largura": 50, "altura": 50, "casaM": 1.5}, "iniciativa": ["fA", "fB"], "vezId": "fA", "rodada": 2,
		"ambiente": {},
		"figuras": [
			{"id": "fA", "nomePublico": "Ong", "lado": "jogadora", "x": her.x, "y": her.y, "visivel": "de_pe", "orientacao": "S"},
			{"id": "fB", "nomePublico": "Lobo", "lado": "criatura", "x": 25, "y": 40, "visivel": "de_pe"},
		],
		"propria": {"figuraId": "fA", "vidaActual": 31, "vidaTotal": 40, "paLivre": 19, "paTotal": 30,
			"consumiveis": ITENS_FICHA.duplicate(true)},
	})
	_estado.minha_figura_id = "fA"
	var arena = (load("res://cenas/arena/arena.tscn") as PackedScene).instantiate()
	root.add_child(arena)
	await _quadros(6)
	var hud = arena.hud
	hud._ao_redimensionar()
	hud._ao_camera(1)  # 360°: a câmara segue a figura dela (a margem do lago fica longe do centro do campo)
	var M: Dictionary = arena.Modo
	_opcoes(fx["mover"], _ops_de(ITENS_FICHA), float(fx["orcamentoM"]))
	await _quadros(4)
	await create_timer(1.0).timeout

	# --- A. Consumíveis da ficha
	hud._b_consumivel.pressed.emit()
	await _quadros(2)
	var t := _textos_escolha(hud)
	_exigir(hud._painel_escolha.visible and hud._titulo_escolha.text == "Consumíveis de Ong — usar o quê?"
		and t.has("Poção de cura ×2 · mochila") and t.has("Ração de viagem ×1 · anel de dimensão"),
		"lista aberta com os itens da ficha: %s" % [t])
	await _foto("consumiveis-lista")
	for n in hud._caixa_escolha.get_children():
		if n is Button and n.text.begins_with("Poção de cura"):
			n.pressed.emit()
	await _quadros(2)
	_rede.fila._itens.clear()
	_rev += 1
	_estado.receber_evento({"v": 2, "type": "ROOM_EVENT", "seq": int(_estado.ultimo_seq) + 1, "revision": _rev, "tipo": "consumivel",
		"dados": {"figuraId": "fA", "itemId": "pocao-cura", "nome": "Poção de cura", "restante": 1}})
	_estado.revisao = _rev
	_opcoes(fx["mover"], [], float(fx["orcamentoM"]))  # a acção do turno foi gasta
	await _quadros(3)
	_exigir(hud._aviso.text == "Ong usou Poção de cura — resta 1.", "a linha depois do uso: «%s»" % hud._aviso.text)
	await _foto("consumivel-usado-linha")
	# A vez seguinte dela: o servidor oferece o que resta (a poção ×1).
	_rev += 1
	_estado.revisao = _rev
	_opcoes(fx["mover"], _ops_de(_estado.consumiveis_meus()), float(fx["orcamentoM"]))
	await _quadros(2)
	hud._b_consumivel.pressed.emit()
	await _quadros(2)
	t = _textos_escolha(hud)
	_exigir(hud._painel_escolha.visible and t.has("Poção de cura ×1 · mochila"), "na vez seguinte, a contagem baixada: %s" % [t])
	await _foto("consumiveis-contagem-baixada")
	hud._ao_escolha(Callable())
	await _quadros(1)

	# --- B. Água ao dobro: o mesmo caminho (2 passos a direito) em seco e na água
	var custo := {}
	for o in fx["mover"]:
		custo[Vector2i(int(o["x"]), int(o["y"]))] = float(o["custoM"])
	var agua := {}
	for a in fx["agua"]:
		agua[Vector2i(int(a[0]), int(a[1]))] = true
	var na_agua := Vector2i(-1, -1)
	var em_seco := Vector2i(-1, -1)
	for d in [Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 0), Vector2i(-1, 0)]:
		var c1: Vector2i = her + d
		var c2: Vector2i = her + d * 2
		if na_agua == Vector2i(-1, -1) and agua.has(c1) and agua.has(c2):
			na_agua = c2
		if em_seco == Vector2i(-1, -1) and custo.has(c1) and custo.has(c2) and not agua.has(c1) and not agua.has(c2):
			em_seco = c2
	# A câmara perto dela (≈14 m de largura à vista) para o rótulo do custo se ler; espera-se a câmara assentar.
	arena.camera.definir_zoom(arena.camera.largura_base() / 14.0)
	hud._ao_botao(M.MOVER)
	await create_timer(1.5).timeout
	for par in [["mover-2-casas-em-seco", em_seco, "3,0 m"], ["mover-2-casas-na-agua", na_agua, "6,0 m"]]:
		var c: Vector2i = par[1]
		# A câmara olha para o lado da casa medida (a casa fica acima dela no ecrã, fora da faixa de baixo).
		var lado: Vector2i = c - her
		var rumo_quer := 0.0 if lado.y < 0 else (180.0 if lado.y > 0 else (90.0 if lado.x > 0 else 270.0))
		if absf(arena.camera.rumo - rumo_quer) > 1.0:
			arena.camera.rumo = rumo_quer
			await create_timer(1.5).timeout
		arena._cursor = c
		arena._atualizar_cursor()
		await _quadros(2)
		_exigir(c != Vector2i(-1, -1) and arena._rotulo_custo.visible and arena._rotulo_custo.text == par[2],
			"%s: cursor em %s, o rótulo do servidor «%s» (esperado %s)" % [par[0], c, arena._rotulo_custo.text, par[2]])
		await _foto(par[0])
	# E a figura a andar pela água: o caminho que ela anda é o que o servidor cobra.
	arena._escolher_casa(na_agua)
	await _quadros(2)
	_exigir(arena.andando, "a andar para a casa de água")
	await _foto("a-andar-na-agua")
	arena._acabar_andar()
	_rede.fila._itens.clear()
	arena.definir_modo(M.NENHUM)
	arena.queue_free()
	await _quadros(3)
