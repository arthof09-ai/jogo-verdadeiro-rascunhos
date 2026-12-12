extends SceneTree
## Ordem DEFINIÇÕES-INTERRUPTORES (auditoria mesa × protótipo, 12/12): as FOTOS dos dois interruptores novos da ⚙ nos
## dois estados, na arena a sério (arena.tscn com o HUD, o Estado e a Rede, sem servidor — as mensagens têm a forma do
## servidor, como em fotos_plano2_f3.gd):
##
##   0. o painel ⚙ aberto, com «Ajuda do grid» e «Números de dano» ao lado dos outros interruptores;
##   1. «Números de dano» Ligado (o golpe que acerta mostra 6 e 3) e Desligado (o mesmo golpe: nenhum número);
##   2. «Ajuda do grid» Ligada e Desligada, ao mover (casas iluminadas, cursor e custo) e ao mirar (marcador de alvo).
##
## Os interruptores mudam-se como a jogadora os muda (o CheckButton do painel). O ficheiro de preferências deste
## aparelho guarda-se antes e repõe-se no fim. Só com janela. CAPTURAS=<pasta> (obrigatório).
## Código de saída 0 se tudo o que se confere aqui passa.

const ARQ := "user://preferencias.cfg"
const CASA_DELA := Vector2i(24, 24)
const CASA_ORC := Vector2i(26, 24)
const ESPERA_S := 0.5

var _total := 0
var _falhas := 0
var _rede: Node
var _estado: Node
var _seq := 0
var _pasta := ""
var _arena
var _hud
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
	_receber({"type": "ROOM_EVENT", "seq": _seq, "revision": _rev, "ts": "2026-12-12T20:00:00.000Z", "tipo": tipo, "dados": dados})


func _figura(id: String, nome: String, lado: String, c: Vector2i, orientacao: String) -> Dictionary:
	return {"id": id, "nomePublico": nome, "lado": lado, "x": c.x, "y": c.y, "orientacao": orientacao, "visivel": "de_pe",
		"visual": {"glb": null, "alturaM": 2.25 if lado == "jogadora" else 2.6, "marcador": "marcador"}}


func _quadros(n: int) -> void:
	for i in n:
		await process_frame


func _foto(nome: String) -> void:
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	var caminho := _pasta.path_join(nome + ".png")
	img.save_png(caminho)
	print("  foto  ", caminho, "  ", img.get_size())


func _limpar_numeros() -> void:
	for c in _hud._numeros.get_children():
		c.free()


func _numeros_vivos() -> int:
	var n := 0
	for c in _hud._numeros.get_children():
		if not c.is_queued_for_deletion():
			n += 1
	return n


func _vd() -> Dictionary:
	return {"estado": "neutro", "numero": 0, "liquido": 0, "vantagem": 0, "desvantagem": 0, "anula": 0, "fontes": []}


## O golpe que acerta, partido por tipo (sala.js partesDoDano): cortante 6 + fogo 3.
func _golpe() -> void:
	var formula := {"expressao": "1d20+4", "conjuntos": [[15]], "bonus": 4, "ajusteVD": 0, "niveisVD": 0, "resultados": [19], "total": 19}
	_evento("ataque", {"atacanteId": "j1", "alvoId": "c1", "arma": "chicote-teste", "resultado": "acerto",
		"ataqueDeOportunidade": false, "total": 19, "faces": [15], "expressao": "1d20+4", "formula": formula})
	_evento("dano", {"alvoId": "c1", "autorId": "j1", "valor": 9, "tipos": ["cortante", "fogo"],
		"partes": [{"tipo": "cortante", "valor": 6}, {"tipo": "fogo", "valor": 3}]})


func _opcoes() -> void:
	var mover: Array = []
	for dx in range(-3, 4):
		for dy in range(-3, 4):
			var d := absi(dx) + absi(dy)
			if d == 0 or d > 3 or Vector2i(CASA_DELA.x + dx, CASA_DELA.y + dy) == CASA_ORC:
				continue
			mover.append({"x": CASA_DELA.x + dx, "y": CASA_DELA.y + dy, "custoM": 1.5 * d})
	_estado.receber_opcoes({"v": 2, "type": "ROOM_OPTIONS", "revision": _estado.revisao, "vezId": "j1", "orcamentoM": 4.5,
		"mover": mover, "ataques": [{"alvoId": "c1", "arma": "chicote-teste"}], "consumiveis": [], "acoes": ["encerrar"], "reacoes": []})


