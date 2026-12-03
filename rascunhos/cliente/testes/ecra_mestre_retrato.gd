extends SceneTree
## ecra_mestre_retrato.gd — ORDEM CORRECÇÃO DO ECRÃ DO MESTRE NA WEB (F1, 28/11/2026).
##
##   godot --headless --path cliente -s res://testes/ecra_mestre_retrato.gd
##
## O ecrã do Mestre (cenas/mestre/mestre.tscn) como um celular o vê na web: janela de 1080×1920 px de aparelho com
## DPR 3 (= 360×640 px CSS). Sem cabeça não há web: o teste põe `dpr_web = 3` antes de a cena abrir (é o que a cena lê
## do `window.devicePixelRatio` na web). Confere, em px CSS, com a fixture REAL do servidor (vista do combate + cartões):
## - a folha usa a largura toda do ecrã (≥ 95 %) e fica por baixo do tabuleiro, sem se sobrepor;
## - nenhum texto à vista abaixo de 13 px CSS, em cada uma das 6 abas, com o aviso da 1.ª entrada, com cada cartão,
##   com o «Escolher outra» aberto, com a folha encolhida e com a caixa da ordem;
## - todos os botões, abas e campos à vista com ≥ 44 px CSS de lado;
## - ORDEM PAISAGEM (29/11/2026): em paisagem na web (1920×1080, DPR 3 = 640×360 px CSS) o MESMO critério (a mesma
##   bateria: abas, cartões, caixa, folha encolhida, nomes × caixas); fora da web (dpr 0) o ecrã fica como antes.
## ORDEM FU-1 + FU-2 (28/11/2026), além disso:
## - FU-1: nenhum nome 3D à vista cruza uma caixa por cima do tabuleiro (a caixa da ordem, «Entrar na câmera livre», os
##   controlos da câmara livre), com as abas visíveis e escondidas, em vários enquadramentos da câmara; a cabeça da
##   caixa com intervalo entre «Ordem de turnos» e «Modo iniciativa», tudo dentro da caixa;
## - FU-2: o `fora` mede os glifos (e os nomes 3D); a fila da aba Mesa com o «Procurar» inteiro e com folga;
## - FU-8: os limiares exactos (13,00 e 44,00 px CSS); a folha ≥ 95 % de 360 é o critério declarado;
## - FU-9: o menu «Gráficos» aberto e medido; a borda de baixo conta no `fora`;
## - FU-11: retrato → paisagem → retrato volta igual; um título de aba mudado durante o jogo não volta ao velho.
## Código de saída 0 se tudo passa, 1 se algo falha.

const CENA := "res://cenas/mestre/mestre.tscn"
const TEXTO_MIN_CSS := 13.0
const TOQUE_MIN_CSS := 44.0  # FU-8: exacto (antes 44 − 0,01)
const FORA_MAX_CSS := 0.0  # R4 (FU-1 volta 2): exacto (antes 0,5, sem estar declarado)

var _total := 0
var _falhas := 0
var _rede: Node
var _medidas: Array = []


func _init() -> void:
	process_frame.connect(_correr, CONNECT_ONE_SHOT)


func _ok(cond: bool, nome: String) -> void:
	_total += 1
	if cond:
		print("  ok    ", nome)
	else:
		_falhas += 1
		print("  FALHA ", nome)


func _quadros(n: int) -> void:
	for i in n:
		await process_frame


func _fixture() -> Dictionary:
	var p := ProjectSettings.globalize_path("res://").path_join("../servidor/dados-exemplo/mesa-mestre.json")
	var d = JSON.parse_string(FileAccess.get_file_as_string(p))
	return d if d is Dictionary else {}


func _receber(msg: Dictionary) -> void:
	_rede._ao_receber(JSON.stringify(msg))


func _abrir(dpr: float) -> Node:
	_rede.ultima_vista_mestre = {}
	_rede.cartao_ativo = {}
	var c = (load(CENA) as PackedScene).instantiate()
	c.dpr_web = dpr
	c.enviar_fn = func(_t, _c, _r): return "cmd-teste"
	c.pedir_vista_fn = func(): pass
	root.add_child(c)
	await _quadros(4)
	return c


func _tamanho(tam: Vector2i) -> bool:
	root.size = tam
	await _quadros(2)
	if root.size != tam:
		_ok(false, "%s pedida, mas a janela ficou %s: sem medida" % [tam, root.size])
		return false
	return true


## Mede o ecrã e confere o critério; `onde` diz o momento.
func _criterio(c: Node, onde: String) -> void:
	c._ao_redimensionar()
	await _quadros(4)
	if not c._arena.camara_livre_ativa():
		await _assentar(c._arena.camera)  # FU-1 volta 2: o enquadramento das figuras assenta antes de medir
	var m: Dictionary = c.medir_ecra()
	_medidas.append({"onde": onde, "medida": m})
	print("  MEDIDA %s: texto mín %.4f px CSS (%s), toque mín %.4f px CSS (%s), %d textos, %d toques, folha %s, tabuleiro %s, fora %.2f (%s), nomes 3D %d (sobre caixas %d)" % [
		onde, m["texto_min_css"], m["texto_min_no"], m["toque_min_css"], m["toque_min_no"], m["n_textos"], m["n_toques"],
		m["folha"], m["tabuleiro"], m["fora_css"], m["fora_no"], m["n_nomes"], m["nomes_sobre_caixas"]])
	_ok(m["n_textos"] > 0 and m["texto_min_css"] >= TEXTO_MIN_CSS,
		"%s: nenhum texto abaixo de %.2f px CSS (menor %.4f: %s)" % [onde, TEXTO_MIN_CSS, m["texto_min_css"], m["texto_min_no"]])
	_ok(m["n_toques"] > 0 and m["toque_min_css"] >= TOQUE_MIN_CSS,
		"%s: botões/abas/campos com ≥ %.2f px CSS (menor %.4f: %s)" % [onde, TOQUE_MIN_CSS, m["toque_min_css"], m["toque_min_no"]])
	# R4 (FU-1 volta 2): 0,0 px CSS exactos (a 1.ª volta tolerava 0,5 sem o declarar).
	_ok(m["fora_css"] <= FORA_MAX_CSS, "%s: nenhum texto (glifos) passa da borda do ecrã nem do contentor (%.2f px CSS fora: %s)" % [onde, m["fora_css"], m["fora_no"]])
	_ok(m["nomes_sobre_caixas"] == 0, "%s: nenhum nome 3D cruza uma caixa por cima do tabuleiro (%d de %d: %s)" % [
		onde, m["nomes_sobre_caixas"], m["n_nomes"], m["nome_sobre_caixa"]])
	# R3 (FU-1 volta 2): os glifos desenhados — nenhuma letra que a letra do jogo não tenha (sai um quadrado na web).
	_ok((m["glifos_em_falta"] as Array).is_empty(), "%s: todos os glifos existem na letra do jogo (em falta: %s)" % [onde, m["glifos_em_falta"]])
	# ORDEM PAISAGEM: a caixa da ordem (na faixa do topo da folha) não tapa nenhum texto da folha.
	_ok(m["textos_sob_caixa"] == 0, "%s: a caixa da ordem não tapa nenhum texto da folha (%d: %s)" % [onde, m["textos_sob_caixa"], m["texto_sob_caixa"]])
	# FU-1 VOLTA 3 (F2): o indicador «+N nomes ocultos» nunca cobre um controlo do tabuleiro (cobria o «+» na câmara livre).
	_ok(str(m["aviso_sobre"]) == "", "%s: o indicador dos nomes ocultos não cobre nenhum controlo (%s; indicador %s)" % [onde, m["aviso_sobre"] if str(m["aviso_sobre"]) != "" else "nenhum", "à vista" if m["aviso_nomes"] else "apagado"])
	# PAISAGEM VOLTA 2 (F1): o SÍTIO do indicador (reservado, à vista ou não) não cobre nenhum controlo — em todas as
	# medidas, também nas que não têm nomes escondidos (aí o indicador está apagado e o `aviso_sobre` não prova nada).
	_ok((m["aviso_sitio"] as Array).size() == 4 and str(m["aviso_sitio_sobre"]) == "",
		"%s: o sítio do indicador dos nomes ocultos (%s px CSS) não cobre nenhum controlo (%s)" % [onde, m["aviso_sitio"], m["aviso_sitio_sobre"] if str(m["aviso_sitio_sobre"]) != "" else "nenhum"])
	# FU-1 volta 2: nunca um nome escondido em silêncio — com 1 ou mais escondidos, o indicador vê-se; e as contas
	# fecham sobre o TOTAL de nomes da cena (vistos + escondidos + fora do tabuleiro).
	var esc: Array = m["nomes_escondidos"]
	# (retoma) os nomes das figuras que a câmara não apanha também têm o indicador.
	var n_fora := esc.size() + (m["nomes_fora_do_tabuleiro"] as Array).size()
	_ok((n_fora > 0) == m["aviso_nomes"], "%s: nomes fora da vista %d (%d escondidos + %d com a figura fora da câmara), indicador %s (nunca em silêncio)" % [onde, n_fora, esc.size(), n_fora - esc.size(), "à vista" if m["aviso_nomes"] else "apagado"])
	_ok(m["n_nomes"] + esc.size() + (m["nomes_fora_do_tabuleiro"] as Array).size() == m["n_nomes_total"],
		"%s: as contas dos nomes fecham sobre o total (%d vistos + %d escondidos + %d fora = %d)" % [onde, m["n_nomes"], esc.size(), (m["nomes_fora_do_tabuleiro"] as Array).size(), m["n_nomes_total"]])


