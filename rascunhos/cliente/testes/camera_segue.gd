extends SceneTree
## HUD-MESA-PROTÓTIPO, bloco D (itens 14–18): a câmara da jogadora com as regras do protótipo (cena.js). Substitui a
## medida da D-AUD-05 (ORDEM-PLANO-2-F1: a câmara seguia a figura dela na Fixa) — o item 15 desta ordem acaba esse
## seguimento automático: na Fixa vê-se o campo todo; a 360° gira à volta dela.
##
##   godot --headless --path cliente -s res://testes/camera_segue.gd
##
## A ARENA a sério (cenas/arena/arena.tscn: a câmara da mesa, o HUD, o Estado e a Rede), sem servidor:
##   1. a Fixa olha para o centro do campo, não para ninguém;
##   2. item 15: a colocação e o andar dela não puxam a Fixa (acabou o seguimento automático);
##   3. item 18: o arrasto na Fixa não desloca nem roda — avisa uma vez por gesto, com a frase do protótipo;
##   4. item 17: a largura de base do protótipo (com o termo das linhas), zoom de 0,45× até 3 m visíveis, a Fixa a 1,5×
##      vê o campo todo;
##   5. item 16: a 360° gira à volta da figura dela (o pivô anda com ela);
##   6. item 14: a Dinâmica (só na 360°) vira para ver a acção de lado; o arrasto manda; desligada não vira;
##   7. item 16: pedir o Panorama dá a Fixa (a livre é só do Mestre);
##   8. a câmara sem as regras do protótipo (a do Mestre) fica como estava.
## Grelha 50×50 @ 1,5 m (a grelha-mapa da linha), janela 1280×720 (a da jogadora na bancada).
## Código de saída 0 se tudo passa, 1 se algo falha.

const CameraMesa := preload("res://camera/camera_mesa.gd")
const CASA_DELA := Vector2i(38, 4)  # a casa da heroína da bancada (ORDEM-D-AUD-04-BANCADA)

var _total := 0
var _falhas := 0
var _rede: Node
var _estado: Node
var _seq := 0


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


func _figura(id: String, nome: String, lado: String, c: Vector2i) -> Dictionary:
	return {"id": id, "nomePublico": nome, "lado": lado, "x": c.x, "y": c.y, "orientacao": "S", "visivel": "de_pe"}


func _snapshot(fase: String, figuras: Array, vez: String) -> void:
	_seq += 1
	_receber({
		"type": "ROOM_SNAPSHOT", "seq": _seq, "revision": 5, "ts": "2026-11-23T21:00:00.000Z", "fase": fase,
		"mapa": {"largura": 50, "altura": 50, "casaM": 1.5}, "figuras": figuras,
		"iniciativa": figuras.map(func(f): return f["id"]), "vezId": vez, "rodada": 1 if fase == "combate" else 0,
		"ambiente": {"clima": null, "luz": null}, "fogo": {"casas": [], "aArder": []},
		"propria": {"figuraId": "j1", "vidaActual": 22, "vidaTotal": 22, "paLivre": 6, "paTotal": 6, "estadoMorte": null,
			"armaCaida": false, "armaQuebrada": false, "corpoPartido": false, "ficha": {}},
	})


func _evento(tipo: String, dados: Dictionary) -> void:
	_seq += 1
	_receber({"type": "ROOM_EVENT", "seq": _seq, "revision": 5, "ts": "2026-11-23T21:00:01.000Z", "tipo": tipo, "dados": dados})


func _mover(id: String, de: Vector2i, para: Vector2i) -> void:
	_evento("movimento", {"figuraId": id, "de": {"x": de.x, "y": de.y}, "para": {"x": para.x, "y": para.y}, "caminho": []})


func _quadros(n: int) -> void:
	for i in n:
		await process_frame


## Onde a casa se vê na imagem (fracção 0..1), com a câmara já assente no foco que tem.
func _no_ecra(arena: Node, c: Vector2i) -> Vector2:
	var cam: Camera3D = arena.camera
	arena.camera._saltar()
	var tam := cam.get_viewport().get_visible_rect().size
	var e := cam.unproject_position(arena.centro_casa(c))
	return Vector2(e.x / tam.x, e.y / tam.y)


static func _no_terco_central(f: Vector2) -> bool:
	return f.x >= 1.0 / 3.0 and f.x <= 2.0 / 3.0 and f.y >= 1.0 / 3.0 and f.y <= 2.0 / 3.0


static func _perto(a: Vector3, b: Vector3) -> bool:
	return Vector2(a.x, a.z).distance_to(Vector2(b.x, b.z)) < 0.01


