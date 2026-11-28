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
## - em paisagem (1920×1080, DPR 3) e fora da web (dpr 0) o ecrã fica como antes: folha à direita, a letra de sempre.
## Código de saída 0 se tudo passa, 1 se algo falha.

const CENA := "res://cenas/mestre/mestre.tscn"
const TEXTO_MIN_CSS := 13.0
const TOQUE_MIN_CSS := 44.0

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
	var m: Dictionary = c.medir_ecra()
	_medidas.append({"onde": onde, "medida": m})
	print("  MEDIDA %s: texto mín %.1f px CSS (%s), toque mín %.1f px CSS (%s), %d textos, %d toques, folha %s, tabuleiro %s" % [
		onde, m["texto_min_css"], m["texto_min_no"], m["toque_min_css"], m["toque_min_no"], m["n_textos"], m["n_toques"],
		m["folha"], m["tabuleiro"]])
	_ok(m["n_textos"] > 0 and m["texto_min_css"] >= TEXTO_MIN_CSS,
		"%s: nenhum texto abaixo de %d px CSS (menor %.1f: %s)" % [onde, TEXTO_MIN_CSS, m["texto_min_css"], m["texto_min_no"]])
	_ok(m["n_toques"] > 0 and m["toque_min_css"] >= TOQUE_MIN_CSS - 0.01,
		"%s: botões/abas/campos com ≥ %d px CSS (menor %.1f: %s)" % [onde, TOQUE_MIN_CSS, m["toque_min_css"], m["toque_min_no"]])
	_ok(m["fora_css"] <= 0.5, "%s: nada passa da borda do ecrã (%.1f px CSS fora: %s)" % [onde, m["fora_css"], m["fora_no"]])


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
	c._aviso_entendido()
	_receber(fx["mestre"]["vista"])
	await _quadros(3)
	var m: Dictionary = c.medir_ecra()
	var folha: Array = m["folha"]
	var tab: Array = m["tabuleiro"]
	_ok(folha[2] >= 360 * 0.95, "a folha usa a largura do ecrã: %d de 360 px CSS (antes ~197)" % folha[2])
	_ok(tab[1] + tab[3] <= folha[1] + 1, "o tabuleiro fica em cima e a folha por baixo, sem se taparem (%s / %s)" % [tab, folha])
	_ok(tab[3] >= 640 * 0.25, "o tabuleiro continua a ver-se: %d px CSS de altura" % tab[3])
	var abas: TabContainer = c._abas
	var barra := abas.get_tab_bar()
	var k: float = c.get_viewport().get_final_transform().get_scale().y / 3.0
	_ok(barra.get_minimum_size().x * k <= folha[2], "as 6 abas cabem na largura (%.0f de %d px CSS)" % [barra.get_minimum_size().x * k, folha[2]])
	for i in abas.get_tab_count():
		abas.current_tab = i
		await _criterio(c, "aba «%s»" % abas.get_tab_title(i))
	abas.current_tab = 0
	for tipo in (fx["mestre"]["cartoes"] as Dictionary).keys():
		_receber(fx["mestre"]["cartoes"][tipo])
		await _quadros(2)
		await _criterio(c, "cartão «%s»" % tipo)
	if c._escolha != null:
		c._abrir_escolha()
		await _quadros(2)
		await _criterio(c, "«Escolher outra» aberto")
		c._fechar_escolha()
	c.ligar_caixa(true)
	await _quadros(2)
	if c._caixa.visible:
		await _criterio(c, "caixa da ordem ligada")
		var rc := Rect2(c._caixa.position, c._caixa.size)
		var rt := Rect2(c._tabuleiro.position, c._tabuleiro.size)
		_ok(rt.encloses(rc), "a caixa da ordem fica dentro do tabuleiro, sem tapar a folha (%s em %s)" % [rc, rt])
		var modo := c._caixa.find_child("Modo", true, false) as Label
		_ok(modo.size.x >= rt.size.x * 0.5, "o «modo» da caixa lê-se em linhas largas (%.0f de %.0f u)" % [modo.size.x, rt.size.x])
	else:
		_ok(false, "a caixa da ordem devia ver-se no combate da fixture")
	c._alternar_folha()
	await _criterio(c, "folha encolhida")
	m = c.medir_ecra()
	_ok(m["tabuleiro"][3] > tab[3], "encolhida, o tabuleiro cresce (%d → %d px CSS)" % [tab[3], m["tabuleiro"][3]])
	c._alternar_folha()

	print("== paisagem na web (1920×1080, DPR 3): o ecrã fica como antes ==")
	await _tamanho(Vector2i(1920, 1080))
	c._ao_redimensionar()
	await _quadros(4)
	# Em unidades do ecrã (a medida em px CSS dividiria por DPR diferentes).
	var web_paisagem := {"folha": Rect2(c._folha.position, c._folha.size), "tabuleiro": Rect2(c._tabuleiro.position, c._tabuleiro.size)}
	var fonte_web_paisagem: int = c._fonte
	var titulos_web: Array = []
	for i in c._abas.get_tab_count():
		titulos_web.append(c._abas.get_tab_title(i))
	_ok(not c.retrato_web, "em paisagem não é o arranjo de retrato")
	c.queue_free()
	await _quadros(2)
	var n := await _abrir(0.0)
	_receber(fx["mestre"]["vista"])
	await _quadros(3)
	n._ao_redimensionar()
	await _quadros(4)
	var nativo := {"folha": Rect2(n._folha.position, n._folha.size), "tabuleiro": Rect2(n._tabuleiro.position, n._tabuleiro.size)}
	var titulos: Array = []
	for i in n._abas.get_tab_count():
		titulos.append(n._abas.get_tab_title(i))
	_ok(titulos_web == titulos, "paisagem na web: os títulos das abas de sempre (%s)" % [titulos_web])
	_ok(fonte_web_paisagem == n._fonte, "paisagem na web: a mesma letra de antes (%d = %d)" % [fonte_web_paisagem, n._fonte])
	_ok(web_paisagem["folha"] == nativo["folha"] and web_paisagem["tabuleiro"] == nativo["tabuleiro"],
		"paisagem na web: folha à direita e tabuleiro iguais aos de fora da web (%s / %s)" % [web_paisagem["folha"], nativo["folha"]])

	print("== fora da web em retrato (Windows/Android/testes, dpr 0): o arranjo de sempre ==")
	await _tamanho(Vector2i(1080, 1920))
	n._ao_redimensionar()
	await _quadros(4)
	_ok(not n.retrato_web, "sem web não há arranjo de retrato")
	_ok(not n._colunas.vertical and n._folha.position.y == 0.0, "a folha continua à direita, em coluna")
	n.queue_free()
	await _quadros(2)
	root.size = Vector2i(1920, 1080)
	var saida := OS.get_environment("MEDIDAS_ECRA_MESTRE")
	if saida != "":
		var f := FileAccess.open(saida, FileAccess.WRITE)
		f.store_string(JSON.stringify(_medidas, " ") + "\n")
		f.close()
	_fim()


func _fim() -> void:
	print("")
	print("%d de %d verificações passaram." % [_total - _falhas, _total])
	quit(1 if _falhas > 0 else 0)
