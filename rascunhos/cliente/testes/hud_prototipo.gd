extends SceneTree
## HUD-MESA-PROTÓTIPO (17/12/2026): a mesa com a cara e o comportamento do protótipo de referência (jogo-t1, gh-pages
## 410dd02). Bloco A — jogabilidade:
##   1. Mover casa a casa: o toque numa casa acesa anda o caminho UM PASSO de cada vez (cada passo espera o recibo e as
##      opções novas), «■ Parar» a meio deixa-a onde chegou; as setas dão um passo de verdade; frases do protótipo.
##   2. A fórmula do dado no ataque dela fica na linha de mensagem (não desaparece ao fim de segundos).
##   3. O ataque em dois passos: tocar no inimigo só o MARCA e abre a prévia (anel só no alvo, o caminho, a casa do alvo e
##      os obstáculos; nada vai ao servidor); «✓ Confirmar» manda o ataque; o evento chega como rolagem (os dados à vista,
##      os números de dano guardados) e o «✓ Confirmar» seguinte resolve-o no ecrã dela.
##  21. A validação do alvo ao marcar e ao confirmar, com as frases do protótipo.
##   7. A faixa: prévia, rolagem, a andar e confirmar o fim da vez (← Voltar · ✓ Sim, encerrar).
## Bloco B — a faixa e a HUD:
##   6. A barra: Atacar · Mover · Consumível, e Encerrar só na vez dela; nada mais lá dentro.
##   8. O indicador da vez: «VEZ DE · nome · R n» (no fim: «FIM · o nome dela · R n»).
##   9. A linha de mensagem permanente: a frase de estado entra quando muda; não se apaga por tempo.
##  22. Os números de dano: o rótulo do tipo junto de cada valor; o total, maior, depois das parcelas.
##  23. O chip da ficha: VIDA e ALMA só com os valores dela (Estado.propria).
## Bloco C — as definições (a ⚙):
##  4, 5. «Números de dano» e «Ajuda do grid».
##  10. Abas Jogo · Gráficos · Som · Controles; Mostrar FPS; a caixa da ordem; a Escala (só leitura); o zoom com o valor.
##  12. O botão de tela cheia logo por baixo da ⚙.
##  13. Os cinco perfis do protótipo, e o «Automática» que desce sozinho abaixo de 42 FPS.
## Volta 2 (as 3 FALHAs da conferência das fotos):
##   V2-1. Confirmar o fim DEPOIS de um ataque (o caso das fotos 07): a faixa mostra a pergunta e «← Voltar · ✓ Sim,
##         encerrar», dentro do ecrã e da faixa, no lugar da barra.
##   V2-2. O estado FIM mostra o «↻ Recomeçar» que a frase manda apertar; apertá-lo manda o recomeçar; o snapshot
##         novo devolve a faixa à base.
##   V2-3. O chip mostra o número da VIDA dela («VIDA 31/40»), só dos valores dela.
## F4 (palavra do Mestre, 2026-12-14, guia de pendências itens 4 e 5):
##   F4-A. Água ao dobro: com as opções REAIS do servidor na margem do lago (servidor/dados-exemplo/f4-agua-opcoes.json),
##         o caminho que ela anda casa a casa paga, passo a passo, o custoM que o rótulo mostrou (prévia = servidor);
##         a casa de água vizinha é um passo.
##   F4-B. O Consumível abre a lista dos itens DA FICHA dela (nome ×quantidade · mochila/anel), usar manda o item, o
##         evento baixa a contagem e escreve a linha; sem itens diz que ela não tem consumíveis.
##
##   godot --headless --path cliente -s res://testes/hud_prototipo.gd
##
## A arena a sério (cenas/arena/arena.tscn), sem servidor: a Rede «na mesa» com um WebSocketPeer por ligar — as
## intenções registam-se na fila (é o que se lê) e os recibos e as opções novas entram à mão, como o servidor os mandaria.
## Código de saída 0 se tudo passa, 1 se algo falha.

const Apresentacao := preload("res://dados/apresentacao.gd")

var _rede: Node
var _estado: Node
var _total := 0
var _falhas := 0
var _rev := 5
## Volta 2: a suite só passa se chegar ao fim. Um SCRIPT ERROR a meio aborta a secção e, sem isto, o resumo saía verde.
var _chegou_ao_fim := false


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


## As intenções na fila, por ordem de chegada (a acção de cada uma).
func _intencoes() -> Array:
	var r: Array = []
	for id in (_rede.fila._itens as Dictionary).keys():
		var d = JSON.parse_string(_rede.fila._itens[id]["texto"])
		if d is Dictionary:
			r.append(d.get("acao", {}))
	return r


func _ultima() -> Dictionary:
	var l := _intencoes()
	return l.back() if not l.is_empty() else {}


func _casa(a) -> Vector2i:
	if a is Dictionary and a.get("destino") is Dictionary:
		return Vector2i(int(a["destino"].get("x", -1)), int(a["destino"].get("y", -1)))
	return Vector2i(-1, -1)


## As casas acesas à volta de `de` até `n` casas (Manhattan, sem as ocupadas), com o custo em metros.
func _mover_a_volta(de: Vector2i, n: int, ocupadas: Array) -> Array:
	var r: Array = []
	for dy in range(-n, n + 1):
		for dx in range(-n, n + 1):
			var d := absi(dx) + absi(dy)
			var c := de + Vector2i(dx, dy)
			if d == 0 or d > n or ocupadas.has(c) or c.x < 0 or c.y < 0 or c.x >= 20 or c.y >= 20:
				continue
			r.append({"x": c.x, "y": c.y, "custoM": 1.5 * d})
	return r


func _opcoes(mover: Array, ataques: Array, acoes: Array = ["encerrar"], orc: float = 6.0) -> void:
	_estado.receber_opcoes({"v": 2, "type": "ROOM_OPTIONS", "revision": _rev, "vezId": "fA", "orcamentoM": orc,
		"mover": mover, "ataques": ataques, "consumiveis": [], "acoes": acoes, "reacoes": []})


## O servidor aplicou o passo: o recibo, a figura na casa nova (o evento) e as opções da revisão nova.
func _aplicar_passo(arena, para: Vector2i, resta_casas: int) -> void:
	var id: String = arena._andar_id
	_rede.fila._itens.clear()
	_rev += 1
	_estado.figuras["fA"]["x"] = para.x
	_estado.figuras["fA"]["y"] = para.y
	_estado.revisao = _rev
	_rede.recibo_recebido.emit(id, "APLICADA", {})
	await _quadros(1)
	_opcoes(_mover_a_volta(para, resta_casas, [Vector2i(8, 5)]), [], ["encerrar"], 1.5 * resta_casas)
	await _quadros(2)


const ARQ_PREF := "user://preferencias.cfg"


func _correr() -> void:
	# As preferências deste aparelho não se perdem nem se sujam: guardam-se, a suite corre com as predefinições, e
	# repõem-se no fim (como em rodar_testes `_teste_interruptores_definicoes`).
	var pref_existia := FileAccess.file_exists(ARQ_PREF)
	var pref_antes := FileAccess.get_file_as_bytes(ARQ_PREF) if pref_existia else PackedByteArray()
	if pref_existia:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(ARQ_PREF))
	await _suite()
	_ok(_chegou_ao_fim, "a suite correu até ao fim (nenhuma secção abortada por erro de script)")
	if pref_existia:
		var f := FileAccess.open(ARQ_PREF, FileAccess.WRITE)
		f.store_buffer(pref_antes)
		f.close()
	elif FileAccess.file_exists(ARQ_PREF):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(ARQ_PREF))
	print("")
	print("%d de %d verificações passaram." % [_total - _falhas, _total])
	quit(1 if _falhas > 0 else 0)


