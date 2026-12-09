extends Control
## Plano 2, F3 item 5 (ordem F3 núcleo, item 3): o CONTADOR DE VANTAGEM/DESVANTAGEM — DESENHO-CONTADOR-VD-v2.md.
##
## - Uma caixinha: em cima a palavra (NEUTRO · VANTAGEM · DESVANTAGEM), em baixo o número sem sinal, «um pouquinho
##   grandezinho» (§1.1). Verde #46C96A / vermelho #FF5347 / pergaminho sem cor no neutro (§1.2, §1.3), sobre o fundo
##   DENSO (EM-VD-10) com a borda de ouro de 1 px. A palavra nunca encolhe: a caixa cresce (§1.1).
## - O número e as fontes vêm do servidor (`vd`: snapshot/estado da própria em repouso; opção de ataque em declaração),
##   da MESMA conta que vai ao motor (§7.1). A caixa não soma nada: escreve `estado`, `numero`, `fontes`, `anula`.
## - O painel do porquê (§5): abre com o rato por cima / um toque na caixa; fecha ao sair / outro toque / toque fora,
##   e sempre que o HUD chama `fechar()` (ela age, a vez muda, muda o modo). Largura ≤ 280 px (ou ecrã − 20), base 8 px
##   acima da caixa, nunca passa da linha do meio do ecrã (rola por dentro) — §5.1, EM-VD-12.
## - Ao mudar de valor: um realce único de ~250 ms (§1.5). Sem animação contínua.

## As palavras do mundo e as cores: a tabela única de apresentação.
const Apresentacao := preload("res://dados/apresentacao.gd")
const TOQUE_MAX_EM_LETRAS := 1.5
## §5.1 / EM-VD-12: «no máximo 280 px» foi medido no protótipo, com letra de ~14 px — 20 letras. A HUD do Godot tem
## letra maior (22 unidades a 1920×1080): o tecto fica nas mesmas 20 letras da letra do painel (desvio registado no
## ESTADO da ordem F3). Nunca mais largo que o ecrã − 20.
const LARGURA_PAINEL_EM_LETRAS := 20.0

## O painel abriu/fechou (o HUD não precisa de nada, mas os testes e as provas sim).
signal painel_mudou(aberto: bool)

var _caixa: PanelContainer
var _palavra: Label
var _numero: Label
var _painel: PanelContainer
var _painel_texto: VBoxContainer
var _rolagem: ScrollContainer
var _fonte := 16
var _sobre := false
var _aberto_toque := false
var _toque_em := Vector2.INF
var _realce: Tween

## O que a caixa mostra agora (para os testes e as provas): {estado, numero, modo, fontes, linhas_painel}.
var vd: Dictionary = {}
## "repouso" (só o estado dela) ou "declaracao" (contra um alvo marcado) — §4.2.
var modo := "repouso"


func _init() -> void:
	name = "ContadorVD"
	mouse_filter = Control.MOUSE_FILTER_STOP
	# A caixa e o painel são IRMÃOS dentro deste Control (o painel não entra na medida da caixa).
	_caixa = PanelContainer.new()
	_caixa.name = "Caixa"
	_caixa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_caixa.add_theme_stylebox_override("panel", _estilo(10.0))
	add_child(_caixa)
	_caixa.minimum_size_changed.connect(update_minimum_size)
	var caixa := VBoxContainer.new()
	caixa.alignment = BoxContainer.ALIGNMENT_CENTER
	caixa.add_theme_constant_override("separation", 0)
	caixa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_caixa.add_child(caixa)
	_palavra = Label.new()
	_palavra.name = "Palavra"
	_palavra.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_palavra.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caixa.add_child(_palavra)
	_numero = Label.new()
	_numero.name = "Numero"
	_numero.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_numero.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caixa.add_child(_numero)

	# O painel: fora do fluxo da caixa (top_level), por cima da ficha (§2, camadas: caixa 20 < ficha 25 < painel 26).
	_painel = PanelContainer.new()
	_painel.name = "PainelVD"
	_painel.top_level = true
	_painel.z_index = 6
	_painel.visible = false
	_painel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_painel.add_theme_stylebox_override("panel", _estilo(10.0))
	_rolagem = ScrollContainer.new()
	_rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_rolagem.mouse_filter = Control.MOUSE_FILTER_PASS
	_painel.add_child(_rolagem)
	_painel_texto = VBoxContainer.new()
	_painel_texto.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_painel_texto.add_theme_constant_override("separation", 4)
	_rolagem.add_child(_painel_texto)
	add_child(_painel)
	mostrar({}, "repouso")