func _correr() -> void:
	_rede = root.get_node("Rede")
	var fx := _fixture()
	_ok(not fx.is_empty(), "a fixture do servidor lê-se")
	if fx.is_empty():
		_fim()
		return
	_rede.persistir = false
	_rede._room_id = "sala-teste"
	_rede.papel = "mestre"

	print("== retrato na web: 1080×1920 px de aparelho, DPR 3 (= 360×640 px CSS) ==")
	if not await _tamanho(Vector2i(1080, 1920)):
		_fim()
		return
	var c := await _abrir(3.0)
	_ok(c.retrato_web, "a cena reconhece o retrato da web")
	await _criterio(c, "ao abrir (aviso da 1.ª entrada)")
	# FU-9: o aviso da 1.ª entrada não fica por cima do «Entrar na câmera livre» (texto sobre texto na foto do export).
	var r_aviso: Rect2 = c._aviso_primeira.get_global_rect()
	var r_entrar: Rect2 = c._livre.entrar_botao.get_global_rect()
	_ok(c._aviso_primeira.visible and not r_aviso.intersects(r_entrar) and c._tabuleiro.get_global_rect().encloses(r_aviso),
		"o aviso da 1.ª entrada à vista, dentro do tabuleiro e sem tapar o «Entrar na câmera livre» (aviso %s, botão %s)" % [r_aviso, r_entrar])
	c._aviso_entendido()
	_receber(fx["mestre"]["vista"])
	await _quadros(3)
	await _bateria(c, fx, "")
	await _titulo_mudado(c)
	await _ida_e_volta(c)

	# ORDEM PAISAGEM (29/11/2026, decisão do Mestre «Corrige a paisagem também»): com o celular deitado (640×360 px
	# CSS) o mesmo critério do retrato — letra ≥ 13 px CSS (era 7,3), toque ≥ 44 px CSS, fora 0,0, nenhum nome sobre
	# uma caixa — em todas as abas, cartões, «Escolher outra», caixa da ordem, folha encolhida e enquadramentos.
	print("== paisagem na web: 1920×1080 px de aparelho, DPR 3 (= 640×360 px CSS) ==")
	# A sequência da prova web (foto web-09): em retrato, a caixa vazia (modo dinâmico) e o «Esconder as abas» com o
	# foco (escondidas e mostradas outra vez); roda-se o celular. A faixa da caixa tem de acompanhar a altura da caixa depois de o texto partir em linhas.
	var modo_antes: String = c.ordem_turnos.modo
	c.definir_modo_iniciativa(false)
	await _quadros(6)
	c._encolher.grab_focus()
	c._alternar_folha()
	await _quadros(4)
	c._alternar_folha()
	await _quadros(4)
	await _tamanho(Vector2i(1920, 1080))
	await _quadros(6)
	await _criterio(c, "paisagem, rodado do retrato com a caixa vazia")
	c.ordem_turnos.definir_modo(modo_antes)
	c._desenhar_ordem()
	c._ao_redimensionar()
	await _quadros(4)
	_ok(not c.retrato_web and c.web_css, "em paisagem na web: não é o arranjo de retrato, mas a letra e o toque contam-se em px CSS")
	await _bateria(c, fx, "paisagem, ")
	c.queue_free()
	await _quadros(2)
	# ORDEM PAISAGEM: a sequência da foto web-09 numa cena NOVA (o histórico das larguras muda onde o texto da caixa
	# vazia parte em linhas): retrato, caixa vazia, abas escondidas e mostradas, roda-se para paisagem.
	await _tamanho(Vector2i(1080, 1920))
	var c2 := await _abrir(3.0)
	c2._aviso_entendido()
	_receber(fx["mestre"]["vista"])
	await _quadros(6)
	c2.ligar_caixa(true)
	c2.definir_modo_iniciativa(false)
	await _quadros(6)
	c2._encolher.grab_focus()
	c2._alternar_folha()
	await _quadros(4)
	c2._alternar_folha()
	await _quadros(4)
	await _tamanho(Vector2i(1920, 1080))
	await _quadros(10)
	var mm: Dictionary = c2.medir_ecra()
	_ok(mm["textos_sob_caixa"] == 0 and is_equal_approx(c2._reserva_caixa, c2._caixa.tamanho_compacto().y + float(c2._fonte)),
		"paisagem, cena nova rodada do retrato com a caixa vazia: a faixa acompanha a caixa (faixa %.1f u, caixa %.1f u + margens) e não tapa texto (%d: %s)" % [
		c2._reserva_caixa, c2._caixa.tamanho_compacto().y, mm["textos_sob_caixa"], mm["texto_sob_caixa"]])
	await _criterio(c2, "paisagem, cena nova rodada do retrato com a caixa vazia")
	c2.queue_free()
	await _quadros(2)
	await _tamanho(Vector2i(1920, 1080))
	print("== fora da web em paisagem (Windows/Android/testes, dpr 0): o arranjo de sempre ==")
	var n := await _abrir(0.0)
	_receber(fx["mestre"]["vista"])
	await _quadros(3)
	n._ao_redimensionar()
	await _quadros(4)
	var esc_nativa: float = minf(1920.0 / n.LARGURA_BASE, 1080.0 / n.ALTURA_BASE)
	var fonte_nativa: int = maxi(n.FONTE_BASE, ceili(n.FONTE_MIN_PX_REAIS / esc_nativa))
	_ok(not n.web_css and not n.retrato_web, "sem web, em paisagem: nem retrato nem px CSS")
	_ok(n._fonte == fonte_nativa, "sem web, em paisagem: a letra de sempre (%d = %d)" % [n._fonte, fonte_nativa])
	_ok(not n._colunas.vertical and n._folha.position.y == 0.0 and is_equal_approx(n._folha.position.x + n._folha.size.x, 1920.0),
		"sem web, em paisagem: a folha à direita, com as colunas lado a lado (folha %s)" % Rect2(n._folha.position, n._folha.size))
	var titulos_sem: Array = []
	for i in n._abas.get_tab_count():
		titulos_sem.append(n._abas.get_tab_title(i))
	_ok(titulos_sem == ["Agir", "Mesa", "Ambiente", "Registo", "Sala", "Figuras"] or titulos_sem.size() == 6 and not " ".join(titulos_sem).contains(" "),
		"sem web, em paisagem: os títulos das abas de sempre, sem a folga do dedo (%s)" % [titulos_sem])

	print("== fora da web em retrato (Windows/Android/testes, dpr 0): o arranjo de sempre ==")
	await _tamanho(Vector2i(1080, 1920))
	n._ao_redimensionar()
	await _quadros(4)
	_ok(not n.retrato_web and not n.web_css, "sem web não há arranjo de retrato")
	_ok(not n._colunas.vertical and n._folha.position.y == 0.0, "a folha continua à direita, em coluna")
	n.queue_free()
	await _quadros(2)
	root.size = Vector2i(1920, 1080)
	_minimos_por_geometria()
	var saida := OS.get_environment("MEDIDAS_ECRA_MESTRE")
	if saida != "":
		var f := FileAccess.open(saida, FileAccess.WRITE)
		f.store_string(JSON.stringify(_medidas, " ") + "\n")
		f.close()
	_fim()