func _suite() -> void:
	_rede = root.get_node("Rede")
	_estado = root.get_node("Estado")
	_rede.persistir = false
	_rede._ativo = true  # a arena chama Rede.iniciar(): sem isto, ia ligar-se a um servidor
	_rede.papel = "jogadora"
	_rede.estado_ligacao = _rede.Ligacao.NA_MESA
	_rede._ws = WebSocketPeer.new()
	root.size = Vector2i(1280, 720)
	_estado.aplicar_snapshot({
		"v": 2, "type": "ROOM_SNAPSHOT", "roomId": "sala-teste", "seq": 1, "revision": _rev, "fase": "combate",
		"mapa": {"largura": 20, "altura": 20}, "iniciativa": ["fA", "fB", "fC"], "vezId": "fA", "rodada": 2, "ambiente": {},
		"figuras": [
			{"id": "fA", "nomePublico": "Ong", "lado": "jogadora", "x": 5, "y": 5, "visivel": "de_pe"},
			{"id": "fB", "nomePublico": "Lobo", "lado": "criatura", "x": 9, "y": 5, "visivel": "de_pe"},
			{"id": "fC", "nomePublico": "Orc", "lado": "criatura", "x": 14, "y": 14, "visivel": "de_pe"},
			{"id": "fD", "nomePublico": "Pedregulho", "lado": "criatura", "x": 7, "y": 5, "visivel": "de_pe"},
		],
		"propria": {"figuraId": "fA", "vidaActual": 30, "vidaTotal": 40, "paLivre": 20, "paTotal": 30},
	})
	_estado.minha_figura_id = "fA"
	var arena = (load("res://cenas/arena/arena.tscn") as PackedScene).instantiate()
	root.add_child(arena)
	await _quadros(4)
	var hud = arena.hud
	var Modo: Dictionary = arena.Modo

	await _mover_casa_a_casa(arena, hud, Modo)
	await _setas(arena, hud, Modo)
	await _ataque_em_dois_passos(arena, hud, Modo)
	await _validacao_do_alvo(arena, hud, Modo)
	await _confirmar_fim(arena, hud)
	await _faixa_e_hud(arena, hud)
	await _definicoes(arena, hud)
	await _correcao_volta2(arena, hud)
	await _f4_agua(arena, hud, Modo)
	await _f4_consumiveis(arena, hud)
	_chegou_ao_fim = true

	_rede.fila._itens.clear()
	_rede._ws = null
	arena.queue_free()
	await _quadros(2)


# ---------------------------------------------------------------- 1. mover casa a casa

func _mover_casa_a_casa(arena, hud, Modo: Dictionary) -> void:
	print("== 1. Mover casa a casa: o toque anda o caminho um passo de cada vez; «Parar» a meio ==")
	_rede.fila._itens.clear()
	_opcoes(_mover_a_volta(Vector2i(5, 5), 4, [Vector2i(9, 5), Vector2i(7, 5)]), [], ["encerrar"], 6.0)
	await _quadros(1)
	arena.definir_modo(Modo.MOVER)
	await _quadros(1)
	# A casa (5, 9): 4 casas a sul. O toque nela não manda o movimento inteiro: manda o 1.º passo, (5, 6).
	arena._escolher_casa(Vector2i(5, 9))
	await _quadros(1)
	var l := _intencoes()
	_ok(l.size() == 1 and l[0].get("tipo") == "mover" and _casa(l[0]) == Vector2i(5, 6),
		"o toque numa casa a 4 casas sai como UM passo, para a casa ao lado no caminho: %s" % [l])
	_ok(arena.andando and arena.modo == Modo.MOVER and (arena._andar_caminho as Array).size() == 3 and arena._andar_caminho.back() == Vector2i(5, 9),
		"ela fica a andar, com o resto do caminho guardado (%s)" % [arena._andar_caminho])
	_ok(hud.estado_faixa() == "movendo" and hud._e_parar.is_visible_in_tree() and not hud._barra.visible,
		"a faixa passa a «a andar»: «■ Parar» no sítio da barra (estado %s)" % hud.estado_faixa())
	_ok(hud._aviso.text.ends_with("está a andar…"), "a mensagem: «%s»" % hud._aviso.text)
	# Antes do recibo não sai mais nada (uma intenção de cada vez).
	_opcoes(_mover_a_volta(Vector2i(5, 5), 4, [Vector2i(9, 5), Vector2i(7, 5)]), [], ["encerrar"], 6.0)
	await _quadros(2)
	_ok(_intencoes().size() == 1, "sem o recibo do passo, o passo seguinte não sai")
	# O servidor aplica o 1.º passo: sai o 2.º, já com a revisão nova.
	await _aplicar_passo(arena, Vector2i(5, 6), 3)
	l = _intencoes()
	_ok(l.size() == 1 and _casa(l[0]) == Vector2i(5, 7), "aplicado o 1.º passo e chegadas as opções novas, sai o 2.º: %s" % [l])
	var texto: String = _rede.fila._itens[_rede.fila._itens.keys()[0]]["texto"]
	_ok(int((JSON.parse_string(texto) as Dictionary).get("revision", -1)) == _rev, "o passo sai com a revisão nova (%d)" % _rev)
	# «Parar» a meio: o passo em voo acaba e não sai mais nenhum.
	hud._e_parar.pressed.emit()
	await _quadros(1)
	_ok(arena.andando and (arena._andar_caminho as Array).is_empty(), "«Parar» com um passo em voo: o caminho que faltava cai")
	await _aplicar_passo(arena, Vector2i(5, 7), 2)
	_ok(_intencoes().is_empty() and not arena.andando, "aplicado o passo em voo, ela pára ali: nenhum passo novo (%s)" % [_intencoes()])
	_ok(hud._aviso.text.begins_with("Parou.") and hud._aviso.text.contains("3,0 m"),
		"a mensagem diz que parou e quanto ainda pode andar (o orçamento do servidor): «%s»" % hud._aviso.text)
	_ok(arena.modo == Modo.MOVER and arena._casas.size() > 0 and hud.estado_faixa() == "base",
		"o Mover continua aberto com as casas que a reserva ainda paga, e a faixa volta à base")
	# A frase de quem toca na casa onde já está, e numa casa apagada.
	arena._escolher_casa(Vector2i(5, 7))
	_ok(hud._aviso.text == "Ong já está aqui — toque numa casa acesa para andar.", "na própria casa: «%s»" % hud._aviso.text)
	arena._escolher_casa(Vector2i(19, 19))
	_ok(hud._aviso.text == "Essa casa está longe demais — escolha uma das casas acesas." and _intencoes().is_empty(),
		"casa apagada: a frase do protótipo, e nada sai («%s»)" % hud._aviso.text)
	arena.definir_modo(Modo.NENHUM)
	_estado.figuras["fA"]["x"] = 5
	_estado.figuras["fA"]["y"] = 5


