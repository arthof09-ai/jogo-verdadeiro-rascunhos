extends SceneTree
## HUD-MESA-PROTÓTIPO: as FOTOS do ecrã da jogadora em cada estado da faixa, para o olho do Mestre ao lado do protótipo.
## A arena a sério, sem servidor (as mensagens com a forma do servidor). Só com janela:
##
##   CAPTURAS=<pasta> [RESOLUCOES=1920x1080,844x390] godot --path cliente -s res://testes/fotos_hud_prototipo.gd
##
## Fotos: base (a vez dela), mover, a andar, prévia, rolagem, resultado (com os números), vez de outro, ⚙ aberta
## (cada aba), confirmar o fim, fim da batalha (com o «↻ Recomeçar») e a batalha recomeçada. Código de saída 0 se tirou
## todas E se cada estado tinha à vista o que a foto prova (volta 2: as fotos 07 e 10 da entrega não o tinham).

var _rede: Node
var _estado: Node
var _pasta := ""
var _n := 0
var _rev := 5
var _falhas := 0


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


## Volta 2: a foto só vale se o estado estiver mesmo no ecrã.
func _exigir(cond: bool, o_que: String) -> void:
	if cond:
		print("estado ok: ", o_que)
	else:
		_falhas += 1
		printerr("ESTADO EM FALTA: ", o_que)


func _opcoes(mover: Array, ataques: Array, acoes: Array = ["encerrar"], orc: float = 6.0, vez := "fA") -> void:
	_estado.receber_opcoes({"v": 2, "type": "ROOM_OPTIONS", "revision": _rev, "vezId": vez, "orcamentoM": orc,
		"mover": mover, "ataques": ataques, "consumiveis": [], "acoes": acoes, "reacoes": []})


func _mover_a_volta(de: Vector2i, n: int) -> Array:
	var r: Array = []
	for dy in range(-n, n + 1):
		for dx in range(-n, n + 1):
			var d := absi(dx) + absi(dy)
			var c := de + Vector2i(dx, dy)
			if d == 0 or d > n or c in [Vector2i(27, 25), Vector2i(29, 25)]:
				continue
			r.append({"x": c.x, "y": c.y, "custoM": 1.5 * d})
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
	for tam in resolucoes:
		await _serie(tam)
	_rede._ws = null
	print("%d fotos, %d falhas" % [_n, _falhas])
	quit(1 if _falhas > 0 else 0)