func _estilo(raio: float) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Apresentacao.COR_VD_FUNDO
	sb.border_color = Apresentacao.COR_VD_MOLDURA
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(int(raio))
	sb.content_margin_left = 10.0
	sb.content_margin_right = 10.0
	sb.content_margin_top = 6.0
	sb.content_margin_bottom = 6.0
	return sb


## A letra do HUD: a palavra a ~0,8 da letra (os rótulos), o número a ~2 vezes (26–30 px no desenho base).
func ajustar(fonte: int) -> void:
	_fonte = maxi(fonte, 8)
	_palavra.add_theme_font_size_override("font_size", maxi(1, int(round(_fonte * 0.8))))
	_palavra.add_theme_constant_override("outline_size", 0)
	_numero.add_theme_font_size_override("font_size", maxi(1, int(round(_fonte * 2.0))))
	_caixa.custom_minimum_size = Vector2(maxf(44.0, _fonte * 2.75), maxf(44.0, _fonte * 2.75))  # alvo de toque ≥ 44 px (§1.1)
	_pintar()
	update_minimum_size()


## A medida deste Control é a da caixa (o painel vive por cima, fora da medida).
func _get_minimum_size() -> Vector2:
	return _caixa.get_combined_minimum_size() if _caixa != null else Vector2.ZERO


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED and _caixa != null:
		_caixa.position = Vector2.ZERO
		_caixa.size = size
	elif what == NOTIFICATION_VISIBILITY_CHANGED and not is_visible_in_tree():
		fechar()  # §8: escondida a caixa, o painel não fica órfão


## O que o servidor mandou (`vd`) e o modo. `vd` vazio (servidor antigo, ou ainda sem snapshot) = NEUTRO 0.
func mostrar(novo: Dictionary, novo_modo: String) -> void:
	var antes := "%s|%s" % [vd.get("estado", ""), vd.get("numero", "")]
	var modo_antes := modo
	vd = novo.duplicate(true) if novo is Dictionary else {}
	modo = novo_modo
	_pintar()
	if modo != modo_antes and painel_aberto():
		fechar()  # §5.1: nunca a explicar uma conta velha
	elif painel_aberto():
		_encher_painel()
	if antes != "%s|%s" % [vd.get("estado", ""), vd.get("numero", "")] and is_inside_tree():
		_realcar()


func estado_mostrado() -> String:
	var e = vd.get("estado")
	return e if e is String and e in ["neutro", "vantagem", "desvantagem"] else "neutro"


func numero_mostrado() -> int:
	var n = vd.get("numero")
	return int(n) if (n is int or n is float) and n >= 0 else 0


func cor_do_estado() -> Color:
	match estado_mostrado():
		"vantagem":
			return Apresentacao.COR_VD_VANTAGEM
		"desvantagem":
			return Apresentacao.COR_VD_DESVANTAGEM
	return Apresentacao.COR_VD_NEUTRO


func _pintar() -> void:
	var cor := cor_do_estado()
	_palavra.text = estado_mostrado().to_upper()
	_numero.text = str(numero_mostrado())
	_palavra.add_theme_color_override("font_color", cor)
	_numero.add_theme_color_override("font_color", cor)


func _realcar() -> void:
	if _realce != null and _realce.is_valid():
		_realce.kill()
	pivot_offset = size * 0.5
	scale = Vector2.ONE
	_realce = create_tween()
	_realce.tween_property(self, "scale", Vector2(1.08, 1.08), 0.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_realce.tween_property(self, "scale", Vector2.ONE, 0.15).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)


# ---------------------------------------------------------------- o painel do porquê (§5)

## A letra do painel: a dos rótulos da HUD (~0,82 da letra).
func fonte_painel() -> int:
	return maxi(8, int(round(_fonte * 0.82)))


func painel_aberto() -> bool:
	return _painel.visible


## As linhas do painel (§5.2), só com o que veio do servidor: as fontes, a anulação e o «Fica».
func linhas_painel() -> Array[String]:
	var linhas: Array[String] = []
	linhas.append("%s %d" % [estado_mostrado().to_upper(), numero_mostrado()])
	var fontes = vd.get("fontes")
	if fontes is Array:
		for f in fontes:
			if not (f is Dictionary):
				continue
			var nome: String = Apresentacao.TEXTO_FONTES_VD.get(str(f.get("fonte")), "")
			var niveis = f.get("niveis")
			if nome == "" or not (niveis is int or niveis is float):
				continue
			linhas.append("— %s · %s %d" % [nome, "Vantagem" if f.get("lado") == "vantagem" else "Desvantagem", int(niveis)])
	var anula = vd.get("anula")
	if (anula is int or anula is float) and int(anula) > 0:
		linhas.append("— a Vantagem %d anula %d da Desvantagem %d" % [int(vd.get("vantagem", 0)), int(anula), int(vd.get("desvantagem", 0))])
	linhas.append("— Fica: %s %d" % [estado_mostrado().capitalize(), numero_mostrado()])
	if modo == "repouso":
		# §5.2: a linha honesta do repouso, em palavras do mundo.
		linhas.append("O flanco, a altura e o que estiver no caminho contam quando você escolher um alvo.")
	return linhas