func _correr() -> void:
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

	print("== 1. Fixa: a câmara olha para o centro do campo (o campo todo), não para ninguém ==")
	_snapshot("lobby", [], "")
	var arena = (load("res://cenas/arena/arena.tscn") as PackedScene).instantiate()
	root.add_child(arena)
	await _quadros(4)
	var cam = arena.camera
	var meio := Vector3(arena.origem.x + arena.largura * arena.casa_m * 0.5, 0.0, arena.origem.y + arena.altura * arena.casa_m * 0.5)
	_ok(arena.largura == 50 and arena.altura == 50 and is_equal_approx(arena.casa_m, 1.5), "a grelha é a 50×50 @ 1,5 m (%d×%d @ %s)" % [arena.largura, arena.altura, arena.casa_m])
	_ok(cam.regras_prototipo and cam.modo == CameraMesa.Modo.FIXA, "a câmara da jogadora usa as regras do protótipo, na Fixa")
	_ok(_perto(cam._foco_alvo(), meio), "a Fixa olha para o centro do campo (%s)" % cam._foco_alvo())

	print("== 2. item 15: a colocação e o andar dela já não puxam a câmara na Fixa (acabou o seguimento automático) ==")
	_evento("colocacao", {"figuraId": "j1", "nomePublico": "Arqueira de Bancada", "lado": "jogadora", "x": CASA_DELA.x, "y": CASA_DELA.y, "orientacao": "S", "visivel": "de_pe"})
	_evento("turno", {"figuraId": "j1", "rodada": 1})
	await _quadros(2)
	_ok(_perto(cam._foco_alvo(), meio), "colocada em %s, a Fixa continua no centro do campo" % CASA_DELA)
	_mover("j1", CASA_DELA, Vector2i(30, 12))
	await _quadros(2)
	_ok(_perto(cam._foco_alvo(), meio), "ela anda para longe e a Fixa não a segue")
	var f := _no_ecra(arena, Vector2i(30, 12))
	print("  MEDIDA Fixa 1,5×: a casa dela vê-se em (%.3f, %.3f) da imagem; largura visível no foco %.1f m" % [f.x, f.y, cam.largura_visivel()])
	_ok(is_equal_approx(cam.zoom, 1.5), "a Fixa nasce a 1,5× (palavra do Mestre e protótipo): %.2f" % cam.zoom)

	print("== 3. item 18: o arrasto na Fixa não mexe a vista e diz porquê ==")
	var avisos: Array = []
	cam.arrasto_na_fixa.connect(func(): avisos.append(1))
	var foco_antes: Vector3 = cam.foco
	cam._deslocar(Vector2(80.0, 30.0))
	cam._deslocar(Vector2(40.0, 0.0))
	_ok(_perto(cam.foco, foco_antes) and _perto(cam._foco_alvo(), meio), "o arrasto não desloca a Fixa")
	_ok(avisos.size() == 1 and arena.hud._aviso.text == "O arrasto só gira na câmera 360° — mude em ⚙ → Câmera → 360°.",
		"um aviso por gesto, com a frase do protótipo («%s»)" % arena.hud._aviso.text)
	var rumo_fixa: float = cam._rumo_alvo()
	cam._orbitar(Vector2(100.0, 0.0))
	_ok(is_equal_approx(cam._rumo_alvo(), rumo_fixa), "e não roda")

	print("== 4. item 17: o zoom do protótipo — de 0,45× até à largura visível de 3 m ==")
	var base: float = cam.largura_base()
	var vp: Vector2 = cam.get_viewport().get_visible_rect().size
	var esperada := maxf(50.0 * 1.5 * 1.25, 50.0 * 1.5 * sin(1.12) * 1.25 * vp.x / maxf(150.0, vp.y - 110.0))
	_ok(is_equal_approx(base, esperada) and base > 50.0 * 1.5 * 1.25, "a largura de base é a do protótipo, com o termo das linhas (%.2f m em %s)" % [base, vp])
	cam.definir_zoom(1.5)
	_ok(cam.largura_visivel() >= 50.0 * 1.5, "a 1,5× a Fixa vê o campo todo de lado a lado (%.2f m ≥ 75 m)" % cam.largura_visivel())
	_ok(is_equal_approx(cam.zoom_min, 0.45) and is_equal_approx(cam.zoom_max, base / 3.0), "limites: %.2f× a %.2f×" % [cam.zoom_min, cam.zoom_max])
	cam.definir_zoom(999.0)
	print("  MEDIDA zoom máximo %.2f×: largura visível no foco %.2f m (distância %.2f m)" % [cam.zoom, cam.largura_visivel(), cam._dist_alvo()])
	_ok(absf(cam.largura_visivel() - 3.0) < 0.05, "no zoom máximo vêem-se 3 m no foco (%.2f m)" % cam.largura_visivel())
	cam.definir_zoom(1.5)
	_ok(absf(cam.largura_visivel() - base / 1.5) < 0.05, "a 1,5× vê-se a largura de base a dividir por 1,5 (%.2f m)" % cam.largura_visivel())

	print("== 5. item 16: a 360° gira à volta da figura dela (o pivô anda com ela) ==")
	arena.hud._ao_camera(1)
	await _quadros(2)
	_ok(cam.modo == CameraMesa.Modo.LIVRE_360 and is_equal_approx(cam.zoom, 1.0), "a 360° nasce a 1× (o zoom da Fixa fica guardado à parte)")
	var no_dela: Node3D = arena._nos.get("j1")
	_ok(no_dela != null and _perto(cam._foco_alvo(), no_dela.global_position), "o alvo da 360° é a figura dela")
	_mover("j1", Vector2i(30, 12), Vector2i(31, 12))
	await create_timer(0.5).timeout
	_ok(_perto(cam._foco_alvo(), arena.pe_figura(Vector2i(31, 12))), "ela anda e o pivô vai com ela")
	_mover("m1", Vector2i(5, 45), Vector2i(5, 40))
	await _quadros(2)
	_ok(_perto(cam._foco_alvo(), arena.pe_figura(Vector2i(31, 12))), "o andar de outra figura não muda o pivô")
	var r0: float = cam.rumo
	cam._orbitar(Vector2(100.0, 0.0))
	_ok(not is_equal_approx(cam.rumo, r0), "o arrasto roda a 360°")

	print("== 6. item 14: a Dinâmica (só na 360°) vira o rumo para mostrar a acção de lado ==")
	cam._relogio += 5.0  # passou a imunidade do arrasto
	cam.rumo = 0.0
	# Uma acção que corre para longe da câmara (no sentido do olhar): pior ângulo possível — tem de virar.
	var de: Vector3 = arena.centro_casa(Vector2i(31, 20))
	var para: Vector3 = arena.centro_casa(Vector2i(31, 12))
	_ok(cam.dinamica_evento(de, para) and cam.dinamica_a_virar(), "uma acção de frente para o olhar faz virar (%s)" % cam.dinamica_motivo)
	for i in 120:
		cam._process(1.0 / 60.0)
	var v := Vector2(-sin(deg_to_rad(cam.rumo)), -cos(deg_to_rad(cam.rumo)))
	var u := Vector2(para.x - de.x, para.z - de.z).normalized()
	_ok(not cam.dinamica_a_virar() and absf(v.x * u.y - v.y * u.x) > 0.9, "no fim, a acção vê-se de lado (rumo %.1f°)" % cam.rumo)
	cam.rumo = 0.0
	cam.dinamica_evento(de, para)
	cam._process(0.1)
	cam._orbitar(Vector2(5.0, 0.0))
	_ok(not cam.dinamica_a_virar() and cam.dinamica_motivo == "cancelada-arrasto", "o arrasto manda: cancela a viragem a meio")
	_ok(not cam.dinamica_evento(de, para) and cam.dinamica_motivo == "parada-imunidade-arrasto", "e durante 1,5 s não volta a virar")
	cam._relogio += 5.0
	arena.hud._chk_dinamica.button_pressed = false
	_ok(not cam.dinamica and not cam.dinamica_evento(de, para), "Dinâmica desligada: não vira")
	arena.hud._chk_dinamica.button_pressed = true
	arena.hud._ao_camera(0)
	await _quadros(2)
	_ok(cam.modo == CameraMesa.Modo.FIXA and not cam.dinamica_evento(de, para) and cam.dinamica_motivo == "parada-modo", "na Fixa a Dinâmica não vira")
	_ok(is_equal_approx(cam.zoom, 1.5), "de volta à Fixa, o zoom dela (1,5×)")

	print("== 7. item 16: sem Panorama na jogadora ==")
	cam.definir_modo(CameraMesa.Modo.PANORAMA)
	_ok(cam.modo == CameraMesa.Modo.FIXA, "pedir o Panorama dá a Fixa")
	arena.queue_free()
	await _quadros(2)

	print("== 8. o ecrã do Mestre não muda: a câmara de sempre (sem as regras do protótipo) ==")
	var cm := CameraMesa.new()
	root.add_child(cm)
	await _quadros(1)
	_ok(not cm.regras_prototipo and is_equal_approx(cm.zoom_max, 3.0), "a câmara sem regras continua com zoom até 3× e o arrasto que desloca")
	var fc: Vector3 = cm.foco
	cm._deslocar(Vector2(80.0, 0.0))
	_ok(not _perto(cm.foco, fc), "o arrasto desloca o foco, como antes")
	cm.queue_free()
	await _quadros(2)

	print("")
	print("%d de %d verificações passaram." % [_total - _falhas, _total])
	quit(1 if _falhas > 0 else 0)
