extends SceneTree
## Plano 2, F3 (núcleo decidido): o que a jogadora vê de novo — o dano por tipo, a fórmula do dado e o contador de
## Vantagem/Desvantagem (DESENHO-CONTADOR-VD-v2.md). O HUD a sério, com o Estado e a Rede a sério, sem servidor: as
## mensagens têm a forma do servidor (sala.js partesDoDano / formulaDoAtaque / contador-vd.js).
##
##   godot --headless --path cliente -s res://testes/plano2_f3.gd
##
## Código de saída 0 se tudo passa, 1 se algo falha. Linha final «N de N verificações passaram.»

const FormulaDado := preload("res://hud/formula_dado.gd")
const ContadorVD := preload("res://hud/contador_vd.gd")
const Apresentacao := preload("res://dados/apresentacao.gd")

var _rede: Node
var _estado: Node
var _total := 0
var _falhas := 0
var _seq := 1


func _init() -> void:
	process_frame.connect(_correr, CONNECT_ONE_SHOT)


func _ok(cond: bool, nome: String) -> void:
	_total += 1
	if cond:
		print("  ok    ", nome)
	else:
		_falhas += 1
		printerr("  FALHA ", nome)


func _quadros(n: int) -> void:
	for i in n:
		await process_frame


func _vd(estado: String, numero: int, fontes: Array, vant := 0, desv := 0, anula := 0) -> Dictionary:
	var liquido := numero if estado == "vantagem" else -numero if estado == "desvantagem" else 0
	return {"estado": estado, "numero": numero, "liquido": liquido, "vantagem": vant, "desvantagem": desv, "anula": anula, "fontes": fontes}


func _evento(tipo: String, dados: Dictionary) -> void:
	_seq += 1
	_estado.receber_evento({"v": 2, "type": "ROOM_EVENT", "roomId": "sala-teste", "seq": _seq, "revision": 5, "ts": 0, "tipo": tipo, "dados": dados})