## ORDEM PAISAGEM: os mínimos de cada geometria (sobre TODAS as medidas dela) e a guarda de que o retrato não piora:
## a FU-1 volta 2 mediu neste teste 14,0013 px CSS de letra e 44,0043 px CSS de toque no retrato.
const RETRATO_ANTES_TEXTO_CSS := 14.0013
const RETRATO_ANTES_TOQUE_CSS := 44.0043


func _minimos_por_geometria() -> void:
	for g in ["retrato", "paisagem"]:
		var texto := INF
		var toque := INF
		var fora := 0.0
		var sobre := 0
		var n := 0
		var onde_texto := ""
		var onde_toque := ""
		for e in _medidas:
			if not (e as Dictionary).has("medida") or (str(e["onde"]).begins_with("paisagem, ") != (g == "paisagem")):
				continue
			var m: Dictionary = e["medida"]
			n += 1
			if m["texto_min_css"] < texto:
				texto = m["texto_min_css"]
				onde_texto = "%s: %s" % [e["onde"], m["texto_min_no"]]
			if m["toque_min_css"] < toque:
				toque = m["toque_min_css"]
				onde_toque = "%s: %s" % [e["onde"], m["toque_min_no"]]
			fora = maxf(fora, m["fora_css"])
			sobre += int(m["nomes_sobre_caixas"])
		print("  MÍNIMOS %s (%d medidas): texto %.4f px CSS (%s), toque %.4f px CSS (%s), fora máx %.2f, nomes sobre caixas %d" % [g, n, texto, onde_texto, toque, onde_toque, fora, sobre])
		_medidas.append({"onde": "mínimos %s" % g, "n": n, "texto_min_css": texto, "texto_onde": onde_texto, "toque_min_css": toque, "toque_onde": onde_toque, "fora_max_css": fora, "nomes_sobre_caixas": sobre})
		_ok(n >= 20 and texto >= TEXTO_MIN_CSS and toque >= TOQUE_MIN_CSS and fora <= FORA_MAX_CSS and sobre == 0,
			"%s: em %d medidas, letra ≥ 13 (%.4f), toque ≥ 44 (%.4f), fora 0 (%.2f), 0 nomes sobre caixas (%d)" % [g, n, texto, toque, fora, sobre])
		if g == "retrato":
			_ok(texto >= RETRATO_ANTES_TEXTO_CSS - 0.0001 and toque >= RETRATO_ANTES_TOQUE_CSS - 0.0001,
				"retrato: não piora — letra %.4f ≥ %.4f e toque %.4f ≥ %.4f px CSS (os da FU-1 volta 2)" % [texto, RETRATO_ANTES_TEXTO_CSS, toque, RETRATO_ANTES_TOQUE_CSS])


