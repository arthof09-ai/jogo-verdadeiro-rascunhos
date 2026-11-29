extends SceneTree
## Sonda da FU-1 volta 2 (29/11/2026): mede as curas antes de escolher. Não é suite; imprime e sai.
## (a) caixa opaca, (b) caixa noutro sítio (canto do tabuleiro / faixa no topo da folha), (c) a câmara reenquadrada.

const CENA := "res://cenas/mestre/mestre.tscn"
const NSS := preload("res://cenas/comum/nomes_sem_sobrepor.gd")
var _rede: Node


func _init() -> void:
	process_frame.connect(_correr, CONNECT_ONE_SHOT)


func _q(n: int) -> void:
	for i in n:
		await process_frame


func _correr() -> void:
	_rede = root.get_node("Rede")
	var p := ProjectSettings.globalize_path("res://").path_join("../servidor/dados-exemplo/mesa-mestre.json")
	var fx: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(p))
	_rede.persistir = false
	_rede._room_id = "sala-teste"
	_rede.papel = "mestre"
	root.size = Vector2i(1080, 1920)
	await _q(2)
	_rede.ultima_vista_mestre = {}
	_rede.cartao_ativo = {}
	var c = (load(CENA) as PackedScene).instantiate()
	c.dpr_web = 3.0
	c.enviar_fn = func(_t, _c, _r): return "cmd"
	c.pedir_vista_fn = func(): pass
	root.add_child(c)
	await _q(4)
	c._aviso_entendido()
	_rede._ao_receber(JSON.stringify(fx["mestre"]["vista"]))
	await _q(3)
	c.ligar_caixa(true)
	c._ao_redimensionar()
	await _q(8)
	for estado in ["abas visíveis", "abas escondidas"]:
		if estado == "abas escondidas":
			c._alternar_folha()
			c._ao_redimensionar()
			await _q(8)
		for i in 3:
			await _q(20)
			_estado(c, "%s, depois de %d quadros" % [estado, 20 * (i + 1)])
	quit(0)


func _estado(c, nome: String) -> void:
	var k: float = c.get_viewport().get_final_transform().get_scale().y / 3.0
	var tr: Rect2 = c._tabuleiro.get_global_rect()
	var a = c._arena
	var cam: Camera3D = a.get_viewport().get_camera_3d()
	var esc: Vector2 = tr.size / Vector2(a.get_viewport().size)
	var caixas: Array = c.caixas_sobre_tabuleiro()
	var vis := 0
	var colados := 0
	var total := 0
	var linhas: Array = []
	for no in a._nos.values():
		var l := (no as Node).get_node("Rotulo") as Label3D
		total += 1
		var cx := NSS.caixa_no_ecra(l, cam)
		var g := Rect2(tr.position + cx.position * esc, cx.size * esc)
		var sobre := false
		for o in caixas:
			sobre = sobre or (cx.has_area() and g.intersects(o))
		if cx.has_area() and tr.encloses(g):
			vis += 1
			if absf(l.offset.x) < 0.5 and l.offset.y > -0.5:
				colados += 1
		var fig: Vector2 = tr.position + cam.unproject_position((l.get_parent() as Node3D).global_position) * esc
		linhas.append("      «%s» %s nome %s figura (%.0f, %.0f)%s%s" % [l.text, "à vista" if cx.has_area() else "ESCONDIDO", _css(g, k), fig.x * k, fig.y * k, (" desviado %s" % l.offset) if not (absf(l.offset.x) < 0.5 and l.offset.y > -0.5) else (" subiu %.0f" % l.offset.y if l.offset.y > 0.5 else ""), " SOBRE CAIXA" if sobre else ""])
	print("== %s: tabuleiro %s, caixa da ordem %s; nomes à vista %d de %d, colados (por cima da figura, sem desvio) %d de %d" % [nome, _css(tr, k), _css(c._caixa.get_global_rect(), k), vis, total, colados, total])
	for li in linhas:
		print(li)


func _css(r: Rect2, k: float) -> String:
	return "[%.0f, %.0f, %.0f×%.0f]" % [r.position.x * k, r.position.y * k, r.size.x * k, r.size.y * k]