func _correr() -> void:
	print("== a fórmula do dado: o texto só com os números do motor ==")
	var vlab := {"expressao": "1d20+4", "conjuntos": [[12], [5]], "bonus": 4, "ajusteVD": -2, "niveisVD": -1, "resultados": [14, 7], "total": 7}
	var t := FormulaDado.texto(vlab)
	_ok(t == "1d20+4 com Desvantagem 1: [12] +4 -2 = 14 | [5] +4 -2 = 7. Total 7.", "Desvantagem 1: os dois conjuntos, bónus, ajuste, resultados e o total («%s»)" % t)
	var um := FormulaDado.texto({"expressao": "1d20+4", "conjuntos": [[12]], "bonus": 4, "ajusteVD": 0, "niveisVD": 0, "resultados": [16], "total": 16})
	_ok(um == "1d20+4: [12] +4. Total 16.", "um conjunto («%s»)" % um)
	var falso := FormulaDado.texto({"expressao": "1d20+4", "conjuntos": [[9]], "bonus": null, "ajusteVD": null, "niveisVD": null, "resultados": null, "total": 14})
	_ok(falso == "1d20+4: [9]. Total 14.", "motor sem bónus: só faces e total, sem conta inventada («%s»)" % falso)
	_ok(FormulaDado.texto({"expressao": "1d20", "conjuntos": [["x"]], "total": 3}) == "" and FormulaDado.texto(null) == "", "forma estranha: nada (fica o «Total N» de antes)")

	print("== a caixa V/D sozinha ==")
	var cx := ContadorVD.new()
	root.add_child(cx)
	cx.ajustar(16)
	cx.mostrar({}, "repouso")
	_ok(cx.estado_mostrado() == "neutro" and cx.numero_mostrado() == 0 and cx.cor_do_estado() == Apresentacao.COR_VD_NEUTRO, "sem dados: NEUTRO 0, pergaminho sem cor (§1.2)")
	cx.mostrar(_vd("desvantagem", 2, [{"fonte": "caida", "lado": "desvantagem", "niveis": 1}, {"fonte": "fraca", "lado": "desvantagem", "niveis": 1}], 0, 2), "repouso")
	_ok(cx._palavra.text == "DESVANTAGEM" and cx._numero.text == "2" and cx.cor_do_estado() == Color("FF5347"), "DESVANTAGEM 2 em vermelho #FF5347, sem sinal")
	var linhas := cx.linhas_painel()
	_ok(linhas.has("— caída · Desvantagem 1") and linhas.has("— fraca · Desvantagem 1") and linhas.has("— Fica: Desvantagem 2"), "o painel: as fontes uma a uma e o «Fica» %s" % [linhas])
	_ok(linhas.back().begins_with("O flanco"), "em repouso, a linha honesta do fim (§5.2)")
	cx.mostrar(_vd("desvantagem", 4, [{"fonte": "caida", "lado": "desvantagem", "niveis": 6}, {"fonte": "elevado", "lado": "vantagem", "niveis": 2}], 2, 6, 2), "declaracao")
	linhas = cx.linhas_painel()
	_ok(linhas.has("— a Vantagem 2 anula 2 da Desvantagem 6") and linhas.has("— Fica: Desvantagem 4") and not linhas.back().begins_with("O flanco"),
		"declaração: a anulação visível e sem a linha do repouso %s" % [linhas])
	cx.mostrar(_vd("desvantagem", 9, [{"fonte": "caida", "lado": "desvantagem", "niveis": 9}], 0, 9), "declaracao")
	_ok(cx._numero.text == "9", "P-VD-1 (usam-se todas): a caixa mostra 9, não pára no 4")
	cx.mostrar(_vd("vantagem", 1, [{"fonte": "elevado", "lado": "vantagem", "niveis": 1}], 1, 0), "declaracao")
	_ok(cx._palavra.text == "VANTAGEM" and cx.cor_do_estado() == Color("46C96A") and cx.linhas_painel().has("— você está por cima dele · Vantagem 1"),
		"VANTAGEM 1 em verde #46C96A; o terreno elevado com palavras do mundo (P-VD-2/3/4)")
	cx.definir_sobre(true)
	_ok(cx.painel_aberto(), "o rato por cima abre o painel")
	cx.mostrar(_vd("neutro", 0, []), "repouso")
	_ok(not cx.painel_aberto(), "mudar de modo com o painel aberto fecha-o (§5.1)")
	cx.alternar_toque()
	_ok(cx.painel_aberto(), "um toque abre")
	cx.alternar_toque()
	_ok(not cx.painel_aberto(), "outro toque fecha")
	cx.queue_free()

	print("== o HUD: os números por tipo, a fórmula, a caixa ==")
	_rede = root.get_node("Rede")
	_estado = root.get_node("Estado")
	_rede.persistir = false
	_rede.papel = "jogadora"
	_rede.estado_ligacao = _rede.Ligacao.NA_MESA
	_estado.aplicar_snapshot({
		"v": 2, "type": "ROOM_SNAPSHOT", "roomId": "sala-teste", "seq": 1, "revision": 5, "fase": "combate",
		"mapa": {"largura": 20, "altura": 20}, "iniciativa": ["fA", "fB"], "vezId": "fA", "rodada": 1, "ambiente": {},
		"figuras": [
			{"id": "fA", "nomePublico": "Ong", "lado": "jogadora", "x": 2, "y": 2},
			{"id": "fB", "nomePublico": "Lobo", "lado": "criatura", "x": 3, "y": 2},
		],
		"propria": {"figuraId": "fA", "vidaActual": 40, "vidaTotal": 50, "paLivre": 40, "paTotal": 40, "estadoMorte": null, "ficha": {}, "vd": _vd("neutro", 0, [])},
	})
	root.size = Vector2i(1920, 1080)  # sem ecrã a janela nasce pequena (ver medir_painel_config.gd)
	var hud = (load("res://hud/hud.tscn") as PackedScene).instantiate()
	root.add_child(hud)
	await _quadros(3)
	var c: Dictionary = hud.contador_mostrado()
	_ok(c.visivel and c.estado == "neutro" and c.numero == 0 and c.modo == "repouso", "em combate a caixa aparece: NEUTRO 0, repouso")
	var area: Vector2 = hud.get_node("Raiz/Seguro/Camadas").size
	_ok(c.rect.position.x < area.x * 0.25 and c.rect.end.y > area.y * 0.6, "no canto de baixo à esquerda, o canto dela (§2) %s" % [c.rect])

	# Um golpe que a deixa Fraca: o `estado` dela traz a caixa nova (evento, §4.3).
	_evento("estado", {"figuraId": "fA", "visivel": "de_pe", "vidaActual": 4, "vd": _vd("desvantagem", 1, [{"fonte": "fraca", "lado": "desvantagem", "niveis": 1}], 0, 1)})
	await _quadros(1)
	c = hud.contador_mostrado()
	_ok(c.estado == "desvantagem" and c.numero == 1, "o `estado` muda a caixa no mesmo instante: DESVANTAGEM 1")

	# Declaração: a arena marca o alvo com a vd da opção.
	hud.declarar_vd("fB", _vd("neutro", 0, [{"fonte": "fraca", "lado": "desvantagem", "niveis": 1}, {"fonte": "elevado", "lado": "vantagem", "niveis": 1}], 1, 1, 1))
	await _quadros(1)
	c = hud.contador_mostrado()
	_ok(c.modo == "declaracao" and c.estado == "neutro" and c.linhas_painel.has("— a Vantagem 1 anula 1 da Desvantagem 1"), "alvo marcado: a caixa da declaração (3+3 → NEUTRO; aqui 1+1)")
	hud.declarar_vd("", {})
	await _quadros(1)
	_ok(hud.contador_mostrado().modo == "repouso" and hud.contador_mostrado().estado == "desvantagem", "sem alvo: volta ao repouso")

	# O interruptor da ⚙ (§8).
	hud._chk_contador.button_pressed = false
	await _quadros(1)
	_ok(not hud.contador_mostrado().visivel, "Desligado esconde a caixa")
	hud._chk_contador.button_pressed = true
	await _quadros(1)
	_ok(hud.contador_mostrado().visivel and hud.contador_mostrado().estado == "desvantagem", "Ligado repõe a caixa no mesmo estado")

	# O painel abre por cima da caixa e não passa da linha do meio (§5.1, EM-VD-12).
	await create_timer(0.4).timeout  # o realce de ~250 ms (§1.5) assentou: a caixa no tamanho dela
	hud.contador().definir_sobre(true)
	await _quadros(2)
	c = hud.contador_mostrado()
	var ecra: Vector2 = hud.get_viewport().get_visible_rect().size
	_ok(c.painel and c.rect_painel.end.y <= c.rect.position.y - 7.0 and c.rect_painel.position.y >= ecra.y * 0.5 - 0.5 and c.rect_painel.size.x <= ContadorVD.LARGURA_PAINEL_EM_LETRAS * hud.contador().fonte_painel() + 0.5,
		"o painel: em cima da caixa (8 px), abaixo da linha do meio, ≤ 20 letras de largura %s / caixa %s" % [c.rect_painel, c.rect])
	hud.fechar_gaveta()
	_ok(not hud.contador_mostrado().painel, "ela agiu: o painel fecha (§5.1)")

	# Ecrã baixo de telemóvel (844×390, o das provas do Mestre; a V1.0 do telemóvel dele [FALTA]): a caixa não tapa a barra.
	for tam in [Vector2i(844, 390), Vector2i(390, 844), Vector2i(1920, 1080)]:
		root.size = tam
		await _quadros(4)
		await create_timer(0.4).timeout  # o realce de ~250 ms (§1.5) já assentou
		await _quadros(2)
		c = hud.contador_mostrado()
		var barra: Rect2 = hud._barra.get_global_rect()
		var camadas: Rect2 = hud.get_node("Raiz/Seguro/Camadas").get_global_rect()
		_ok(c.visivel and not c.rect.intersects(barra) and camadas.grow(0.5).encloses(c.rect),
			"%s: a caixa %s dentro do ecrã %s e fora da barra %s" % [tam, c.rect, camadas, barra])
		_ok(c.rect.size.y >= 44.0 / hud._escala - 0.5 and c.rect.size.x >= 44.0 / hud._escala - 0.5, "%s: alvo de toque ≥ 44 px reais" % [tam])

	# A fórmula do ataque DELA no Aviso, e o «Total N» de antes sem fórmula.
	_evento("ataque", {"atacanteId": "fA", "alvoId": "fB", "arma": "chicote-teste", "resultado": "erro", "ataqueDeOportunidade": false,
		"total": 7, "faces": [5], "expressao": "1d20+4", "formula": vlab})
	await _quadros(1)
	_ok(hud._aviso.visible and hud._aviso.text == "Errou. " + t, "o Aviso: «Errou.» + a fórmula do motor («%s»)" % hud._aviso.text)
	_ok(hud._aviso_restante > 5.0, "a frase com a fórmula fica %.1f s (≥ 6 s ao nascer)" % hud._aviso_restante)
	_evento("ataque", {"atacanteId": "fA", "alvoId": "fB", "arma": "chicote-teste", "resultado": "acerto", "ataqueDeOportunidade": false, "total": 16})
	await _quadros(1)
	_ok(hud._aviso.text == "Acertou! Total 16.", "sem `formula` (servidor antigo): fica «Total N.»")
	_evento("ataque", {"atacanteId": "fB", "alvoId": "fA", "arma": "mordida", "resultado": "acerto", "ataqueDeOportunidade": false})
	await _quadros(1)
	_ok(hud._aviso.text == "Acertou! Total 16.", "o ataque do lobo a ela não mostra fórmula nenhuma (o bruto do monstro é do Mestre)")

	# O dano por tipo: dois números lado a lado, cada um com a cor do seu tipo.
	var antes: int = hud._numeros.get_child_count()
	_evento("dano", {"alvoId": "fB", "autorId": "fA", "valor": 9, "tipos": ["cortante", "fogo"], "partes": [{"tipo": "cortante", "valor": 6}, {"tipo": "fogo", "valor": 3}]})
	await _quadros(1)
	var novos: Array = hud._numeros.get_children().slice(antes)
	_ok(novos.size() == 2, "um número por tipo (2)")
	if novos.size() == 2:
		var a: Label = novos[0]
		var b: Label = novos[1]
		_ok(a.text == "6" and b.text == "3", "os valores das partes (6 e 3), não o total")
		_ok(a.label_settings.font_color == Apresentacao.CORES_DANO["cortante"] and b.label_settings.font_color == Apresentacao.CORES_DANO["fogo"], "cada um com a cor do seu tipo")
		_ok(not Rect2(a.position, a.size).intersects(Rect2(b.position, b.size)), "lado a lado, sem se taparem")

	print("")
	print("%d de %d verificações passaram." % [_total - _falhas, _total])
	quit(0 if _falhas == 0 else 1)