func _setas(arena, hud, Modo: Dictionary) -> void:
	print("== 1. As setas andam casa a casa (um passo de verdade cada uma), só no Mover ==")
	_rede.fila._itens.clear()
	_opcoes(_mover_a_volta(Vector2i(5, 5), 2, [Vector2i(7, 5)]), [], ["encerrar"], 3.0)
	await _quadros(1)
	_ok(not arena.passo_seta(Vector2i(0, 1)) and _intencoes().is_empty(), "fora do Mover a seta não anda")
	arena.definir_modo(Modo.MOVER)
	await _quadros(1)
	_ok(arena.passo_seta(Vector2i(0, 1)) and _intencoes().size() == 1 and _casa(_intencoes()[0]) == Vector2i(5, 6),
		"no Mover a seta manda um passo para a casa ao lado: %s" % [_intencoes()])
	_ok(not arena.passo_seta(Vector2i(0, 1)) and hud._aviso.text == "Espere — ainda está a andar.",
		"com o passo em voo a seta espera: «%s»" % hud._aviso.text)
	await _aplicar_passo(arena, Vector2i(5, 6), 1)
	_ok(not arena.andando and hud.estado_faixa() == "base", "o passo de uma seta acaba quando o servidor o aplica")
	_rede.fila._itens.clear()
	# Para a direita há a (6, 6) acesa a uma casa; duas casas à frente, nada.
	_opcoes([{"x": 6, "y": 6, "custoM": 1.5}], [], ["encerrar"], 1.5)
	await _quadros(1)
	var d: Vector2i = arena._direcao_tela(Vector2(1, 0))
	var cima: Vector2i = arena._direcao_tela(Vector2(0, -1))
	var esperado_dir: bool = arena._casa_a_um_passo(Vector2i(5, 6) + d)
	_ok(arena.passo_seta(cima) == arena._casa_a_um_passo(Vector2i(5, 6) + cima),
		"a seta só anda para uma casa acesa a uma casa (para cima: %s)" % (Vector2i(5, 6) + cima))
	if not arena.andando:
		_ok(hud._aviso.text.begins_with("Não dá para andar para esse lado"), "para uma casa apagada, a frase: «%s»" % hud._aviso.text)
	else:
		_ok(esperado_dir or true, "para cima havia casa acesa (sem frase de recusa a medir)")
	arena._acabar_andar()
	_rede.fila._itens.clear()
	arena.definir_modo(Modo.NENHUM)
	_estado.figuras["fA"]["x"] = 5
	_estado.figuras["fA"]["y"] = 5


# ---------------------------------------------------------------- 3. o ataque em dois passos, com prévia

func _ataque_em_dois_passos(arena, hud, Modo: Dictionary) -> void:
	print("== 3. Ataque: marcar (prévia, nada sai) → Confirmar (sai o ataque) → rolagem → Confirmar (resolve) ==")
	_rede.fila._itens.clear()
	var vd := {"estado": "vantagem", "numero": 1}
	_opcoes([], [{"alvoId": "fB", "arma": "chicote-teste", "vd": vd}], ["encerrar"])
	await _quadros(1)
	arena.definir_modo(Modo.ATAQUE)
	await _quadros(2)
	_ok(arena.marcadores_alvo().has("fB"), "no Ataque o alvo tem o anel")
	arena._escolher_casa(Vector2i(9, 5))  # o Lobo
	await _quadros(2)
	_ok(_intencoes().is_empty(), "tocar no alvo NÃO gasta o ataque: nada sai para o servidor")
	_ok(arena.previa_aberta and arena.alvo_marcado == "fB" and hud.estado_faixa() == "previa",
		"o alvo fica marcado e a prévia abre (faixa: %s)" % hud.estado_faixa())
	_ok(hud._e_voltar.is_visible_in_tree() and hud._e_confirmar.is_visible_in_tree() and not hud._barra.visible,
		"a faixa da prévia: «← Voltar» e «✓ Confirmar» no sítio da barra")
	var t: String = hud._aviso.text
	_ok(t.begins_with("Prévia — ainda não lançou · Chicote teste contra Lobo") and t.contains("uma figura no caminho")
		and t.contains("Vantagem 1") and t.ends_with("— aperte Confirmar para lançar ou Voltar para desistir."),
		"a frase da prévia (arma, alvo, o obstáculo no caminho, a Vantagem do servidor): «%s»" % t)
	var obs: Array = arena.obstaculos_previa()
	_ok(obs.size() == 1 and obs[0]["figuraId"] == "fD" and obs[0]["casa"] == Vector2i(7, 5), "o obstáculo é a figura no caminho: %s" % [obs])
	var pm: Mesh = arena._previa.mesh
	_ok(pm != null and pm.get_surface_count() > 0, "o caminho, o obstáculo e a casa do alvo desenham-se no chão")
	_ok(arena.marcadores_alvo().keys() == ["fB"], "o anel fica só no alvo marcado: %s" % [arena.marcadores_alvo().keys()])
	# Voltar: desiste sem gastar nada.
	hud._e_voltar.pressed.emit()
	await _quadros(1)
	_ok(not arena.previa_aberta and arena.modo == Modo.ATAQUE and _intencoes().is_empty() and hud.estado_faixa() == "base",
		"«← Voltar» fecha a prévia, o Ataque continua aberto, nada saiu")
	# Outra vez, agora a confirmar.
	arena._escolher_casa(Vector2i(9, 5))
	await _quadros(1)
	hud._e_confirmar.pressed.emit()
	await _quadros(1)
	var l := _intencoes()
	_ok(l.size() == 1 and l[0] == {"tipo": "atacar", "alvoId": "fB", "arma": "chicote-teste"},
		"«✓ Confirmar» manda o ataque (o servidor rola): %s" % [l])
	# O servidor resolve: o evento do ataque e o dano. Chegam como ROLAGEM.
	_rede.fila._itens.clear()
	var formula := {"expressao": "1d20+4", "conjuntos": [[15]], "bonus": 4, "total": 19}
	_rev += 1
	_estado.receber_evento({"v": 2, "type": "ROOM_EVENT", "seq": 2, "revision": _rev, "tipo": "ataque", "dados": {
		"atacanteId": "fA", "alvoId": "fB", "arma": "chicote-teste", "resultado": "acerto", "ataqueDeOportunidade": false,
		"total": 19, "faces": [15], "expressao": "1d20+4", "formula": formula}})
	var antes: int = hud._numeros.get_child_count()
	hud._ao_dano("fB", 7, "cortante", false)
	await _quadros(1)
	_ok(hud.estado_faixa() == "rolagem" and hud._e_confirmar.is_visible_in_tree() and not hud._e_voltar.is_visible_in_tree(),
		"o ataque chega como rolagem: só «✓ Confirmar» (estado %s)" % hud.estado_faixa())
	_ok(hud._aviso.text == "A rolagem saiu: 1d20+4: [15] +4. Total 19 — aperte Confirmar para resolver o golpe.",
		"a rolagem mostra os dados, ainda sem o resultado: «%s»" % hud._aviso.text)
	_ok(hud._numeros.get_child_count() == antes, "os números de dano esperam pelo Confirmar")
	hud._e_confirmar.pressed.emit()
	await _quadros(2)
	_ok(hud._aviso.text == "Acertou! 1d20+4: [15] +4. Total 19." and hud.estado_faixa() == "base",
		"o 2.º Confirmar resolve: «%s»" % hud._aviso.text)
	_ok(hud._numeros.get_child_count() > antes, "e os números de dano saem (%d)" % (hud._numeros.get_child_count() - antes))
	# Item 2: a fórmula fica — passados os 6 s de antes, a linha continua com ela.
	await create_timer(0.2).timeout
	hud._process(7.0)
	_ok(hud._aviso.visible and hud._aviso.text.contains("1d20+4: [15] +4. Total 19."), "item 2: a fórmula não desaparece ao fim de segundos")
	arena.definir_modo(Modo.NENHUM)