## A bateria do critério numa geometria (ORDEM PAISAGEM: a mesma no retrato e na paisagem da web). `p` é o prefixo
## dos nomes das medidas: "" no retrato (os nomes de sempre) e "paisagem, " na paisagem. Devolve o tabuleiro medido.
func _bateria(c: Node, fx: Dictionary, p: String) -> Array:
	var paisagem := p != ""
	var m: Dictionary = c.medir_ecra()
	var folha: Array = m["folha"]
	var tab: Array = m["tabuleiro"]
	var ecra_css: Vector2 = c.get_viewport_rect().size * (c.get_viewport().get_final_transform().get_scale().y / 3.0)
	_medidas.append({"onde": "%sgeometria" % p, "ecra_css": [ecra_css.x, ecra_css.y], "folha": folha, "tabuleiro": tab})
	print("  GEOMETRIA %s: ecrã %s px CSS, folha %s, tabuleiro %s" % [("paisagem" if paisagem else "retrato"), ecra_css, folha, tab])
	if not paisagem:
		_ok(folha[2] >= 360 * 0.95, "a folha usa a largura do ecrã: %d de 360 px CSS (antes ~197)" % folha[2])
		_ok(tab[1] + tab[3] <= folha[1] + 1, "o tabuleiro fica em cima e a folha por baixo, sem se taparem (%s / %s)" % [tab, folha])
		_ok(tab[3] >= 640 * 0.25, "o tabuleiro continua a ver-se: %d px CSS de altura" % tab[3])
	else:
		_ok(absf(ecra_css.x - 640.0) < 1.0 and absf(ecra_css.y - 360.0) < 1.0, "paisagem: o ecrã mede 640×360 px CSS (%s)" % ecra_css)
		_ok(folha[1] == 0 and folha[3] >= 359 and folha[0] + folha[2] >= 639, "paisagem: a folha à direita, a toda a altura (%s)" % [folha])
		_ok(tab[0] + tab[2] <= folha[0] + 1, "paisagem: o tabuleiro à esquerda e a folha à direita, sem se taparem (%s / %s)" % [tab, folha])
		_ok(tab[2] >= 640 * 0.3, "paisagem: o tabuleiro continua a ver-se: %d px CSS de largura" % tab[2])
		_ok(c._colunas.vertical, "paisagem: as colunas da folha uma por cima da outra")
	var abas: TabContainer = c._abas
	var barra := abas.get_tab_bar()
	var k: float = c.get_viewport().get_final_transform().get_scale().y / 3.0
	_ok(barra.get_minimum_size().x * k <= folha[2], "%sas 6 abas cabem na largura (%.0f de %d px CSS)" % [p, barra.get_minimum_size().x * k, folha[2]])
	for i in abas.get_tab_count():
		abas.current_tab = i
		await _criterio(c, "%saba «%s»" % [p, abas.get_tab_title(i)])
	abas.current_tab = 0
	for tipo in (fx["mestre"]["cartoes"] as Dictionary).keys():
		_receber(fx["mestre"]["cartoes"][tipo])
		await _quadros(2)
		await _criterio(c, "%scartão «%s»" % [p, tipo])
	if c._escolha != null:
		c._abrir_escolha()
		await _quadros(2)
		await _criterio(c, "%s«Escolher outra» aberto" % p)
		# FU-1 VOLTA 3 (F5): a lista tapa por inteiro o que está por baixo dela (a coluna 2): fundo opaco e do tamanho dela.
		var sbe: StyleBox = c._escolha.get_theme_stylebox("panel")
		var opaco: bool = sbe is StyleBoxFlat and (sbe as StyleBoxFlat).draw_center and (sbe as StyleBoxFlat).bg_color.a >= 1.0
		var re: Rect2 = c._escolha.get_global_rect()
		var rp: Rect2 = (c._escolha.get_parent() as Control).get_global_rect()
		_ok(opaco and re.encloses(rp), "%s«Escolher outra» aberto: a lista tapa por inteiro o que tem por baixo (fundo opaco %s, lista %s, coluna %s)" % [p, opaco, re, rp])
		c._fechar_escolha()
	c.ligar_caixa(true)
	await _quadros(2)
	if c._caixa.visible:
		await _criterio(c, "%scaixa da ordem ligada" % p)
		var rc := Rect2(c._caixa.position, c._caixa.size)
		var rt := Rect2(c._tabuleiro.position, c._tabuleiro.size)
		var rf := Rect2(c._folha.position, c._folha.size)
		# FU-1 volta 2: em retrato a caixa sai de cima do tabuleiro (tapava 271×109 dos 360×230 px CSS e escondia 2 dos
		# 4 nomes) e fica numa faixa no topo da folha, sem tapar nada da folha. ORDEM PAISAGEM: em paisagem também (a
		# folha está à direita: a faixa é o topo dela) — o tabuleiro fica só com o «Entrar» por cima.
		var tapa: Array = []
		for f in c._colunas.get_children():
			if (f as Control).is_visible_in_tree() and (f as Control).get_global_rect().intersects(rc):
				tapa.append(str(f.name))
		_ok(not rt.intersects(rc) and rf.encloses(rc) and tapa.is_empty(),
			"%sa caixa da ordem fica fora do tabuleiro, na faixa do topo da folha, sem tapar a folha (caixa %s, tabuleiro %s, folha %s, tapa %s)" % [p, rc, rt, rf, tapa])
		var modo := c._caixa.find_child("Modo", true, false) as Label
		_ok(modo.size.x >= rf.size.x * 0.5, "%so «modo» da caixa lê-se em linhas largas (%.0f de %.0f u)" % [p, modo.size.x, rf.size.x])
		# ORDEM PAISAGEM: a caixa VAZIA (modo dinâmico, ninguém agiu: «A ordem forma-se à medida que as figuras agem.»,
		# como na mesa de prova do navegador) — o texto parte em linhas um quadro depois; a faixa acompanha-o.
		var modo_antes: String = c.ordem_turnos.modo
		c.definir_modo_iniciativa(false)
		await _quadros(4)
		var vazia := c._caixa.find_child("Vazia", true, false) as Label
		_ok(vazia != null and vazia.is_visible_in_tree(), "%sa caixa vazia mostra «%s»" % [p, vazia.text if vazia != null else "?"])
		await _criterio(c, "%scaixa da ordem vazia (modo dinâmico)" % p)
		c.ordem_turnos.definir_modo(modo_antes)
		c._desenhar_ordem()
		await _quadros(4)
	else:
		_ok(false, "%sa caixa da ordem devia ver-se no combate da fixture" % p)
	await _nomes_e_caixas(c, "%sabas visíveis" % p)
	_margens(c, p)
	await _fila_mesa(c, p)
	await _menu_graficos(c, p)
	c._alternar_folha()
	await _criterio(c, "%sfolha encolhida" % p)
	m = c.medir_ecra()
	if not paisagem:
		_ok(m["tabuleiro"][3] > tab[3], "encolhida, o tabuleiro cresce (%d → %d px CSS)" % [tab[3], m["tabuleiro"][3]])
	else:
		_ok(m["tabuleiro"][2] > tab[2], "paisagem, encolhida: o tabuleiro cresce (%d → %d px CSS de largura)" % [tab[2], m["tabuleiro"][2]])
	await _nomes_e_caixas(c, "%sabas escondidas" % p)
	c._alternar_folha()
	return tab


