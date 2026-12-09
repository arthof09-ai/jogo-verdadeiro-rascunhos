extends SceneTree
## FU-A da VC15 — mede o intervalo entre o nome da vez (cartão deitado) e «A ordem forma-se…» no estado inicial do
## Mestre em retrato na web (360×640 CSS, DPR 3, fixture do servidor: ordem vazia, com vezId). Com `--foto`, corre
## COM render e tira a foto. Não é teste; não se comete no código do cliente (vive em provas/vc15-fu-a/).
##   godot [--headless] --path rascunhos/cliente -s <este ficheiro> -- --saida=<pasta> [--foto]

const CENA := "res://cenas/mestre/mestre.tscn"
var _saida := "user://"
var _foto := false
var _rede: Node


func _init() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--saida="):
			_saida = a.trim_prefix("--saida=")
		elif a == "--foto":
			_foto = true
	process_frame.connect(_correr, CONNECT_ONE_SHOT)


func _quadros(n: int) -> void:
	for i in n:
		await process_frame


## A caixa dos glifos de uma Label (unidades do ecrã, globais): cada linha com a largura do texto dela.
static func _glifos(l: Label) -> Rect2:
	var f := l.get_theme_font("font")
	var fs := l.get_theme_font_size("font_size")
	var est := l.get_theme_stylebox("normal")
	var esq := est.get_margin(SIDE_LEFT) if est != null else 0.0
	var dir := est.get_margin(SIDE_RIGHT) if est != null else 0.0
	var util := l.size.x - esq - dir
	var linhas: PackedStringArray = []
	if l.autowrap_mode == TextServer.AUTOWRAP_OFF:
		linhas = l.text.split("\n")
	else:
		for i in l.get_line_count():
			linhas.append("")  # medido abaixo pela TextParagraph
	var r := Rect2()
	var par := TextParagraph.new()
	par.add_string(l.text, f, fs)
	par.width = util if l.autowrap_mode != TextServer.AUTOWRAP_OFF else -1.0
	par.break_flags = TextServer.BREAK_MANDATORY | (TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE if l.autowrap_mode != TextServer.AUTOWRAP_OFF else 0)
	var x0 := INF
	var x1 := -INF
	for i in par.get_line_count():
		var w := par.get_line_width(i)
		var x := esq
		if l.horizontal_alignment == HORIZONTAL_ALIGNMENT_CENTER:
			x = esq + (util - w) / 2.0
		elif l.horizontal_alignment == HORIZONTAL_ALIGNMENT_RIGHT:
			x = esq + util - w
		x0 = minf(x0, x)
		x1 = maxf(x1, x + w)
	r.position = l.global_position + Vector2(x0, 0.0)
	r.size = Vector2(x1 - x0, l.size.y)
	return r


func _medir(c, onde: String) -> void:
	var k: float = c._px_css
	var caixa = c._caixa
	var nome := caixa.find_child("NomeActiva", true, false) as Label
	var vazia := caixa.find_child("Vazia", true, false) as Label
	var gn := _glifos(nome)
	var gv := _glifos(vazia)
	var intervalo := (gv.position.x - gn.end.x) * k
	var caixa_r := Rect2(caixa.global_position, caixa.size)
	print("GEOMETRIA-FU-A %s: nome «%s» glifos [%.2f..%.2f] px CSS, vazia «%s» glifos [%.2f..%.2f] px CSS (%d linhas, rótulo [%.2f..%.2f]), INTERVALO %.2f px CSS; caixa [%.2f, %.2f, %.2f, %.2f] px CSS, faixa %.2f px CSS, tabuleiro %s px CSS, vez %s" % [
		onde, nome.text.replace("\n", " / "), gn.position.x * k, gn.end.x * k,
		vazia.text, gv.position.x * k, gv.end.x * k, vazia.get_line_count(), vazia.global_position.x * k, (vazia.global_position.x + vazia.size.x) * k,
		intervalo, caixa_r.position.x * k, caixa_r.position.y * k, caixa_r.size.x * k, caixa_r.size.y * k,
		(caixa.tamanho_compacto().y) * k, c._tabuleiro.size * k, caixa.vez_mostrada])


func _correr() -> void:
	_rede = root.get_node("Rede")
	var p := ProjectSettings.globalize_path("res://").path_join("../servidor/dados-exemplo/mesa-mestre.json")
	var fx = JSON.parse_string(FileAccess.get_file_as_string(p))
	_rede.persistir = false
	_rede._room_id = "sala-teste"
	_rede.papel = "mestre"
	root.size = Vector2i(1080, 1920)
	await _quadros(2)
	_rede.ultima_vista_mestre = {}
	_rede.cartao_ativo = {}
	var c = (load(CENA) as PackedScene).instantiate()
	c.dpr_web = 3.0
	c.enviar_fn = func(_t, _c, _r): return "cmd-teste"
	c.pedir_vista_fn = func(): pass
	root.add_child(c)
	await _quadros(4)
	c._aviso_entendido()
	_rede._ao_receber(JSON.stringify(fx["mestre"]["vista"]))
	c.ligar_caixa(true)
	await _quadros(4)
	c._ao_redimensionar()
	await _quadros(4)
	_medir(c, "estado inicial (ordem vazia, vezId), caixa ligada")
	if _foto:
		await _quadros(30)
		await RenderingServer.frame_post_draw
		var img := root.get_texture().get_image()
		img.save_png(_saida.path_join("retrato-estado-inicial.png"))
		# recorte da faixa da caixa, ampliado, para o olho
		var caixa = c._caixa
		# px de aparelho = px CSS × DPR (as unidades do ecrã não são px de aparelho)
		var d: float = c._px_css * c.dpr_web
		var r := Rect2i(Vector2i(caixa.global_position * d), Vector2i(caixa.size * d)).grow(6).intersection(Rect2i(Vector2i.ZERO, img.get_size()))
		img.get_region(r).save_png(_saida.path_join("retrato-estado-inicial-caixa.png"))
		print("foto ", img.get_size(), " recorte ", r)
	quit(0)