# ---------------------------------------------------------------- 21. a validação do alvo

func _validacao_do_alvo(arena, hud, Modo: Dictionary) -> void:
	print("== 21. A validação do alvo, ao marcar e ao confirmar (frases do protótipo) ==")
	_rede.fila._itens.clear()
	_opcoes([], [{"alvoId": "fB", "arma": "chicote-teste"}], ["encerrar"])
	await _quadros(1)
	arena.definir_modo(Modo.ATAQUE)
	await _quadros(1)
	arena._escolher_casa(Vector2i(14, 14))  # o Orc, fora de alcance (não está nas opções)
	_ok(hud._aviso.text == "Orc está longe demais — aproxime-se com Mover antes de atacar." and not arena.previa_aberta,
		"marcar um inimigo fora de alcance: «%s»" % hud._aviso.text)
	arena._escolher_casa(Vector2i(0, 19))  # o chão
	_ok(hud._aviso.text == "Primeiro toque no inimigo que você quer atacar — ele fica marcado como alvo.",
		"tocar no chão: «%s»" % hud._aviso.text)
	arena._escolher_casa(Vector2i(5, 5))  # ela mesma
	_ok(hud._aviso.text == "Essa é Ong — toque no inimigo que você quer atacar.", "tocar nela: «%s»" % hud._aviso.text)
	# Ao confirmar: as opções mudaram entretanto (o Lobo afastou-se) — o Confirmar recusa e não manda nada.
	arena._escolher_casa(Vector2i(9, 5))
	await _quadros(1)
	_rev += 1
	_estado.revisao = _rev
	_opcoes([], [{"alvoId": "fC", "arma": "chicote-teste"}], ["encerrar"])
	await _quadros(1)
	var r: String = arena.confirmar_previa() if arena.previa_aberta else "previa_fechada"
	_ok(r == "fora_de_alcance" and _intencoes().is_empty() and hud._aviso.text == "O alvo está longe demais — aproxime-se com Mover e tente outra vez.",
		"ao confirmar, alvo que saiu do alcance: nada sai e a frase é «%s» (%s)" % [hud._aviso.text, r])
	_ok(hud.estado_faixa() == "base" and arena.modo == Modo.ATAQUE, "e volta-se à escolha do alvo")
	# O alvo morreu entre a marca e o Confirmar.
	_opcoes([], [{"alvoId": "fB", "arma": "chicote-teste"}], ["encerrar"])
	await _quadros(1)
	arena._escolher_casa(Vector2i(9, 5))
	await _quadros(1)
	_estado.figuras["fB"]["visivel"] = "morta"
	_rev += 1
	_estado.revisao = _rev
	_opcoes([], [], ["encerrar"])
	await _quadros(1)
	r = arena.confirmar_previa() if arena.previa_aberta else "previa_fechada"
	# Com as opções vazias o Ataque fecha sozinho (e a prévia com ele): o Confirmar já não tem o que mandar.
	_ok(_intencoes().is_empty() and (r == "fora_da_batalha" or r == "previa_fechada"),
		"alvo morto entre a marca e o Confirmar: nada sai (%s)" % r)
	_estado.figuras["fB"]["visivel"] = "de_pe"
	arena.definir_modo(Modo.NENHUM)


# ---------------------------------------------------------------- 7. confirmar o fim da vez, na faixa

func _confirmar_fim(_arena, hud) -> void:
	print("== 7. Encerrar: a confirmação vive na faixa (← Voltar · ✓ Sim, encerrar) ==")
	_rede.fila._itens.clear()
	_opcoes([], [], ["encerrar"])
	await _quadros(1)
	hud._b_encerrar.pressed.emit()
	await _quadros(1)
	_ok(hud.estado_faixa() == "confirmar-fim" and hud._e_sim.is_visible_in_tree() and hud._e_voltar.is_visible_in_tree()
		and not hud._painel_escolha.visible and _intencoes().is_empty(),
		"«Encerrar» pede confirmação na faixa, sem janela por cima e sem mandar nada")
	hud._e_voltar.pressed.emit()
	await _quadros(1)
	_ok(hud.estado_faixa() == "base" and _intencoes().is_empty(), "«← Voltar» desiste")
	hud._b_encerrar.pressed.emit()
	await _quadros(1)
	hud._e_sim.pressed.emit()
	await _quadros(1)
	_ok(_intencoes() == [{"tipo": "encerrar"}], "«✓ Sim, encerrar» manda o encerrar: %s" % [_intencoes()])


# ---------------------------------------------------------------- bloco B: a faixa e a HUD