## FU-1: os nomes 3D e as caixas por cima do tabuleiro, em vários enquadramentos da câmara (`estado`: abas visíveis ou
## escondidas). Em cada um: nenhum nome à vista cruza uma caixa, nenhum passa do tabuleiro, nada fora do ecrã.
func _nomes_e_caixas(c: Node, estado: String) -> void:
	c.ligar_caixa(true)
	await _quadros(2)
	# FU-1 volta 2: com um cartão aberto (a doca com 4 linhas e os botões dele), a folha cresce e o tabuleiro encolhe:
	# mede-se e regista-se assim, só com o critério de nunca esconder em silêncio. Os enquadramentos medem-se depois
	# sem cartão (como na captura 04a do export: «Nada por decidir.»).
	if not c.cartao.is_empty():
		await _criterio(c, "%s, com um cartão aberto" % estado)
		var mc: Dictionary = c.medir_ecra()
		_medidas.append({"onde": "%s, com um cartão aberto: nomes" % estado, "vistos": mc["n_nomes"], "total": mc["n_nomes_total"],
			"colados": mc["n_nomes_colados"], "escondidos": mc["nomes_escondidos"], "fora": mc["nomes_fora_do_tabuleiro"], "tabuleiro": mc["tabuleiro"]})
		print("  MEDIDA %s, com um cartão aberto: tabuleiro %s, nomes à vista %d de %d, colados %d, escondidos %s (indicador %s), descolados %s" % [
			estado, mc["tabuleiro"], mc["n_nomes"], mc["n_nomes_total"], mc["n_nomes_colados"], mc["nomes_escondidos"], mc["aviso_nomes"], _desvios(mc)])
		_descolados_medidos(mc, "%s, com um cartão aberto" % estado)
		c.cartao = {}
		c._desenhar_cartao()
		await _quadros(4)
	_ok(c._caixa.visible, "%s: a caixa da ordem vê-se no combate" % estado)
	_nomes_por_cima(c, estado)
	_cabeca_caixa(c, estado)
	var a = c._arena
	var cam = a.camera
	var centro := Vector3.ZERO
	for no in a._nos.values():
		centro += (no as Node3D).global_position
	centro /= maxf(1.0, float(a._nos.size()))
	var enquadramentos := [
		["câmara do jogo (por omissão)", func(): pass],
		["fixa nas figuras, zoom 1,0", func(): cam.definir_modo(cam.Modo.FIXA); cam.focar(centro); cam.definir_zoom(1.0)],
		["fixa nas figuras, zoom 2,0", func(): cam.definir_modo(cam.Modo.FIXA); cam.focar(centro); cam.definir_zoom(2.0)],
		["fixa nas figuras, zoom 3,0", func(): cam.definir_modo(cam.Modo.FIXA); cam.focar(centro); cam.definir_zoom(3.0)],
		["360° rodada", func(): cam.definir_modo(cam.Modo.LIVRE_360); cam.focar(centro); cam.definir_zoom(2.0); cam._orbitar(Vector2(400.0, 0.0))],
		["panorama", func(): cam.definir_modo(cam.Modo.PANORAMA)],
	]
	for e in enquadramentos:
		(e[1] as Callable).call()
		await _assentar(cam)
		await _criterio(c, "%s, %s" % [estado, e[0]])
		var m: Dictionary = c.medir_ecra()
		_medidas.append({"onde": "%s, %s: nomes" % [estado, e[0]], "nomes": m["nomes"], "vistos": m["n_nomes"], "total": m["n_nomes_total"],
			"colados": m["n_nomes_colados"], "escondidos": m["nomes_escondidos"], "fora": m["nomes_fora_do_tabuleiro"], "ocultos": _ocultos(a)})
		_nomes_todos(m, "%s, %s" % [estado, e[0]], e == enquadramentos[0])
		if (e[0] as String).find("zoom 3,0") >= 0:
			await _camara_para(c, "%s, %s" % [estado, e[0]])
	# A câmara livre: «Entrar» sai, entram «Voltar», a dica, o manípulo, subir/descer e as velocidades.
	c._livre.entrar()
	await _quadros(4)
	c._desenhar_ordem()
	await _criterio(c, "%s, câmara livre" % estado)
	_nomes_todos(c.medir_ecra(), "%s, câmara livre" % estado, false)
	# FU-1: nenhum controlo da câmara livre por cima de outro (a dica, o «Voltar», o manípulo, ▲, ▼ e o 1×/2×/4×).
	# PAISAGEM VOLTA 2 (F1, 30/11/2026): e o indicador «+N nomes ocultos» entra na conta — o sítio reservado para ele
	# (sempre) e, se está à vista, o rectângulo dele (a conferência viu-o por cima do 1×/2×/4× em paisagem, foto 04f).
	var lv = c._livre
	var ctl := {"Voltar": lv.sair_botao, "dica": lv.dica, "manípulo": lv.manipulo, "+ (subir)": lv.sobe_botao, "− (descer)": lv.desce_botao, "1×/2×/4×": lv.vel_caixa}
	var rects := {}
	for k in ctl:
		rects[k] = (ctl[k] as Control).get_global_rect()
	rects["indicador (sítio)"] = c._sitio_aviso_nomes(c._tabuleiro.get_global_rect())
	if c._aviso_nomes.is_visible_in_tree():
		rects["indicador (à vista)"] = c._aviso_nomes.get_global_rect()
	var cruzados: Array = []
	var nomes_ctl: Array = rects.keys()
	for i in nomes_ctl.size():
		for j in range(i + 1, nomes_ctl.size()):
			if str(nomes_ctl[i]).begins_with("indicador") and str(nomes_ctl[j]).begins_with("indicador"):
				continue
			var ra: Rect2 = rects[nomes_ctl[i]]
			var rb: Rect2 = rects[nomes_ctl[j]]
			if ra.intersects(rb):
				cruzados.append("%s × %s" % [nomes_ctl[i], nomes_ctl[j]])
	_ok(cruzados.is_empty(), "%s, câmara livre: nenhum controlo por cima de outro, nem o indicador dos nomes ocultos (%s; indicador %s; dica «%s»)" % [
		estado, ", ".join(cruzados) if not cruzados.is_empty() else "nenhum", "à vista" if c._aviso_nomes.is_visible_in_tree() else "apagado", lv.dica.text])
	c._livre.sair()
	await _quadros(2)
	cam.definir_modo(cam.Modo.FIXA)
	cam.repor_zoom()
	cam._saltar()
	await _quadros(3)


## FU-1 volta 2: o critério dos nomes, com o denominador = TOTAL de nomes da cena (nunca só os à vista):
## - câmara do jogo (os 6 enquadramentos): NENHUM nome escondido por uma caixa; todos à vista, menos os das figuras que
##   a própria câmara não apanha (o pé fora do tabuleiro: ex. zoom 3,0 nas figuras deixa o Lobo de fora);
## - por omissão, além disso: todos à vista e todos colados às suas figuras (por cima delas, sem desvio);
## - câmara livre (manípulo, ▲▼, 1×/2×/4×, dica e «Voltar» por cima do tabuleiro): pelo menos os que a 1.ª volta da FU-1
##   mostrava (NOMES_FU1_V1) e os escondidos com o indicador à vista (o `_criterio` confere o indicador sempre).
const NOMES_FU1_V1 := {"abas visíveis, câmara livre": 0, "abas escondidas, câmara livre": 3,
	# ORDEM PAISAGEM: na câmara livre em paisagem, o mesmo critério (escondidos só com o indicador à vista).
	"paisagem, abas visíveis, câmara livre": 0, "paisagem, abas escondidas, câmara livre": 0}


func _nomes_todos(m: Dictionary, onde: String, por_omissao: bool) -> void:
	var esc: Array = m["nomes_escondidos"]
	var fora: Array = m["nomes_fora_do_tabuleiro"]
	print("  NOMES %s: à vista %d de %d, colados %d, escondidos %s, figura fora da câmara %s, indicador %s, descolados %s" % [
		onde, m["n_nomes"], m["n_nomes_total"], m["n_nomes_colados"], esc, fora, "sim" if m["aviso_nomes"] else "não", _desvios(m)])
	_descolados_medidos(m, onde)
	_ok(m["n_nomes_total"] >= 4, "%s: o total de nomes da cena conta-se (%d)" % [onde, m["n_nomes_total"]])
	if NOMES_FU1_V1.has(onde):
		_ok(m["n_nomes"] >= NOMES_FU1_V1[onde] and (esc.is_empty() or m["aviso_nomes"]),
			"%s: nomes à vista %d de %d (a 1.ª volta mostrava %d); escondidos %s com o indicador à vista" % [onde, m["n_nomes"], m["n_nomes_total"], NOMES_FU1_V1[onde], esc])
		return
	_ok(esc.is_empty(), "%s: nenhum nome escondido por uma caixa (%s)" % [onde, esc])
	_ok(m["n_nomes"] + fora.size() == m["n_nomes_total"],
		"%s: todos os nomes à vista menos os das figuras fora da câmara — %d de %d (fora %s)" % [onde, m["n_nomes"], m["n_nomes_total"], fora])
	if por_omissao:
		_ok(m["n_nomes"] == m["n_nomes_total"], "%s: TODOS os nomes à vista — %d de %d" % [onde, m["n_nomes"], m["n_nomes_total"]])
		_ok(m["n_nomes_colados"] == m["n_nomes_total"],
			"%s: todos os nomes colados às suas figuras — %d de %d (desviados %s)" % [onde, m["n_nomes_colados"], m["n_nomes_total"], m["nomes_descolados"]])