func _serie(tam: Vector2i) -> void:
	DisplayServer.window_set_size(tam)
	root.size = tam
	await _quadros(2)
	_rev = 5
	_estado.limpar()
	_estado.aplicar_snapshot({
		"v": 2, "type": "ROOM_SNAPSHOT", "roomId": "sala-teste", "seq": 1, "revision": _rev, "fase": "combate",
		"mapa": {"largura": 50, "altura": 50, "casaM": 1.5}, "iniciativa": ["fA", "fB", "fC", "fD"], "vezId": "fA", "rodada": 2,
		"ambiente": {},
		"caixa": {"ligada": true, "ordemPor": "dinamico", "ordemDinamica": {"ordem": ["fA", "fB", "fC", "fD"], "fechada": false, "ultimo": "fA"}},
		"figuras": [
			{"id": "fA", "nomePublico": "Ong", "lado": "jogadora", "x": 25, "y": 25, "visivel": "de_pe", "orientacao": "N"},
			{"id": "fB", "nomePublico": "Lobo", "lado": "criatura", "x": 29, "y": 25, "visivel": "de_pe"},
			{"id": "fC", "nomePublico": "Orc", "lado": "criatura", "x": 30, "y": 30, "visivel": "de_pe"},
			{"id": "fD", "nomePublico": "Bandido", "lado": "criatura", "x": 27, "y": 25, "visivel": "de_pe"},
		],
		"propria": {"figuraId": "fA", "vidaActual": 31, "vidaTotal": 40, "paLivre": 19, "paTotal": 30,
			"vd": {"estado": "neutro", "numero": 0}},
	})
	_estado.minha_figura_id = "fA"
	var arena = (load("res://cenas/arena/arena.tscn") as PackedScene).instantiate()
	root.add_child(arena)
	await _quadros(6)
	var hud = arena.hud
	hud._ao_redimensionar()
	var M: Dictionary = arena.Modo
	_opcoes(_mover_a_volta(Vector2i(25, 25), 4), [{"alvoId": "fB", "arma": "chicote-teste", "vd": {"estado": "vantagem", "numero": 1}}],
		["encerrar", "correr"])
	await _quadros(4)
	await create_timer(1.0).timeout
	_exigir(hud._chip_vida.text == "VIDA 31/40" and hud._chip_alma.text == "ALMA · PA 19", "chip «VIDA 31/40» · «ALMA · PA 19»")
	await _foto("base-vez-dela")
	hud._ao_botao(M.MOVER)
	await _foto("mover")
	arena._escolher_casa(Vector2i(25, 28))
	await _foto("a-andar")
	arena._acabar_andar()
	_rede.fila._itens.clear()
	arena.definir_modo(M.NENHUM)
	hud._ao_botao(M.ATAQUE)
	await _quadros(2)
	arena._escolher_casa(Vector2i(29, 25))
	await _foto("previa")
	hud._e_confirmar.pressed.emit()
	_rede.fila._itens.clear()
	_rev += 1
	_estado.receber_evento({"v": 2, "type": "ROOM_EVENT", "seq": 2, "revision": _rev, "tipo": "ataque", "dados": {
		"atacanteId": "fA", "alvoId": "fB", "arma": "chicote-teste", "resultado": "acerto", "ataqueDeOportunidade": false,
		"total": 19, "faces": [15], "expressao": "1d20+4",
		"formula": {"expressao": "1d20+4", "conjuntos": [[15]], "bonus": 4, "total": 19}}})
	_estado.receber_evento({"v": 2, "type": "ROOM_EVENT", "seq": 3, "revision": _rev, "tipo": "dano", "dados": {
		"alvoId": "fB", "autorId": "fA", "valor": 9, "tipos": ["cortante", "fogo"],
		"partes": [{"tipo": "cortante", "valor": 6}, {"tipo": "fogo", "valor": 3}]}})
	await _foto("rolagem")
	hud._e_confirmar.pressed.emit()
	await create_timer(0.5).timeout
	await _foto("resultado-numeros")
	await create_timer(1.5).timeout
	# Volta 2 (FALHA 1): o servidor manda as opções da revisão nova depois do ataque — sem elas, o Encerrar não estava
	# na barra e o «confirmar o fim» nunca abria (as fotos 07 da entrega eram o resultado outra vez).
	_rev += 1
	_opcoes(_mover_a_volta(Vector2i(25, 25), 4), [], ["encerrar", "correr"])
	await _quadros(2)
	_exigir(hud._b_encerrar.is_visible_in_tree(), "Encerrar na barra")
	hud._b_encerrar.pressed.emit()
	await _quadros(3)
	_exigir(hud.estado_faixa() == "confirmar-fim" and hud._e_voltar.is_visible_in_tree() and hud._e_sim.is_visible_in_tree(),
		"confirmar-fim com «← Voltar» e «✓ Sim, encerrar»")
	await _foto("confirmar-fim")
	hud._e_voltar.pressed.emit()
	hud._alternar_config()
	await _foto("config")
	if hud.has_method("abrir_aba_config"):
		for aba in ["graficos", "som", "controles"]:
			hud.abrir_aba_config(aba)
			await _foto("config-" + aba)
	hud._fechar_config()
	# A vez de outro.
	_rev += 1
	_estado.receber_evento({"v": 2, "type": "ROOM_EVENT", "seq": 4, "revision": _rev, "tipo": "turno", "dados": {"vezId": "fB", "rodada": 2}})
	_estado.vez_id = "fB"
	_opcoes([], [], [], 0.0, "fB")
	await _quadros(2)
	await _foto("vez-de-outro")
	# Fim da batalha.
	_rev += 1
	_estado.receber_evento({"v": 2, "type": "ROOM_EVENT", "seq": 5, "revision": _rev, "tipo": "fim", "dados": {"desfecho": "vitoria"}})
	await _quadros(3)
	_exigir(hud.estado_faixa() == "fim" and hud._e_recomecar.is_visible_in_tree() and hud._aviso.text.contains("Recomeçar"),
		"fim com «↻ Recomeçar» e a frase que o manda apertar")
	await _foto("fim")
	# Volta 2 (FALHA 2): apertá-lo manda o recomeçar; o servidor responde com o snapshot da mesma batalha do zero.
	_rede.fila._itens.clear()
	hud._e_recomecar.pressed.emit()
	await _quadros(1)
	var saiu := false
	for id in (_rede.fila._itens as Dictionary).keys():
		var d = JSON.parse_string(_rede.fila._itens[id]["texto"])
		saiu = saiu or (d is Dictionary and d.get("acao", {}) == {"tipo": "recomecar"})
	_exigir(saiu, "o Recomeçar manda {tipo: recomecar}")
	_rede.fila._itens.clear()
	_rev += 1
	_estado.aplicar_snapshot({
		"v": 2, "type": "ROOM_SNAPSHOT", "roomId": "sala-teste", "seq": int(_estado.ultimo_seq) + 1, "revision": _rev,
		"fase": "combate", "mapa": {"largura": 50, "altura": 50, "casaM": 1.5}, "iniciativa": ["fA", "fB", "fC", "fD"],
		"vezId": "fA", "rodada": 1, "ambiente": {},
		"caixa": {"ligada": true, "ordemPor": "dinamico", "ordemDinamica": {"ordem": ["fA", "fB", "fC", "fD"], "fechada": false, "ultimo": "fA"}},
		"figuras": [
			{"id": "fA", "nomePublico": "Ong", "lado": "jogadora", "x": 25, "y": 25, "visivel": "de_pe", "orientacao": "N"},
			{"id": "fB", "nomePublico": "Lobo", "lado": "criatura", "x": 29, "y": 25, "visivel": "de_pe"},
			{"id": "fC", "nomePublico": "Orc", "lado": "criatura", "x": 30, "y": 30, "visivel": "de_pe"},
			{"id": "fD", "nomePublico": "Bandido", "lado": "criatura", "x": 27, "y": 25, "visivel": "de_pe"},
		],
		"propria": {"figuraId": "fA", "vidaActual": 40, "vidaTotal": 40, "paLivre": 30, "paTotal": 30,
			"vd": {"estado": "neutro", "numero": 0}},
	})
	_estado.minha_figura_id = "fA"
	_opcoes(_mover_a_volta(Vector2i(25, 25), 4), [], ["encerrar", "correr"])
	await _quadros(4)
	_exigir(hud.estado_faixa() == "base" and hud._chip_vida.text == "VIDA 40/40", "recomeçada: faixa na base, «VIDA 40/40»")
	await _foto("recomecou")
	arena.queue_free()
	await _quadros(3)