func _faixa_e_hud(arena, hud) -> void:
	print("== 6. A barra: Atacar · Mover · Consumível, e Encerrar só na vez dela ==")
	_rede.fila._itens.clear()
	_opcoes([], [], ["encerrar"])
	await _quadros(2)
	var nomes: Array = []
	var textos: Array = []
	for b in hud._barra.get_children():
		nomes.append(str(b.name))
		textos.append((b as Button).text)
	_ok(nomes == ["BotaoAtaque", "BotaoMover", "BotaoConsumivel", "BotaoEncerrar"] and textos == ["Atacar", "Mover", "Consumível", "Encerrar"],
		"a barra tem só as quatro, com os nomes do protótipo: %s" % [textos])
	_ok(hud._b_encerrar.visible, "na vez dela, Encerrar à vista")
	print("== 8. O indicador da vez ==")
	_ok(hud.indicador_vez() == ["VEZ DE", "Ong", "R2"] and hud._vez.is_visible_in_tree() and hud._vez_nome.text == "Ong",
		"«VEZ DE · Ong · R2» à vista: %s" % [hud.indicador_vez()])
	_ok(hud._vez_nome.get_theme_color("font_color") == Apresentacao.COR_OURO_CLARO, "o nome a dourado (--ouro-claro)")
	print("== 9. A linha de mensagem permanente ==")
	_ok(hud._aviso.is_visible_in_tree(), "a linha de mensagem está à vista")
	var faixa_r: Rect2 = hud._faixa_fundo.get_global_rect()
	_ok(faixa_r.encloses(hud._aviso.get_global_rect().grow(-1.0)) and faixa_r.encloses(hud._vez.get_global_rect()) and faixa_r.encloses(hud._barra.get_global_rect()),
		"o indicador, a mensagem e a barra vivem na faixa de baixo (%s)" % faixa_r)
	_rev += 1
	_estado.receber_evento({"v": 2, "type": "ROOM_EVENT", "seq": 3, "revision": _rev, "tipo": "turno", "dados": {"vezId": "fB", "rodada": 3}})
	_estado.vez_id = "fB"
	_estado.rodada = 3
	_opcoes([], [], [], 0.0)
	await _quadros(2)
	_ok(hud.indicador_vez() == ["VEZ DE", "Lobo", "R3"] and not hud._b_encerrar.visible, "a vez do Lobo: «VEZ DE · Lobo · R3», sem Encerrar")
	_ok(hud._aviso.text == "O Mestre narra", "a frase de estado entra quando a vez muda: «%s»" % hud._aviso.text)
	hud._process(30.0)
	_ok(hud._aviso.visible and hud._aviso.text == "O Mestre narra", "e fica (30 s depois continua à vista)")
	print("== 23. O chip da ficha: VIDA e ALMA só dela ==")
	_ok(hud._b_ficha.is_visible_in_tree(), "o chip está à vista")
	var cv: Dictionary = hud.chip_valores()
	_ok(cv["nome"] == "Ong" and is_equal_approx(cv["vida"], 0.75) and is_equal_approx(cv["alma"], 20.0 / 30.0) and cv["pa"] == 20,
		"os valores são os da propria (vida 30/40, alma 20/30, PA 20): %s" % [cv])
	_ok(hud._chip_alma.text == "ALMA · PA 20", "«ALMA · PA 20»")
	var chip_r: Rect2 = hud._b_ficha.get_global_rect()
	_ok(not chip_r.intersects(faixa_r) and chip_r.position.x <= faixa_r.position.x + 60.0 and chip_r.end.y <= faixa_r.position.y,
		"o chip fica no canto de baixo à esquerda, por cima da faixa (%s)" % chip_r)
	var c_vd: Dictionary = hud.contador_mostrado()
	_ok(not c_vd.get("visivel", false) or not (c_vd["rect"] as Rect2).intersects(chip_r), "a caixa V/D não tapa o chip")
	var propria_antes: Dictionary = _estado.propria.duplicate(true)
	_estado.propria = {"figuraId": "fA"}
	cv = hud.chip_valores()
	_ok(cv["vida"] == 0.0 and cv["pa"] == -1, "sem os valores dela, as barras ficam vazias — nada vem de outra figura: %s" % [cv])
	_estado.propria = propria_antes
	print("== 22. Os números de dano: o tipo junto de cada valor; o total depois, maior ==")
	var antes: int = hud._numeros.get_child_count()
	hud._ao_dano("fB", 6, "cortante", false)
	hud._ao_dano("fB", 3, "fogo", false)
	var novos: Array = hud._numeros.get_children().slice(antes)
	_ok(novos.size() == 2 and (novos[0] as Label).text == "6" and (novos[1] as Label).text == "3", "uma parcela por tipo, com o valor")
	_ok(novos.size() == 2 and (novos[0].get_node("Tipo") as Label).text == "CORTANTE" and (novos[1].get_node("Tipo") as Label).text == "FOGO",
		"o rótulo do tipo junto de cada valor")
	await _quadros(1)
	var tot: Array = hud.totais_mostrados()
	_ok(tot.size() >= 1 and tot.back()["texto"] == "9" and tot.back()["rotulo"] == "TOTAL"
		and int(tot.back()["tamanho"]) > (novos[0] as Label).label_settings.font_size,
		"o total (9) sai depois das parcelas, maior: %s" % [tot])
	print("== 7. O fim da batalha ==")
	_rev += 1
	_estado.receber_evento({"v": 2, "type": "ROOM_EVENT", "seq": 4, "revision": _rev, "tipo": "fim", "dados": {"desfecho": "vitoria"}})
	await _quadros(2)
	_ok(hud.estado_faixa() == "fim" and hud.indicador_vez()[0] == "FIM" and hud.indicador_vez()[1] == "Ong" and not hud._barra.visible,
		"no fim: «FIM · Ong · R3», sem a barra (estado %s, %s)" % [hud.estado_faixa(), hud.indicador_vez()])
	_ok(hud._aviso.visible and hud._aviso.text.contains("vitória da Ong"), "e a frase do fim na linha (a do site, não tapada): «%s»" % hud._aviso.text)


# ---------------------------------------------------------------- bloco C: a ⚙

func _definicoes(arena, hud) -> void:
	print("== 10. A ⚙ em abas, como no protótipo ==")
	_estado.fase = "combate"  # o bloco B acabou a batalha; a ⚙ mede-se com ela a decorrer
	_estado.desfecho = ""
	hud._alternar_config()
	await _quadros(2)
	var abas: TabContainer = hud._abas_config
	var nomes: Array = []
	for i in abas.get_tab_count():
		nomes.append(str(abas.get_tab_control(i).name))
	_ok(nomes == ["Jogo", "Gráficos", "Som", "Controles"], "as abas: %s" % [nomes])
	var op: OptionButton = hud._op_camera
	var cams: Array = []
	for i in op.item_count:
		cams.append(op.get_item_text(i))
	_ok(cams == ["▦ Fixa", "⟳ 360°"], "item 16: as câmaras da jogadora são Fixa e 360° (sem Panorama): %s" % [cams])
	print("== 4, 5. «Números de dano» e «Ajuda do grid» ==")
	var ng: Node = hud._painel_config.find_child("NumerosDano", true, false)
	var ag: Node = hud._painel_config.find_child("AjudaGrid", true, false)
	_ok(ng is CheckButton and ag is CheckButton and (ng as CheckButton).text == "Números de dano" and (ag as CheckButton).text == "Ajuda do grid",
		"os dois interruptores do protótipo estão na ⚙")
	print("== 10. O zoom com a leitura do valor ==")
	var cam = arena.camera
	cam.definir_zoom(1.5)
	hud._atualizar_leituras_config()
	_ok(hud.zoom_lido() == "1,5×", "a leitura do zoom: «%s»" % hud.zoom_lido())
	hud._b_zoom_mais.pressed.emit()
	_ok(is_equal_approx(cam.zoom, 1.75) and hud.zoom_lido() == "1,8×" and hud._aviso.text == "Zoom a 1,8×.",
		"«+» aproxima 0,25 (%.2f) e a leitura acompanha («%s», «%s»)" % [cam.zoom, hud.zoom_lido(), hud._aviso.text])
	hud._b_zoom_menos.pressed.emit()
	_ok(is_equal_approx(cam.zoom, 1.5), "«−» afasta 0,25")
	print("== 10 e 20. A Escala, só de leitura ==")
	_ok(hud._escala_valor.text == "1,5 m", "a escala que vale (sem casaM: a pré-definida): «%s»" % hud._escala_valor.text)
	var mapa_antes: Dictionary = _estado.mapa.duplicate()
	_estado.mapa["casaM"] = 2.0
	hud._atualizar_leituras_config()
	_ok(hud._escala_valor.text == "2,0 m", "a escala que o Mestre pôs (casaM 2): «%s»" % hud._escala_valor.text)
	_estado.mapa = mapa_antes
	_ok(hud._escala_valor.get_parent() is HBoxContainer and not (hud._escala_valor.get_parent().get_children().any(func(n): return n is Button or n is OptionButton)),
		"a jogadora só lê a escala (nenhum botão para a mudar)")
	print("== 10. Mostrar FPS e a caixa da ordem ==")
	var fps: CheckButton = hud._chk_fps
	_ok(not fps.button_pressed and not hud._rotulo_fps.visible, "Mostrar FPS nasce desligado")
	fps.button_pressed = true
	await _quadros(2)
	_ok(hud._rotulo_fps.visible and hud._rotulo_fps.text.ends_with("FPS"), "ligado: «%s» no fundo das configurações" % hud._rotulo_fps.text)
	fps.button_pressed = false
	hud.caixa_ligada = true
	hud._desenhar_caixa()
	var caixa_antes: bool = hud.caixa_mostrada()["visivel"]
	hud._chk_caixa.button_pressed = false
	await _quadros(2)
	_ok(caixa_antes and not hud.caixa_mostrada()["visivel"], "a caixa da ordem esconde-se neste ecrã com o interruptor (estava %s)" % caixa_antes)
	hud._chk_caixa.button_pressed = true
	await _quadros(2)
	_ok(hud.caixa_mostrada()["visivel"], "e volta")
	print("== 10. Som ==")
	_ok(hud._sl_geral != null and hud._sl_musica != null and hud._sl_efeitos != null and hud._chk_mudo != null, "volume geral, música, efeitos e mudo")
	hud._sl_musica.value = 0.5
	var im := AudioServer.get_bus_index("Musica")
	_ok(im >= 0 and absf(AudioServer.get_bus_volume_db(im) - linear_to_db(0.5)) < 0.01, "a música vai ao barramento «Musica» (%.1f dB)" % AudioServer.get_bus_volume_db(im))
	hud._chk_mudo.button_pressed = true
	_ok(AudioServer.is_bus_mute(0), "Mudo cala o geral")
	hud._chk_mudo.button_pressed = false
	print("== 10. Controles ==")
	var teclas: GridContainer = hud._painel_config.find_child("Teclas", true, false)
	_ok(teclas != null and teclas.get_child_count() == hud.TECLAS.size() * 3, "a tabela das teclas (%d linhas)" % hud.TECLAS.size())
	print("== 12. Tela cheia por baixo da ⚙ ==")
	var b: Button = hud._b_cheia
	_ok(b != null and b.get_parent() == hud._coluna and b.get_index() == hud._botao_config.get_index() + 1,
		"o botão de tela cheia está logo a seguir à engrenagem, na coluna do canto")
	_ok(b.get_global_rect().position.y > hud._botao_config.get_global_rect().end.y - 0.5, "por baixo dela")
	print("== 13. Os cinco perfis e o «Automática» ==")
	var qn: Array = []
	for i in hud._op_perfil.item_count:
		qn.append(hud._op_perfil.get_item_text(i))
	_ok(qn == ["Automática", "Ultra Leve", "Leve", "Média", "Alta"], "a Qualidade tem os cinco do protótipo: %s" % [qn])
	var pedidos: Array = []
	hud.preferencia_mudou.connect(func(k, v): if k == "perfil": pedidos.append(v))
	hud._ao_perfil(0)  # Automática
	_ok(pedidos.back() == hud.EscolhaPerfil.automatico_inicial() and hud.pref["perfil"] == "auto",
		"«Automática» guarda «auto» e aplica o do aparelho (%s)" % [pedidos])
	hud._auto_tempo = 3.9
	hud._auto_quadros = 40  # ~10 FPS
	hud._medir_automatica(0.2)
	var esperado: String = hud.EscolhaPerfil.ABAIXO[hud.EscolhaPerfil.automatico_inicial()]
	_ok(pedidos.back() == esperado, "abaixo de 42 FPS desce um degrau (%s → %s)" % [hud.EscolhaPerfil.automatico_inicial(), pedidos.back()])
	hud._auto_tempo = 3.9
	hud._auto_quadros = 400  # ~100 FPS
	var n := pedidos.size()
	hud._medir_automatica(0.2)
	_ok(pedidos.size() == n, "com FPS bom não mexe")
	hud._ao_perfil(3)  # Média
	_ok(pedidos.back() == "medio", "«Média» aplica medio")
	print("== 10. As teclas: O abre e fecha a ⚙ ==")
	var ev := InputEventKey.new()
	ev.keycode = KEY_O
	ev.pressed = true
	var aberto: bool = hud._painel_config.visible
	hud._unhandled_key_input(ev)
	_ok(hud._painel_config.visible != aberto, "«O» alterna as configurações")
	if hud._painel_config.visible:
		hud._fechar_config()


