extends SceneTree
## V1.2 (Plano 2, F5 §4): o feedback do golpe na ARENA a sério (cenas/arena/arena.tscn, o HUD, o Estado e a Rede),
## sem servidor. Prova:
##   1. a jogadora ENVIA o ataque (a intenção sai, fica em voo): nenhum indício — sem investida, flash, recuo, VFX
##      nem número — durante vários quadros;
##   2. o servidor confirma com o evento `ataque`: SÓ AGORA o atacante investe para o alvo (o indício de intenção);
##   3. o evento `dano`: flash no alvo, recuo para longe de quem bateu, VFX em flipbook, e o número no HUD com
##      28–36 px reais;
##   4. os números medem 28–36 px reais em qualquer janela (da 640×360 à 3840×2160);
##   5. o módulo do feedback não ouve a intenção, a fila, o recibo nem a Rede — só Estado.evento_aplicado.
## Com CAPTURAS=<pasta> e com janela (sem --headless), grava as capturas do golpe nessa pasta.
## Código de saída 0 se tudo passa, 1 se algo falha.

const Apresentacao := preload("res://dados/apresentacao.gd")
const CASA_DELA := Vector2i(24, 24)
const CASA_ORC := Vector2i(25, 24)

var _total := 0
var _falhas := 0
var _rede: Node
var _estado: Node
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


func _figura(id: String, nome: String, lado: String, c: Vector2i, orientacao: String) -> Dictionary:
	return {"id": id, "nomePublico": nome, "lado": lado, "x": c.x, "y": c.y, "orientacao": orientacao, "visivel": "de_pe",
		"visual": {"glb": null, "alturaM": 2.25 if lado == "jogadora" else 2.6, "marcador": "marcador"}}


func _snapshot(figuras: Array, vez: String) -> void:
	_seq += 1
	_receber({
		"type": "ROOM_SNAPSHOT", "seq": _seq, "revision": 5, "ts": "2026-12-08T05:00:00.000Z", "fase": "combate",
		"mapa": {"largura": 50, "altura": 50, "casaM": 1.5}, "figuras": figuras,
		"iniciativa": figuras.map(func(f): return f["id"]), "vezId": vez, "rodada": 1,
		"ambiente": {"clima": null, "luz": null}, "fogo": {"casas": [], "aArder": []},
		"propria": {"figuraId": "j1", "vidaActual": 22, "vidaTotal": 22, "paLivre": 6, "paTotal": 6, "estadoMorte": null,
			"armaCaida": false, "armaQuebrada": false, "corpoPartido": false, "ficha": {}},
	})


func _evento(tipo: String, dados: Dictionary) -> void:
	_seq += 1
	_receber({"type": "ROOM_EVENT", "seq": _seq, "revision": 6, "ts": "2026-12-08T05:00:01.000Z", "tipo": tipo, "dados": dados})


func _quadros(n: int) -> void:
	for i in n:
		await process_frame


func _esperar(s: float) -> void:
	await create_timer(s).timeout


## O maior afastamento do modelo da figura `id` (no chão, no mundo) desde `de`, medido quadro a quadro durante `s`
## segundos — um quadro lento (a 1.ª compilação de um shader) não deixa a medida cair entre dois quadros.
func _maior_desvio(arena, id: String, de: Vector3, s: float) -> Vector3:
	var m := (arena._nos[id] as Node3D).get_node("Marcador") as Node3D
	var maior := Vector3.ZERO
	var fim := Time.get_ticks_msec() + int(s * 1000.0 / maxf(Engine.time_scale, 0.01))
	while Time.get_ticks_msec() < fim:
		var d: Vector3 = m.global_position - de
		d.y = 0.0
		if d.length() > maior.length():
			maior = d
		await process_frame
	return maior


## O que se vê do feedback agora: o contador do módulo, os VFX na árvore, as camadas de flash e o modelo fora do sítio.
func _indicios(arena) -> Dictionary:
	var fb = arena.feedback_golpe
	var vfx := root.get_tree().get_nodes_in_group(&"vfx_golpe").size()
	var flash := 0
	var fora := 0
	for id in arena._nos:
		var m := (arena._nos[id] as Node3D).get_node("Marcador") as Node3D
		if m.position.length() > 0.001:
			fora += 1
		for mi in m.find_children("*", "MeshInstance3D", true, false):
			if (mi as MeshInstance3D).material_overlay != null:
				flash += 1
	var numeros: int = arena.hud._numeros.get_child_count()
	var soma := 0
	for k in fb.mostrados:
		soma += int(fb.mostrados[k])
	return {"contador": soma, "vfx": vfx, "flash": flash, "fora_do_sitio": fora, "numeros": numeros}