func _vertices_destaques() -> int:
	var m: Mesh = _arena._destaques.mesh
	if m == null or m.get_surface_count() == 0:
		return 0
	return (m.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()


func _correr() -> void:
	if DisplayServer.get_name() == "headless":
		print("fotos_definicoes: sem janela não há fotos. Correr com janela.")
		quit(0)
		return
	_pasta = OS.get_environment("CAPTURAS")
	if _pasta == "":
		printerr("CAPTURAS=<pasta> em falta")
		quit(2)
		return
	DirAccess.make_dir_recursive_absolute(_pasta)
	var existia := FileAccess.file_exists(ARQ)
	var antes := FileAccess.get_file_as_bytes(ARQ) if existia else PackedByteArray()
	if existia:
		DirAccess.remove_absolute(ARQ)  # nasce com os padrões (os dois Ligados)
	_rede = root.get_node("Rede")
	_estado = root.get_node("Estado")
	root.size = Vector2i(1920, 1080)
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
		"type": "ROOM_SNAPSHOT", "seq": _seq, "revision": 5, "ts": "2026-12-12T20:00:00.000Z", "fase": "combate",
		"mapa": {"largura": 50, "altura": 50, "casaM": 1.5},
		"figuras": [_figura("j1", "Arqueira de Bancada", "jogadora", CASA_DELA, "E"), _figura("c1", "Orc 1", "criatura", CASA_ORC, "W")],
		"iniciativa": ["j1", "c1"], "vezId": "j1", "rodada": 1,
		"ambiente": {"clima": "limpo", "luz": "dia"}, "fogo": {"casas": [], "aArder": []},
		"propria": {"figuraId": "j1", "vidaActual": 22, "vidaTotal": 22, "paLivre": 6, "paTotal": 6, "estadoMorte": null,
			"armaCaida": false, "armaQuebrada": false, "corpoPartido": false, "ficha": {}, "vd": _vd()},
	})
	await _quadros(6)
	_arena.camera.focar((_arena.centro_casa(CASA_DELA) + _arena.centro_casa(CASA_ORC)) * 0.5)
	_arena.camera.definir_zoom(1.6)
	_arena.camera._saltar()
	await _quadros(6)
	_hud = _arena.hud
	var Modo: Dictionary = _arena.Modo
	var chk_n: CheckButton = _hud._chk_numeros
	var chk_g: CheckButton = _hud._chk_ajuda_grid

	print("== 0. o painel ⚙ ==")
	_hud._alternar_config()
	await _quadros(6)
	_ok(chk_n.is_visible_in_tree() and chk_g.is_visible_in_tree() and chk_n.button_pressed and chk_g.button_pressed,
		"painel ⚙ aberto: «Ajuda do grid» e «Números de dano» à vista, os dois Ligados (padrão)")
	await _foto("00-definicoes-painel-ligados")

	print("== 1. Números de dano ==")
	_hud._fechar_config()
	await _quadros(2)
	_limpar_numeros()
	_golpe()
	await create_timer(ESPERA_S).timeout
	_ok(_numeros_vivos() == 2, "Ligado: o golpe que acerta mostra dois números (cortante 6, fogo 3)")
	await _foto("01-numeros-dano-ligado")
	await create_timer(1.6).timeout
	chk_n.button_pressed = false  # como a jogadora: o interruptor do painel
	_limpar_numeros()
	_rev += 1
	_golpe()
	await create_timer(ESPERA_S).timeout
	_ok(_numeros_vivos() == 0 and _hud._aviso.visible, "Desligado: o mesmo golpe, nenhum número (o aviso «Acertou!» fica)")
	await _foto("02-numeros-dano-desligado")
	chk_n.button_pressed = true
	_hud._alternar_config()
	await _quadros(6)
	chk_g.button_pressed = false
	await _quadros(2)
	await _foto("03-definicoes-painel-ajuda-desligada")
	chk_g.button_pressed = true
	_hud._fechar_config()
	await create_timer(1.6).timeout

	print("== 2. Ajuda do grid ==")
	_opcoes()
	await _quadros(2)
	_arena.definir_modo(Modo.MOVER)
	_arena._cursor = CASA_DELA + Vector2i(1, -2)
	_arena._atualizar_cursor()
	await _quadros(4)
	_ok(_vertices_destaques() > 0 and _arena._marcador.visible and _arena._rotulo_custo.visible,
		"Ligada, a mover: casas iluminadas, cursor e custo (%s)" % _arena._rotulo_custo.text)
	await _foto("04-ajuda-grid-ligada-mover")
	chk_g.button_pressed = false
	await _quadros(4)
	_ok(_vertices_destaques() == 0 and not _arena._marcador.visible and not _arena._rotulo_custo.visible and _arena.modo == Modo.MOVER,
		"Desligada, a mover: nenhuma casa iluminada, sem cursor nem custo (o Mover continua aberto)")
	await _foto("05-ajuda-grid-desligada-mover")
	chk_g.button_pressed = true
	_arena.definir_modo(Modo.ATAQUE)
	await _quadros(6)
	_ok(_arena.marcadores_alvo().has("c1"), "Ligada, a mirar: o alvo leva o marcador")
	await _foto("06-ajuda-grid-ligada-mirar")
	chk_g.button_pressed = false
	await _quadros(6)
	_ok(_arena.marcadores_alvo().is_empty() and _arena.modo == Modo.ATAQUE, "Desligada, a mirar: nenhum marcador (o Ataque continua aberto)")
	await _foto("07-ajuda-grid-desligada-mirar")
	chk_g.button_pressed = true
	_arena.definir_modo(Modo.NENHUM)

	DirAccess.remove_absolute(ARQ)
	if existia:
		var f := FileAccess.open(ARQ, FileAccess.WRITE)
		f.store_buffer(antes)
		f.close()
	print("")
	print("%d de %d verificações passaram." % [_total - _falhas, _total])
	quit(1 if _falhas > 0 else 0)