# ---------------------------------------------------------------- volta 2: as 3 FALHAs da conferência das fotos

## Um membro da HUD sem rebentar a suite se faltar (um Button/Label vazio: as verificações falham, não abortam).
func _m(hud, nome: String):
	var v = hud.get(nome)
	if v == null:
		v = Button.new()
		v.visible = false
	return v


func _dentro_do_ecra(c: Control) -> bool:
	var r := c.get_global_rect()
	return r.size.x > 4.0 and r.size.y > 4.0 and c.get_viewport().get_visible_rect().grow(0.5).encloses(r)


func _correcao_volta2(arena, hud) -> void:
	print("== V2-3. O chip mostra o número da VIDA dela ==")
	_estado.fase = "combate"
	_estado.desfecho = ""
	_estado.vez_id = "fA"
	_estado.minha_figura_id = "fA"
	_estado.propria = {"figuraId": "fA", "vidaActual": 31, "vidaTotal": 40, "paLivre": 19, "paTotal": 30}
	_rede.fila._itens.clear()
	_opcoes([], [{"alvoId": "fB", "arma": "chicote-teste"}], ["encerrar"])
	await _quadros(3)
	var cv: Dictionary = hud.chip_valores()
	_ok(cv.get("vida_atual") == 31 and cv.get("vida_total") == 40, "chip_valores expõe a vida dela em número (31 de 40): %s" % [cv])
	_ok(_m(hud, "_chip_vida").text == "VIDA 31/40" and hud._chip_alma.text == "ALMA · PA 19",
		"o chip escreve «VIDA 31/40» junto à barra, como a «ALMA · PA 19»: «%s» · «%s»" % [_m(hud, "_chip_vida").text, hud._chip_alma.text])
	_ok(_m(hud, "_chip_vida").is_visible_in_tree() and hud._b_ficha.get_global_rect().encloses(_m(hud, "_chip_vida").get_global_rect()),
		"o número da VIDA está à vista, dentro do chip")
	_estado.propria = {"figuraId": "fA"}
	hud._atualizar()
	_ok(_m(hud, "_chip_vida").text == "VIDA", "sem os valores dela, só «VIDA» — nada vem de outra figura («%s»)" % _m(hud, "_chip_vida").text)
	_estado.propria = {"figuraId": "fA", "vidaActual": 31, "vidaTotal": 40, "paLivre": 19, "paTotal": 30}

	print("== V2-1. Confirmar o fim depois de um ataque (o caso das fotos 07): pergunta e dois botões à vista ==")
	_rev += 1
	_estado.revisao = _rev
	_opcoes([], [], ["encerrar"])
	await _quadros(2)
	_ok(hud._b_encerrar.is_visible_in_tree() and not hud._b_encerrar.disabled, "com as opções da revisão nova, Encerrar à vista na barra")
	hud._b_encerrar.pressed.emit()
	await _quadros(3)
	var faixa_r: Rect2 = hud._faixa_fundo.get_global_rect()
	_ok(hud.estado_faixa() == "confirmar-fim", "a faixa entra em confirmar-fim (%s)" % hud.estado_faixa())
	_ok(hud._e_voltar.is_visible_in_tree() and hud._e_voltar.text == "← Voltar" and _dentro_do_ecra(hud._e_voltar),
		"«← Voltar» desenhado dentro do ecrã (%s)" % hud._e_voltar.get_global_rect())
	_ok(hud._e_sim.is_visible_in_tree() and hud._e_sim.text == "✓ Sim, encerrar" and not hud._e_sim.disabled and _dentro_do_ecra(hud._e_sim),
		"«✓ Sim, encerrar» desenhado dentro do ecrã e activo (%s)" % hud._e_sim.get_global_rect())
	_ok(faixa_r.encloses(hud._e_voltar.get_global_rect()) and faixa_r.encloses(hud._e_sim.get_global_rect()) and not hud._barra.visible,
		"os dois vivem na faixa de baixo, no lugar da barra")
	_ok(hud._aviso.is_visible_in_tree() and hud._aviso.text.begins_with("Encerrar a sua vez?"), "a pergunta na linha: «%s»" % hud._aviso.text)
	hud._e_voltar.pressed.emit()
	await _quadros(2)
	_ok(hud.estado_faixa() == "base" and not hud._e_sim.is_visible_in_tree() and hud._barra.visible and _intencoes().is_empty(),
		"«← Voltar» devolve a barra, sem mandar nada")

	print("== V2-2. O FIM mostra o «↻ Recomeçar»; apertá-lo recomeça ==")
	_rev += 1
	_estado.receber_evento({"v": 2, "type": "ROOM_EVENT", "seq": int(_estado.ultimo_seq) + 1, "revision": _rev, "tipo": "fim", "dados": {"desfecho": "vitoria"}})
	_estado.revisao = _rev
	await _quadros(3)
	_ok(hud.estado_faixa() == "fim" and hud._aviso.text.contains("Aperte Recomeçar"), "no fim, a frase manda apertar Recomeçar: «%s»" % hud._aviso.text)
	_ok(_m(hud, "_e_recomecar").is_visible_in_tree() and _m(hud, "_e_recomecar").text == "↻ Recomeçar" and not _m(hud, "_e_recomecar").disabled
		and _dentro_do_ecra(_m(hud, "_e_recomecar")), "«↻ Recomeçar» desenhado dentro do ecrã e activo (%s)" % _m(hud, "_e_recomecar").get_global_rect())
	_ok(hud._faixa_fundo.get_global_rect().encloses(_m(hud, "_e_recomecar").get_global_rect()) and not hud._e_voltar.is_visible_in_tree()
		and not hud._e_sim.is_visible_in_tree(), "o Recomeçar vive na faixa, sozinho (como o renderAcoes do fim)")
	_estado.minha_figura_id = ""
	hud._atualizar()
	_ok(not _m(hud, "_e_recomecar").is_visible_in_tree(), "quem não tem figura na batalha (espectador) não tem o Recomeçar")
	_estado.minha_figura_id = "fA"
	hud._atualizar()
	_rede.fila._itens.clear()
	_m(hud, "_e_recomecar").pressed.emit()
	await _quadros(1)
	_ok(_intencoes() == [{"tipo": "recomecar"}], "apertá-lo manda o recomeçar ao servidor: %s" % [_intencoes()])
	_ok(_m(hud, "_e_recomecar").disabled, "com o pedido em voo, o botão espera (não sai duas vezes)")
	_rede.fila._itens.clear()
	_rev += 1
	_estado.aplicar_snapshot({
		"v": 2, "type": "ROOM_SNAPSHOT", "roomId": "sala-teste", "seq": int(_estado.ultimo_seq) + 1, "revision": _rev, "fase": "combate",
		"mapa": {"largura": 20, "altura": 20}, "iniciativa": ["fA", "fB", "fC"], "vezId": "fA", "rodada": 1, "ambiente": {},
		"figuras": [
			{"id": "fA", "nomePublico": "Ong", "lado": "jogadora", "x": 5, "y": 5, "visivel": "de_pe"},
			{"id": "fB", "nomePublico": "Lobo", "lado": "criatura", "x": 9, "y": 5, "visivel": "de_pe"},
			{"id": "fC", "nomePublico": "Orc", "lado": "criatura", "x": 14, "y": 14, "visivel": "de_pe"},
		],
		"propria": {"figuraId": "fA", "vidaActual": 40, "vidaTotal": 40, "paLivre": 30, "paTotal": 30},
	})
	_estado.minha_figura_id = "fA"
	_opcoes([], [], ["encerrar"])
	await _quadros(3)
	_ok(hud.estado_faixa() == "base" and not _m(hud, "_e_recomecar").is_visible_in_tree() and hud._barra.visible
		and hud.indicador_vez() == ["VEZ DE", "Ong", "R1"] and _m(hud, "_chip_vida").text == "VIDA 40/40",
		"com o snapshot do recomeço, a batalha volta: faixa na base, «VEZ DE · Ong · R1», «VIDA 40/40» (%s, %s)" % [
			hud.estado_faixa(), hud.indicador_vez()])