func _capturar(nome: String) -> void:
	if _capturas == "" or DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	var caminho := _capturas.path_join(nome + ".jpg")
	img.save_jpg(caminho, 0.9)
	print("  captura: ", caminho)


func _correr() -> void:
	_capturas = OS.get_environment("CAPTURAS")
	if _capturas != "":
		DirAccess.make_dir_recursive_absolute(_capturas)
		# só nas capturas: o tempo do jogo a 1/6, para cada fase do golpe (0,06–0,3 s) caber num quadro gravado
		Engine.time_scale = 1.0 / 6.0
	_rede = root.get_node("Rede")
	_estado = root.get_node("Estado")
	root.size = Vector2i(1280, 720)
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
	_snapshot([_figura("j1", "Arqueira de Bancada", "jogadora", CASA_DELA, "E"), _figura("c1", "Orc 1", "criatura", CASA_ORC, "W")], "j1")
	await _quadros(6)
	# perto do golpe (zoom máximo da câmara da mesa, foco entre as duas), para as capturas se lerem
	arena.camera.focar((arena.centro_casa(CASA_DELA) + arena.centro_casa(CASA_ORC)) * 0.5)
	arena.camera.definir_zoom(3.0)
	arena.camera._saltar()
	_ok(arena._nos.has("j1") and arena._nos.has("c1"), "as duas figuras estão na arena")
	_ok(arena.feedback_golpe != null, "a arena tem o feedback do golpe")
	await _quadros(3)
	await _capturar("golpe-0-antes")

	print("== 1. a jogadora ENVIA o ataque: nenhum indício antes de o servidor confirmar ==")
	var antes := _indicios(arena)
	_ok(antes == {"contador": 0, "vfx": 0, "flash": 0, "fora_do_sitio": 0, "numeros": 0}, "antes de tudo, nada %s" % [antes])
	var id: String = _rede.enviar_intencao({"tipo": "atacar", "alvoId": "c1", "arma": "arco-teste"}, 5)
	_ok(id != "" and _rede.fila.tem_em_voo(), "a intenção de ataque saiu e está em voo (%s)" % id)
	for i in 12:
		await process_frame
		var agora := _indicios(arena)
		if agora != antes:
			_ok(false, "quadro %d depois de enviar: apareceu um indício SEM confirmação %s" % [i, agora])
			break
	var depois_envio := _indicios(arena)
	_ok(depois_envio == antes, "12 quadros depois de enviar, sem confirmação: nenhum indício %s" % [depois_envio])
	await _capturar("golpe-1-enviado-sem-confirmacao")

	print("== 2. o servidor confirma: o evento `ataque` — a investida (o indício de intenção) ==")
	var pos_j1_antes: Vector3 = (arena._nos["j1"] as Node3D).get_node("Marcador").global_position
	_evento("ataque", {"atacanteId": "j1", "alvoId": "c1", "arma": "arco-teste", "resultado": "acerto", "ataqueDeOportunidade": false})
	await _quadros(2)
	await _capturar("golpe-2-investida")
	var para_orc: Vector3 = (arena._nos["c1"] as Node3D).global_position - (arena._nos["j1"] as Node3D).global_position
	var andou: Vector3 = await _maior_desvio(arena, "j1", pos_j1_antes, 0.35)
	_ok(arena.feedback_golpe.mostrados["investida"] == 1 and andou.length() > 0.15 and andou.normalized().dot(Vector3(para_orc.x, 0, para_orc.z).normalized()) > 0.9,
		"depois do `ataque`: a atacante investe PARA o alvo (até %.2f m)" % andou.length())

	print("== 3. o evento `dano`: flash, recuo, VFX em flipbook e o número ==")
	var orc := arena._nos["c1"] as Node3D
	var pos_orc_antes: Vector3 = orc.get_node("Marcador").global_position
	_evento("dano", {"alvoId": "c1", "autorId": "j1", "valor": 7, "tipos": ["perfurante"]})
	await _quadros(2)
	var ind := _indicios(arena)
	_ok(ind["flash"] > 0 and arena.feedback_golpe.mostrados["flash"] == 1, "flash: o corpo do alvo acende (%d malha(s))" % ind["flash"])
	_ok(ind["vfx"] == 1, "VFX: o flipbook está por cima do alvo")
	await _capturar("golpe-3-flash-vfx")
	var vfx := root.get_tree().get_nodes_in_group(&"vfx_golpe")[0] as Sprite3D if ind["vfx"] > 0 else null
	_ok(vfx != null and vfx.hframes * vfx.vframes == 8 and vfx.texture.get_width() == 256 and vfx.texture.get_height() == 128,
		"VFX em flipbook: folha de 4 × 2 quadros (256 × 128 px)")
	var recuou: Vector3 = await _maior_desvio(arena, "c1", pos_orc_antes, 0.12)
	_ok(recuou.length() > 0.1 and recuou.normalized().dot(Vector3(para_orc.x, 0, para_orc.z).normalized()) > 0.9,
		"recuo: o alvo afasta-se de quem bateu (até %.2f m)" % recuou.length())
	var frame_mais := vfx.frame if is_instance_valid(vfx) else -1
	_ok(frame_mais > 0, "o flipbook avança (quadro %d)" % frame_mais)
	await _capturar("golpe-4-recuo-numero")
	var hud = arena.hud
	var rotulo: Label = hud._numeros.get_child(0) if hud._numeros.get_child_count() > 0 else null
	var px := float(rotulo.label_settings.font_size) * float(hud._escala) if rotulo != null else 0.0
	_ok(rotulo != null and rotulo.text == "7" and px >= 28.0 and px <= 36.0, "o número «7» mede %.1f px reais (28–36)" % px)
	await _esperar(0.8)
	var fim := _indicios(arena)
	_ok(fim["flash"] == 0 and fim["vfx"] == 0 and fim["fora_do_sitio"] == 0, "acabado o golpe: sem flash, sem VFX, as figuras no sítio %s" % [fim])
	await _capturar("golpe-5-depois")

	print("== 4. os números de dano: 28–36 px reais em qualquer janela ==")
	var fora: Array = []
	for tam in [Vector2(640, 360), Vector2(960, 540), Vector2(1280, 720), Vector2(1366, 768), Vector2(1920, 1080), Vector2(2560, 1440), Vector2(3840, 2160), Vector2(720, 1280), Vector2(390, 844)]:
		var e := minf(tam.x / float(Apresentacao.LARGURA_BASE), tam.y / float(Apresentacao.ALTURA_BASE))
		var fonte := maxi(Apresentacao.FONTE_BASE, ceili(Apresentacao.FONTE_MIN_PX_REAIS / e))
		var real := float(hud.tamanho_numero_dano(fonte, e)) * e
		if real < 28.0 or real > 36.0:
			fora.append("%s: %.1f px" % [tam, real])
	_ok(fora.is_empty(), "em 9 janelas (640×360 a 3840×2160, retrato incluído) o número mede 28–36 px reais %s" % [fora])

	print("== 5. o módulo do feedback só ouve os eventos do servidor ==")
	var src := FileAccess.get_file_as_string("res://cenas/comum/feedback_golpe.gd")
	var codigo := ""
	for linha in src.split("\n"):
		if not linha.strip_edges().begins_with("#"):
			codigo += linha + "\n"
	_ok(codigo.count(".connect(") == 1 and codigo.contains("estado.evento_aplicado.connect(_ao_evento)"), "feedback_golpe.gd liga-se a UM sinal: Estado.evento_aplicado")
	var proibidos: Array = []
	for p in ["Rede", "enviar", "intencao", "fila", "recibo", "acao_pedida", "_toque", "input"]:
		if codigo.contains(p):
			proibidos.append(p)
	_ok(proibidos.is_empty(), "feedback_golpe.gd não toca na intenção, na fila, no recibo, na Rede nem no toque %s" % [proibidos])

	Engine.time_scale = 1.0
	arena.queue_free()
	await _quadros(2)
	print("")
	print("%d de %d verificações passaram." % [_total - _falhas, _total])
	quit(1 if _falhas > 0 else 0)