## FU-1 VOLTA 4 (30/11/2026, D-col): a cedência declarada — fora da câmara do jogo por omissão (zoom, 360°, panorama,
## câmara livre, cartão aberto) um nome à vista pode estar DESCOLADO da figura (o arranjo empurra-o para dentro pela
## borda, ou para baixo de uma caixa, em vez de o cortar ou esconder). Nunca em silêncio: cada nome à vista ou está
## colado ou tem o desvio medido (px CSS, o `offset` do Label3D no ecrã), e as contas fecham. Por omissão continua a
## exigir-se todos colados (`_nomes_todos`).
func _descolados_medidos(m: Dictionary, onde: String) -> void:
	var dv: Array = m["nomes_desvio"]
	var medidos := true
	for d in dv:
		medidos = medidos and is_finite(float(d["dx"])) and is_finite(float(d["dy"])) and (absf(float(d["dx"])) > 0.0 or absf(float(d["dy"])) > 0.0)
	_ok(m["n_nomes_colados"] + dv.size() == m["n_nomes"] and medidos,
		"%s: cada nome à vista colado à figura ou com o desvio medido — %d colados + %d descolados = %d à vista (%s)" % [
		onde, m["n_nomes_colados"], dv.size(), m["n_nomes"], _desvios(m)])
	# FU-1 VOLTA 5 (30/11/2026, FU-2): cada descolado e cada escondido identificado pela FIGURA (o id), não só pelo
	# texto — com duas figuras do mesmo nome, o relatório tem de dizer qual descolou. Os ids não se repetem.
	# FU-1 VOLTA 6 (02/12/2026, FU-2): e cada COLADO também (`colados_id`, o mesmo formato dos descolados): na mesma
	# verificação (a contagem não muda), um id por colado, sem repetir entre colados, descolados e escondidos.
	var ids := {}
	var com_id := true
	var cl: Array = m["colados_id"]
	var lista: Array = cl + dv + (m["escondidos_id"] as Array)
	for d in lista:
		var id := str(d.get("id", ""))
		com_id = com_id and id != "" and not ids.has(id) and str(d.get("nome", "")) != ""
		ids[id] = true
	_ok(com_id and cl.size() == m["n_nomes_colados"] and (m["escondidos_id"] as Array).size() == (m["nomes_escondidos"] as Array).size(),
		"%s: cada colado, cada descolado e cada escondido com o id da sua figura — %d colados + %d descolados + %d escondidos, %d ids distintos" % [
		onde, cl.size(), dv.size(), (m["escondidos_id"] as Array).size(), ids.size()])
	_medidas.append({"onde": "%s: desvios" % onde, "colados": m["n_nomes_colados"], "vistos": m["n_nomes"], "desvios": dv,
		"escondidos_id": m["escondidos_id"], "colados_id": cl})


func _desvios(m: Dictionary) -> String:
	var t: Array = []
	for d in m["nomes_desvio"]:
		t.append("«%s» [%s] (%.2f, %.2f) px CSS" % [d["nome"], d.get("id", "?"), d["dx"], d["dy"]])
	return "nenhum" if t.is_empty() else ", ".join(t)


## FU-1 volta 2: a câmara assenta (sem cabeça os quadros são muito curtos: a câmara suaviza por tempo, não por
## quadro) — salta para o alvo a cada passo, e o enquadramento das figuras (metade da falta por quadro) acaba.
func _assentar(cam) -> void:
	for i in 12:
		cam._saltar()
		await _quadros(3)


## FU-1 VOLTA 3 (30/11/2026), Parte A: o enquadramento das figuras PÁRA, venha de onde vier. O intermitente do zoom 3
## (2,78–2,79 px fora) era um ciclo: o enquadramento contava os nomes pela caixa arrumada, a câmara andava, um nome
## deixava de caber, a caixa dele sumia, o centro saltava e a câmara voltava (3–6 quadros), e o `_assentar` do teste
## (que salta para o alvo) só às vezes caía nesse ramo — dependia dos quadros de antes (o relógio). Aqui, sem saltos:
## de cada desvio de partida (o do teste ± uma grelha que inclui os que davam ciclo, sonda_zoom3_varrer.gd), a câmara
## anda sozinha QUADROS_PARAR quadros, como no jogo, e tem de estar parada nos últimos 10, com `fora` 0,00 e as contas
## dos nomes a fechar. No fim o desvio volta a ser o do teste.
const QUADROS_PARAR := 60
const PARTIDAS_PARAR := [Vector2(0.0, 0.0), Vector2(0.0, 0.25), Vector2(0.0, 0.3), Vector2(0.0, -0.3),
	Vector2(-0.3, 0.0), Vector2(-0.3, 0.25), Vector2(-0.3, 0.3), Vector2(-0.3, -0.3),
	Vector2(0.15, 0.0), Vector2(0.15, 0.25), Vector2(0.15, 0.3), Vector2(0.15, -0.3)]


func _camara_para(c: Node, onde: String) -> void:
	var a = c._arena
	var cam = a.camera
	var d_teste: Vector2 = cam.desvio_ecra
	var nao_param: Array = []
	var fora_max := 0.0
	var contas_ok := true
	for dp in PARTIDAS_PARAR:
		cam.desvio_ecra = d_teste + dp
		cam._saltar()
		var mexeu_fim := false
		var prev := Transform3D()
		var prev_o := Vector2(INF, INF)
		for q in QUADROS_PARAR:
			await process_frame
			var ca: Camera3D = a.get_viewport().get_camera_3d()
			var o := Vector2(ca.h_offset, ca.v_offset)
			if q >= QUADROS_PARAR - 10 and (ca.global_transform != prev or o != prev_o):
				mexeu_fim = true
			prev = ca.global_transform
			prev_o = o
		var m: Dictionary = c.medir_ecra()
		fora_max = maxf(fora_max, m["fora_css"])
		var n_fora := (m["nomes_escondidos"] as Array).size() + (m["nomes_fora_do_tabuleiro"] as Array).size()
		contas_ok = contas_ok and m["n_nomes"] + n_fora == m["n_nomes_total"] and (n_fora > 0) == m["aviso_nomes"]
		if mexeu_fim:
			nao_param.append("%s (desvio %s)" % [dp, cam.desvio_ecra])
	print("  PARAR %s: %d partidas, %d não pararam %s, fora máx %.4f" % [onde, PARTIDAS_PARAR.size(), nao_param.size(), nao_param, fora_max])
	_ok(nao_param.is_empty(), "%s: o enquadramento das figuras pára de %d partidas diferentes (não pararam: %s)" % [onde, PARTIDAS_PARAR.size(), nao_param])
	_ok(fora_max <= FORA_MAX_CSS and contas_ok, "%s: depois de parar, de cada partida, fora %.2f px CSS e as contas dos nomes fecham com o indicador" % [onde, fora_max])
	cam.desvio_ecra = d_teste
	await _assentar(cam)