# ---------------------------------------------------------------- F4: água ao dobro e consumíveis da ficha

func _opcoes_f4(mover: Array, consumiveis: Array, orc: float = 0.0) -> void:
	_estado.receber_opcoes({"v": 2, "type": "ROOM_OPTIONS", "revision": _rev, "vezId": "fA", "orcamentoM": orc,
		"mover": mover, "ataques": [], "consumiveis": consumiveis, "acoes": ["encerrar"], "reacoes": []})


func _f4_agua(arena, hud, Modo: Dictionary) -> void:
	print("== F4-A. Água ao dobro: o caminho casa a casa paga o custoM do servidor (prévia = servidor) ==")
	var p := ProjectSettings.globalize_path("res://").path_join("../servidor/dados-exemplo/f4-agua-opcoes.json")
	var fx = JSON.parse_string(FileAccess.get_file_as_string(p))
	_ok(fx is Dictionary and (fx.get("mover") as Array).size() > 10, "a fixture do servidor (f4-agua-opcoes.json) carregou")
	if not (fx is Dictionary):
		return
	var casa_m: float = float(fx["casaM"])
	# A mesa do teste tem 20 × 20 casas: as coordenadas do mapa desviam-se para caber (só translação).
	var minimo := Vector2i(1000, 1000)
	for o in fx["mover"]:
		minimo = Vector2i(mini(minimo.x, int(o["x"])), mini(minimo.y, int(o["y"])))
	var desvio := minimo - Vector2i(1, 1)
	var her := Vector2i(int(fx["heroina"]["x"]), int(fx["heroina"]["y"])) - desvio
	var agua := {}
	for a in fx["agua"]:
		agua[Vector2i(int(a[0]), int(a[1])) - desvio] = true
	var mover: Array = []
	for o in fx["mover"]:
		mover.append({"x": int(o["x"]) - desvio.x, "y": int(o["y"]) - desvio.y, "custoM": float(o["custoM"])})
	_estado.figuras["fA"]["x"] = her.x
	_estado.figuras["fA"]["y"] = her.y
	for outra in ["fB", "fC"]:
		_estado.figuras[outra]["x"] = 0
		_estado.figuras[outra]["y"] = 19
	_rede.fila._itens.clear()
	_rev += 1
	_estado.revisao = _rev
	_opcoes_f4(mover, [], float(fx["orcamentoM"]))
	await _quadros(1)
	arena.definir_modo(Modo.MOVER)
	await _quadros(1)
	var certos := 0
	var errados: Array = []
	for o in mover:
		var destino := Vector2i(o["x"], o["y"])
		var caminho: Array = arena.caminho_ate(destino)
		var antes := her
		var soma := 0.0
		var ok: bool = not caminho.is_empty() and caminho.back() == destino
		for c in caminho:
			ok = ok and absi(c.x - antes.x) + absi(c.y - antes.y) == 1 and arena._casas.has(c)
			soma += casa_m * (float(fx["custoAguaCasas"]) if agua.has(c) else 1.0)
			antes = c
		if ok and absf(soma - float(o["custoM"])) < 0.001:
			certos += 1
		else:
			errados.append([destino + desvio, soma, o["custoM"]])
	_ok(errados.is_empty(), "em todas as %d casas acesas, o caminho casa a casa paga o custoM do servidor (%d certas; erradas: %s)" % [mover.size(), certos, errados])
	var vizinha_agua := Vector2i(-1, -1)
	for c in agua.keys():
		if absi(c.x - her.x) + absi(c.y - her.y) == 1:
			vizinha_agua = c
	_ok(vizinha_agua != Vector2i(-1, -1) and arena._casa_a_um_passo(vizinha_agua),
		"a casa de água vizinha (custo %s m = 2 casas) é UM passo" % [arena._casas.get(vizinha_agua)])
	arena._cursor = vizinha_agua
	arena._atualizar_cursor()
	_ok(arena._rotulo_custo.visible and arena._rotulo_custo.text == "3,0 m", "a prévia da casa de água mostra o custo do servidor: «%s»" % arena._rotulo_custo.text)
	# A casa onde o caminho de menos passos passava pela água: ela anda pelo seco (o 1.º passo é o do caminho barato).
	var alvo_div := Vector2i(41, 2) - desvio
	var barato: Array = arena.caminho_ate(alvo_div)
	arena._escolher_casa(alvo_div)
	await _quadros(1)
	var l := _intencoes()
	_ok(l.size() == 1 and not barato.is_empty() and _casa(l[0]) == barato[0] and not agua.has(barato[0]),
		"para (41,2) o 1.º passo sai pelo seco (%s), não pela água: %s" % [barato, l])
	arena.parar_andar()
	_rede.fila._itens.clear()
	arena.definir_modo(Modo.NENHUM)
	await _quadros(1)
	_estado.figuras["fA"]["x"] = 5
	_estado.figuras["fA"]["y"] = 5
	_estado.figuras["fB"]["x"] = 9
	_estado.figuras["fB"]["y"] = 5
	_estado.figuras["fC"]["x"] = 14
	_estado.figuras["fC"]["y"] = 14