func _encher_painel() -> void:
	for n in _painel_texto.get_children():
		n.queue_free()
	var linhas := linhas_painel()
	for i in linhas.size():
		var l := Label.new()
		l.text = linhas[i]
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.add_theme_font_size_override("font_size", fonte_painel())
		var cor := Apresentacao.COR_VD_NEUTRO
		if i == 0 or linhas[i].begins_with("— Fica"):
			cor = cor_do_estado()  # a palavra e a cor da caixa na primeira e na última linha (§5.2)
		l.add_theme_color_override("font_color", cor)
		_painel_texto.add_child(l)
	_posicionar_painel()


## §5.1 / EM-VD-12: largura ≤ 280 px (ecrã estreito: ecrã − 20); a base 8 px acima da caixa; alinhado à esquerda da
## caixa, para dentro só o preciso; nunca cruza a linha do meio do ecrã (o resto rola por dentro). Em unidades do HUD.
func _posicionar_painel() -> void:
	if not is_inside_tree():
		return
	var ecra := get_viewport_rect().size
	var largura := minf(LARGURA_PAINEL_EM_LETRAS * float(fonte_painel()), ecra.x - 20.0)
	var caixa := get_global_rect()
	var base := caixa.position.y - 8.0
	var topo_max := ecra.y * 0.5  # a linha do meio do ecrã: o painel nunca a cruza
	_rolagem.custom_minimum_size = Vector2(largura - 20.0, 0.0)
	var alto_conteudo := _painel_texto.get_combined_minimum_size().y + 12.0
	var alto := minf(alto_conteudo, maxf(float(_fonte) * 2.0, base - topo_max))
	_rolagem.custom_minimum_size = Vector2(largura - 20.0, alto - 12.0)
	_painel.custom_minimum_size = Vector2(largura, alto)
	_painel.size = Vector2(largura, alto)
	var x := clampf(caixa.position.x, 10.0, maxf(10.0, ecra.x - 10.0 - largura))
	_painel.global_position = Vector2(x, base - alto)


## O rectângulo do painel no ecrã (para as provas da geometria, §5.1).
func rect_painel() -> Rect2:
	return _painel.get_global_rect() if _painel.visible else Rect2()


func abrir() -> void:
	if _painel.visible:
		return
	_painel.visible = true
	_encher_painel()
	painel_mudou.emit(true)


func fechar() -> void:
	_sobre = false
	_aberto_toque = false
	if not _painel.visible:
		return
	_painel.visible = false
	painel_mudou.emit(false)


## O rato por cima (para as provas e os testes, além do rato a sério).
func definir_sobre(dentro: bool) -> void:
	if dentro == _sobre:
		return
	_sobre = dentro
	_aplicar()


## Um toque na caixa (aparelhos de toque): abre; outro toque fecha.
func alternar_toque() -> void:
	_aberto_toque = not _aberto_toque
	_aplicar()


func _aplicar() -> void:
	if (_sobre or _aberto_toque) and visible:
		abrir()
	else:
		fechar()


func _contem(ev: InputEvent) -> bool:
	var l := make_input_local(ev)
	var p := Vector2.INF
	if l is InputEventMouse:
		p = (l as InputEventMouse).position
	elif l is InputEventScreenTouch:
		p = (l as InputEventScreenTouch).position
	return Rect2(Vector2.ZERO, size).has_point(p)


## Como a caixa da ordem (caixa_ordem.gd): o rato a sério abre ao passar; o toque abre/fecha; um toque fora fecha.
## Não consome nada: o tabuleiro continua a receber o que não é dela.
func _input(ev: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if ev is InputEventMouseMotion and ev.device != InputEvent.DEVICE_ID_EMULATION:
		definir_sobre(_contem(ev))
	elif ev is InputEventScreenTouch:
		var t := ev as InputEventScreenTouch
		var dentro := _contem(t)
		if t.pressed:
			_toque_em = t.position if dentro else Vector2.INF
			if not dentro and _aberto_toque:
				_aberto_toque = false
				_aplicar()
		else:
			var tocou := _toque_em != Vector2.INF and dentro and t.position.distance_to(_toque_em) <= float(_fonte) * TOQUE_MAX_EM_LETRAS
			_toque_em = Vector2.INF
			if tocou:
				alternar_toque()