## FU-1 VOLTA 3 (F3): os nomes das figuras desenham-se por cima de tudo o que o tabuleiro desenha por cima da relva
## (anéis e sombras de contacto dos peões, anel da vez, destaques, contornos, fogo, marcas): a prioridade de desenho
## do texto e do contorno de cada nome é maior do que a de qualquer material dessas camadas (o anel de outro peão
## passava por cima das letras: fotos 04a/08a da volta 2). Sem cabeça não há imagem: confere-se a ordem de desenho.
func _nomes_por_cima(c: Node, estado: String) -> void:
	var a = c._arena
	var camadas_max := -1000
	var qual := ""
	for mi in a.find_children("*", "GeometryInstance3D", true, false):
		if mi is Label3D:
			continue
		var mats: Array = []
		if (mi as GeometryInstance3D).material_override != null:
			mats.append((mi as GeometryInstance3D).material_override)
		if mi is MeshInstance3D and (mi as MeshInstance3D).mesh != null:
			for i in (mi as MeshInstance3D).mesh.get_surface_count():
				var sm = (mi as MeshInstance3D).get_active_material(i)
				if sm != null:
					mats.append(sm)
		for mt in mats:
			if (mt as Material).render_priority > camadas_max:
				camadas_max = (mt as Material).render_priority
				qual = str((mi as Node).get_path()).get_file()
	var nomes_min := 1000
	for no in a._nos.values():
		var l := (no as Node).get_node_or_null("Rotulo") as Label3D
		if l != null:
			nomes_min = mini(nomes_min, mini(l.render_priority, l.outline_render_priority))
	_ok(nomes_min > camadas_max, "%s: os nomes desenham-se por cima dos anéis e marcas do tabuleiro (prioridade dos nomes ≥ %d, das camadas ≤ %d: %s)" % [estado, nomes_min, camadas_max, qual])


func _ocultos(a) -> int:
	var n := 0
	for no in a._nos.values():
		var l := (no as Node).get_node("Rotulo") as Label3D
		if l.has_meta("nome_oculto_por_caixa"):
			n += 1
	return n


## FU-1: a cabeça da caixa — «Ordem de turnos» e «Modo iniciativa» com intervalo (≥ 0,5 letra), sem se tocarem, e
## tudo (glifos incluídos) dentro da caixa.
func _cabeca_caixa(c: Node, estado: String) -> void:
	var titulo := c._caixa.find_child("Titulo", true, false) as Label
	var botao := c._caixa.find_child("ModoIniciativa", true, false) as Button
	if titulo == null or botao == null or not botao.visible:
		_ok(false, "%s: a cabeça da caixa tem o título e o «Modo iniciativa»" % estado)
		return
	var rt: Rect2 = c._glifos(titulo, titulo.text, titulo.get_theme_font_size("font_size"))
	var rb: Rect2 = botao.get_global_rect()
	var gb: Rect2 = c._glifos(botao, botao.text, botao.get_theme_font_size("font_size"))
	var rc: Rect2 = c._caixa.get_global_rect()
	var folga := rb.position.x - rt.end.x
	var letra := float(titulo.get_theme_font_size("font_size"))
	_ok(folga >= letra * 0.5, "%s: «Ordem de turnos» e «Modo iniciativa» com intervalo (%.0f u, ≥ %.0f)" % [estado, folga, letra * 0.5])
	_ok(rc.encloses(rt) and rc.encloses(rb) and rb.encloses(gb),
		"%s: a cabeça cabe na caixa e o texto do botão no botão (caixa %s, título %s, botão %s, texto %s)" % [estado, rc, rt, rb, gb])


## R10 (FU-1 volta 2): as margens da FU-2 têm guarda — a folha com 4 px CSS por dentro de cada lado (o conteúdo não
## encosta às bordas do ecrã) e as listas que rolam com 6 px CSS à direita (onde a barra se desenha). Medidas na
## geometria (onde o conteúdo começa e acaba), não só no valor do estilo: uma mutação que as reverta chumba aqui.
func _margens(c: Node, p := "") -> void:
	var k: float = c.get_viewport().get_final_transform().get_scale().y / 3.0
	var fr: Rect2 = c._folha.get_global_rect()
	var cr: Rect2 = c._colunas.get_global_rect()
	var esq := (cr.position.x - fr.position.x) * k
	var dir := (fr.end.x - cr.end.x) * k
	_medidas.append({"onde": p + "R10: margens da folha", "esq_css": esq, "dir_css": dir})
	_ok(esq >= 4.0 - 0.01 and dir >= 4.0 - 0.01, p + "R10: a folha com ≥ 4 px CSS por dentro de cada lado (%.2f / %.2f)" % [esq, dir])
	var listas := 0
	var piores: Array = []
	for no in c._folha.find_children("*", "ScrollContainer", true, false):
		var sc := no as ScrollContainer
		if not sc.is_visible_in_tree() or sc.get_child_count() == 0:
			continue
		var dentro := sc.get_child(0) as Control
		if dentro == null:
			continue
		listas += 1
		var folga := (sc.get_global_rect().end.x - dentro.get_global_rect().end.x) * k
		if folga < 6.0 - 0.01:
			piores.append("%s %.2f" % [sc.name, folga])
	# R1 (FU-1 volta 2): os botões dentro das listas que rolam deixam o dedo rolar a lista (PASS, não STOP).
	var parados: Array = []
	var n_botoes := 0
	for no in c._folha.find_children("*", "ScrollContainer", true, false):
		for b in (no as Node).find_children("*", "BaseButton", true, false):
			n_botoes += 1
			if (b as Control).mouse_filter == Control.MOUSE_FILTER_STOP:
				parados.append(str(b.name))
	_ok(n_botoes > 0 and parados.is_empty(), p + "R1: os %d botões das listas que rolam deixam o dedo rolar a lista (a parar o toque: %s)" % [n_botoes, parados])
	_ok(listas > 0 and piores.is_empty(), p + "R10: as listas que rolam acabam ≥ 6 px CSS antes da borda direita (%d listas; abaixo: %s)" % [listas, piores])


## FU-2: a fila da aba Mesa — o «Procurar» inteiro, com folga de cada lado, dentro da aba (a que rola).
func _fila_mesa(c: Node, p := "") -> void:
	for i in c._abas.get_tab_count():
		if c._abas.get_tab_control(i).name == "Mesa":
			c._abas.current_tab = i
	await _criterio(c, "%saba Mesa (a fila de procurar)" % p)
	var b := c._aba_mesa.find_child("Procurar", true, false) as Button
	var rolar := c._abas.get_current_tab_control() as Control
	var tam := b.get_theme_font_size("font_size")
	var g: Rect2 = c._glifos(b, b.text, tam)
	var rb := b.get_global_rect()
	var vis := rolar.get_global_rect()
	var k: float = c.get_viewport().get_final_transform().get_scale().y / 3.0
	var esq := (g.position.x - rb.position.x) * k
	var dir := (rb.end.x - g.end.x) * k
	print("  MEDIDA «Procurar»: botão %s, texto %s, folga %.2f / %.2f px CSS, aba à vista até %.2f px CSS" % [
		rb, g, esq, dir, vis.end.x * k])
	_medidas.append({"onde": "%saba Mesa: «Procurar»" % p, "botao_css": [rb.position.x * k, rb.size.x * k], "texto_css": [g.position.x * k, g.size.x * k],
		"folga_css": [esq, dir], "aba_fim_css": vis.end.x * k})
	_ok(esq >= float(tam) * k * 0.4 and dir >= float(tam) * k * 0.4,
		p + "«Procurar» com folga de cada lado (%.2f / %.2f px CSS, ≥ %.2f)" % [esq, dir, float(tam) * k * 0.4])
	_ok(rb.end.x <= vis.end.x + 0.01, p + "«Procurar» inteiro dentro da aba (acaba em %.2f de %.2f px CSS)" % [rb.end.x * k, vis.end.x * k])
	c._abas.current_tab = 0