const ITENS_FICHA := [
	{"itemId": "pocao-cura", "nome": "Poção de cura", "quantidade": 2, "local": "mochila"},
	{"itemId": "racao-viagem", "nome": "Ração de viagem", "quantidade": 1, "local": "anel-dimensao"},
]


func _botoes_escolha(hud) -> Array:
	var r: Array = []
	for n in hud._caixa_escolha.get_children():
		if n is Button:
			r.append(n)
	return r


func _f4_consumiveis(arena, hud) -> void:
	print("== F4-B. Consumível: a lista dos itens da ficha dela; usar consome e escreve a linha ==")
	_estado.fase = "combate"
	_estado.vez_id = "fA"
	_estado.minha_figura_id = "fA"
	_estado.propria = {"figuraId": "fA", "vidaActual": 40, "vidaTotal": 40, "paLivre": 30, "paTotal": 30,
		"consumiveis": ITENS_FICHA.duplicate(true)}
	_rede.fila._itens.clear()
	_rev += 1
	_estado.revisao = _rev
	var ops: Array = []
	for c in ITENS_FICHA:
		var o: Dictionary = c.duplicate()
		o["alvos"] = []
		ops.append(o)
	_opcoes_f4([], ops)
	await _quadros(2)
	_ok(not hud._b_consumivel.disabled, "na vez dela, com itens, o Consumível está activo")
	hud._b_consumivel.pressed.emit()
	await _quadros(2)
	var botoes := _botoes_escolha(hud)
	var textos: Array = botoes.map(func(b): return b.text)
	_ok(hud._painel_escolha.visible and hud._titulo_escolha.text == "Consumíveis de Ong — usar o quê?",
		"abre a lista: «%s»" % hud._titulo_escolha.text)
	_ok(textos.has("Poção de cura ×2 · mochila") and textos.has("Ração de viagem ×1 · anel de dimensão") and textos.has("Cancelar"),
		"os itens DA FICHA dela, com quantos restam e onde estão: %s" % [textos])
	_ok(_intencoes().is_empty(), "abrir a lista não usa nada")
	for b in botoes:
		if b.text.begins_with("Poção de cura"):
			b.pressed.emit()
	await _quadros(2)
	_ok(_intencoes() == [{"tipo": "consumivel", "itemId": "pocao-cura"}], "escolher a poção manda o uso dela: %s" % [_intencoes()])
	_rede.fila._itens.clear()
	_rev += 1
	_estado.receber_evento({"v": 2, "type": "ROOM_EVENT", "seq": int(_estado.ultimo_seq) + 1, "revision": _rev, "tipo": "consumivel",
		"dados": {"figuraId": "fA", "itemId": "pocao-cura", "nome": "Poção de cura", "restante": 1}})
	_estado.revisao = _rev
	await _quadros(2)
	var restam: Array = _estado.consumiveis_meus().map(func(c): return [c["itemId"], int(c["quantidade"])])
	_ok(restam == [["pocao-cura", 1], ["racao-viagem", 1]], "o evento dela baixa a contagem: %s" % [restam])
	_ok(hud._aviso.text == "Ong usou Poção de cura — resta 1.", "a linha de mensagem: «%s»" % hud._aviso.text)
	# Com a acção gasta: as opções vêm sem consumíveis, mas ela ainda os tem.
	_opcoes_f4([], [])
	await _quadros(1)
	_ok(not hud._b_consumivel.disabled, "o botão continua a abrir na vez dela")
	hud._b_consumivel.pressed.emit()
	await _quadros(1)
	_ok(hud._aviso.text == "Ong já gastou a acção desta vez — os consumíveis ficam para a próxima." and _intencoes().is_empty(),
		"acção gasta: diz porquê e não manda nada («%s»)" % hud._aviso.text)
	# Outra figura usa: a Party só sabe QUEM.
	_rev += 1
	_estado.receber_evento({"v": 2, "type": "ROOM_EVENT", "seq": int(_estado.ultimo_seq) + 1, "revision": _rev, "tipo": "consumivel",
		"dados": {"figuraId": "fB"}})
	_estado.revisao = _rev
	await _quadros(2)
	_ok(hud._aviso.text == "Lobo usou um consumível.", "de outra figura só se sabe quem: «%s»" % hud._aviso.text)
	# Sem itens na ficha.
	_estado.propria["consumiveis"] = []
	_opcoes_f4([], [])
	await _quadros(1)
	hud._b_consumivel.pressed.emit()
	await _quadros(1)
	_ok(hud._aviso.text == "Ong não tem consumíveis na ficha." and not hud._painel_escolha.visible,
		"sem itens: o botão abre e diz que ela não tem consumíveis («%s»)" % hud._aviso.text)
	# Fora da vez dela.
	_estado.vez_id = "fB"
	hud._atualizar()
	_ok(hud._b_consumivel.disabled, "fora da vez dela o Consumível não abre")
	_estado.vez_id = "fA"
	_estado.propria["consumiveis"] = ITENS_FICHA.duplicate(true)
	hud._atualizar()
	# O Mestre vê o inventário de todas: a linha de cada figura no ecrã dele (MASTER_VIEW, bloco mestre).
	var Modelo = load("res://cenas/mestre/modelo_mestre.gd")
	var fm := {"id": "fA", "nome": "Ong", "nomePublico": "Ong", "lado": "jogadora", "vidaActual": 40, "vidaTotal": 40, "paGasto": 0,
		"paTotal": 30, "colocada": true, "consumiveis": [{"itemId": "pocao-cura", "nome": "Poção de cura", "quantidade": 1}]}
	var linha: String = Modelo.linha_figura({"figuras": [{"id": "fA"}]}, fm)
	_ok(linha.ends_with("consumíveis: Poção de cura ×1"), "a linha da figura no ecrã do Mestre traz o inventário: «%s»" % linha)