## FU-9: o menu «Gráficos» (aba Sala) aberto e medido: linhas com ≥ 44 px CSS, letra ≥ 13 px CSS, dentro do ecrã.
func _menu_graficos(c: Node, p := "") -> void:
	for i in c._abas.get_tab_count():
		if c._abas.get_tab_control(i).name == "Sala":
			c._abas.current_tab = i
	await _quadros(2)
	var g := c._graficos as OptionButton
	g.show_popup()
	await _quadros(4)
	var pm := g.get_popup()
	var k: float = c.get_viewport().get_final_transform().get_scale().y / 3.0
	var n := pm.item_count
	var fonte := pm.get_theme_font_size("font_size")
	var sb := pm.get_theme_stylebox("panel")
	var margens := (sb.get_margin(SIDE_TOP) + sb.get_margin(SIDE_BOTTOM)) if sb != null else 0.0
	# A janela do menu está embutida no ecrã: posição e tamanho vêm nas unidades do ecrã que a embute (as mesmas dos
	# controlos: 1920 de largo em retrato), tal como a letra — tudo × k dá px CSS.
	var px_css := k
	var linha_css := (float(pm.size.y) - margens) / maxf(1.0, float(n)) * px_css
	var letra_css := float(fonte) * k
	var r := Rect2(Vector2(pm.position), Vector2(pm.size))
	var ecra: Rect2 = c.get_viewport().get_visible_rect()
	print("  MEDIDA menu «Gráficos»: %d linhas, janela %s u (%s px CSS), linha %.2f px CSS, letra %d u = %.2f px CSS, v_separation %d" % [
		n, r, Rect2(r.position * px_css, r.size * px_css), linha_css, fonte, letra_css, pm.get_theme_constant("v_separation")])
	_medidas.append({"onde": p + "menu «Gráficos» aberto", "linhas": n, "janela_css": [r.position.x * px_css, r.position.y * px_css, r.size.x * px_css, r.size.y * px_css],
		"linha_css": linha_css, "letra_css": letra_css})
	_ok(pm.visible and n >= 2, p + "o menu «Gráficos» abre (%d linhas)" % n)
	_ok(linha_css >= TOQUE_MIN_CSS, p + "menu «Gráficos»: cada linha com ≥ 44 px CSS (%.2f)" % linha_css)
	_ok(letra_css >= TEXTO_MIN_CSS, p + "menu «Gráficos»: letra ≥ 13 px CSS (%.2f)" % letra_css)
	_ok(ecra.encloses(r), p + "menu «Gráficos»: dentro do ecrã (%s em %s)" % [r, ecra])
	# R2 (FU-1 volta 2): com margem na borda de baixo (antes acabava exactamente nela: 0 px).
	var folga_baixo := (ecra.end.y - r.end.y) * px_css
	_medidas.append({"onde": p + "menu «Gráficos»: folga à borda de baixo", "folga_css": folga_baixo})
	_ok(folga_baixo >= c.MARGEM_MENU_CSS - 0.5, p + "menu «Gráficos»: %.2f px CSS de folga à borda de baixo (≥ %.0f)" % [folga_baixo, c.MARGEM_MENU_CSS])
	pm.hide()
	await _quadros(2)
	c._abas.current_tab = 0


## FU-11: um título de aba mudado durante o jogo não volta ao velho no arranjo seguinte.
func _titulo_mudado(c: Node) -> void:
	var i := -1
	for j in c._abas.get_tab_count():
		if c._abas.get_tab_control(j).name == "Sala":
			i = j
	c._abas.set_tab_title(i, "Sala nova")
	c._ao_redimensionar()
	await _quadros(3)
	var t: String = c._abas.get_tab_title(i)
	_ok(t.replace(" ", "").strip_edges() == "Sala nova", "um título mudado durante o jogo fica («%s»)" % t)
	c._abas.set_tab_title(i, "Sala")
	c._ao_redimensionar()
	await _quadros(3)
	t = c._abas.get_tab_title(i)
	_ok(t.replace(" ", "").strip_edges() == "Sala" and t.length() > 4, "e voltar ao de antes também, com a folga do dedo («%s»)" % t)


## FU-11: retrato → paisagem → retrato volta ao mesmo arranjo do retrato.
func _ida_e_volta(c: Node) -> void:
	c._ao_redimensionar()
	await _quadros(4)
	await _assentar(c._arena.camera)
	var antes := _arranjo(c)
	await _tamanho(Vector2i(1920, 1080))
	c._ao_redimensionar()
	await _quadros(4)
	_ok(not c.retrato_web and c._folha.position.y == 0.0, "ida e volta: em paisagem, a folha à direita")
	# ORDEM PAISAGEM: em paisagem na web a caixa fica na faixa da folha (~360 px CSS, como no retrato): o «modo» fica
	# por baixo da cabeça, como no retrato (antes da ordem voltava à cabeça: a paisagem tinha o arranjo de fora da web).
	var modo := c._caixa.find_child("Modo", true, false) as Label
	_ok(modo.get_parent().name != "Cabeca" and c.web_css, "ida e volta: em paisagem na web, o «modo» fica por baixo da cabeça da caixa")
	await _tamanho(Vector2i(1080, 1920))
	c._ao_redimensionar()
	await _quadros(4)
	await _assentar(c._arena.camera)
	var depois := _arranjo(c)
	_ok(_mesmo_arranjo(antes, depois), "retrato → paisagem → retrato: o mesmo arranjo (%s / %s)" % [antes, depois])
	await _criterio(c, "retrato depois de paisagem")


## R9 (FU-1 volta 2): o mesmo arranjo com tolerância nos números (as letras a ±0,01 px CSS), não igualdade exacta de
## floats; o resto (títulos, folha, tabuleiro, letra, a cabeça da caixa) igual.
const TOL_ARRANJO_CSS := 0.01


func _mesmo_arranjo(a: Dictionary, b: Dictionary) -> bool:
	for chave in a.keys():
		if a[chave] is float:
			if absf(float(a[chave]) - float(b.get(chave, INF))) > TOL_ARRANJO_CSS:
				return false
		elif a[chave] != b.get(chave):
			return false
	return a.size() == b.size()


func _arranjo(c: Node) -> Dictionary:
	var titulos: Array = []
	for i in c._abas.get_tab_count():
		titulos.append(c._abas.get_tab_title(i))
	var m: Dictionary = c.medir_ecra()
	var modo := c._caixa.find_child("Modo", true, false) as Label
	return {"retrato": c.retrato_web, "fonte": c._fonte, "folha": m["folha"], "tabuleiro": m["tabuleiro"], "titulos": titulos,
		"texto_min": snappedf(m["texto_min_css"], 0.0001), "toque_min": snappedf(m["toque_min_css"], 0.0001),
		"modo_na_cabeca": modo.get_parent().name == "Cabeca", "separacao": (c._caixa.find_child("Cabeca", true, false) as Control).get_theme_constant("separation")}


func _fim() -> void:
	print("")
	print("%d de %d verificações passaram." % [_total - _falhas, _total])
	quit(1 if _falhas > 0 else 0)
