extends "res://testes/ecra_mestre_retrato.gd"
## FU-1 VOLTA 3 (30/11/2026), Parte A: a sonda do intermitente «abas escondidas, fixa nas figuras, zoom 3,0».
##
## Corre o teste do ecrã do Mestre TAL QUAL (ecra_mestre_retrato.gd, as mesmas verificações) e, por cima, regista a
## geometria quadro a quadro, sem mexer no jogo:
##   - um nó «RastoArrumar» filho da arena, com a MESMA prioridade de _process que ela e posto antes da câmara na ordem
##     dos filhos: corre logo depois de a arena arrumar os nomes, por isso guarda a câmara COM QUE os nomes foram
##     arrumados nesse quadro (posição, rotação, h_offset/v_offset, fov) e o desvio_ecra que o Mestre já tinha pedido;
##   - no início de cada quadro (sinal process_frame, antes de qualquer _process: é o momento em que o teste mede), a
##     câmara que está a desenhar e a medida do ecrã (`fora_css`).
## Por cada nome à vista: quantos px CSS a âncora do nome anda entre a câmara do arranjo e a câmara da medida
## («desfasamento»). Se o desfasamento é 0 em todos os quadros, o arranjo e o desenho usam a mesma câmara.
## No fim de cada medida com «zoom 3,0», ou de qualquer medida com `fora` > 0, imprime o rasto (linhas «RASTO») e uma
## contraprova: os nomes arrumados outra vez com a câmara da medida, medidos, e repostos como estavam.
##
## Uso: godot --headless --path rascunhos/cliente -s res://testes/sonda_intermitente_zoom3.gd

const RASTO_QUADROS := 40
const META_OCULTO_SONDA := "nome_oculto_por_caixa"  # NomesSemSobrepor.META_OCULTO (o class_name não se lê com -s)


class RastoArrumar extends Node:
	var arena: Node
	var ultimo: Dictionary = {}
	var quadro := 0

	func _process(_delta: float) -> void:
		quadro += 1
		var cam: Camera3D = arena.get_viewport().get_camera_3d()
		if cam == null:
			return
		ultimo = {"quadro": quadro, "t": cam.global_transform, "h": cam.h_offset, "v": cam.v_offset, "fov": cam.fov,
			"near": cam.near, "far": cam.far, "desvio": arena.camera.desvio_ecra, "cam": cam}


var _rastos: Array = []  # [{c, rasto, cam_sonda}]
var _linhas: Array = []  # o rasto do estado em curso (uma por quadro)
var _c_atual: Node = null
var _n_quadro := 0


func _abrir(dpr: float) -> Node:
	var c = await super(dpr)
	var a = c._arena
	var r := RastoArrumar.new()
	r.name = "RastoArrumar"
	r.arena = a
	r.process_priority = a.process_priority  # a mesma da arena: corre logo a seguir a ela (filho, antes da câmara)
	a.add_child(r)
	a.move_child(r, 0)
	var cs := Camera3D.new()
	cs.name = "CamSonda"
	cs.current = false
	a.add_child(cs)
	_rastos.append({"c": c, "rasto": r, "cam": cs})
	_c_atual = c
	if not process_frame.is_connected(_no_quadro):
		process_frame.connect(_no_quadro)
	print("  SONDA prioridade _process: arena %d, câmara %d, rasto %d (a arena arruma %s da câmara)" % [
		a.process_priority, a.camera.process_priority, r.process_priority,
		"DEPOIS" if a.process_priority > a.camera.process_priority else "ANTES"])
	return c


func _do(c: Node) -> Dictionary:
	for e in _rastos:
		if e["c"] == c:
			return e
	return {}


## Quantos px CSS a âncora de cada nome à vista anda entre a câmara `arr` (a do arranjo) e a câmara activa agora.
func _desfasamento(c: Node, arr: Dictionary) -> Dictionary:
	var e := _do(c)
	if e.is_empty() or arr.is_empty() or not is_instance_valid(c):
		return {"max": -1.0, "no": ""}
	var a = c._arena
	var cam: Camera3D = a.get_viewport().get_camera_3d()
	var cs: Camera3D = e["cam"]
	cs.global_transform = arr["t"]
	cs.h_offset = arr["h"]
	cs.v_offset = arr["v"]
	cs.fov = arr["fov"]
	cs.near = arr["near"]
	cs.far = arr["far"]
	var tr: Rect2 = c._tabuleiro.get_global_rect()
	var esc_sv := tr.size.y / maxf(1.0, float(a.get_viewport().size.y))
	var k: float = c.get_viewport().get_final_transform().get_scale().y / (c.dpr_web if c.dpr_web > 0.0 else 1.0)
	var mx := 0.0
	var qual := ""
	var dv := Vector2.ZERO
	for no in a._nos.values():
		var l := (no as Node).get_node_or_null("Rotulo") as Label3D
		if l == null or not l.visible or cam.is_position_behind(l.global_position):
			continue
		var d: Vector2 = (cam.unproject_position(l.global_position) - cs.unproject_position(l.global_position)) * esc_sv * k
		if d.length() > mx:
			mx = d.length()
			qual = l.text
			dv = d
	return {"max": mx, "no": qual, "dx": dv.x, "dy": dv.y}


func _no_quadro() -> void:
	if _c_atual == null or not is_instance_valid(_c_atual) or not _c_atual.is_inside_tree():
		return
	var e := _do(_c_atual)
	if e.is_empty():
		return
	_n_quadro += 1
	var r: RastoArrumar = e["rasto"]
	var a = _c_atual._arena
	var cam: Camera3D = a.get_viewport().get_camera_3d()
	if cam == null:
		return
	var m: Dictionary = _c_atual.medir_ecra()
	var df := _desfasamento(_c_atual, r.ultimo)
	var mesma: bool = not r.ultimo.is_empty() and r.ultimo["t"] == cam.global_transform and is_equal_approx(r.ultimo["h"], cam.h_offset) \
		and is_equal_approx(r.ultimo["v"], cam.v_offset) and r.ultimo["v"] == cam.v_offset and r.ultimo["h"] == cam.h_offset
	_linhas.append("quadro %d: fora %.4f (%s) · câmara do arranjo %s a do desenho · desfasamento %.4f px CSS (%s, dx %.4f dy %.4f) · desvio pedido %s · v_offset arranjo %.6f desenho %.6f · h_offset arranjo %.6f desenho %.6f · nomes %d/%d · assente %s" % [
		_n_quadro, m["fora_css"], m["fora_no"], "=" if mesma else "≠", df["max"], df["no"], df.get("dx", 0.0), df.get("dy", 0.0),
		r.ultimo.get("desvio", Vector2.ZERO), r.ultimo.get("v", 0.0), cam.v_offset, r.ultimo.get("h", 0.0), cam.h_offset,
		m["n_nomes"], m["n_nomes_total"], "sim" if _c_atual.ecra_assente() else "nao"])
	if _linhas.size() > RASTO_QUADROS:
		_linhas.pop_front()


func _criterio(c: Node, onde: String) -> void:
	_c_atual = c
	_linhas.clear()
	await super(c, onde)
	# Mesmo quadro da medida (o teste não espera mais depois do medir_ecra): o rasto até aqui e a contraprova.
	var m: Dictionary = _medidas[-1]["medida"]
	if onde.find("zoom 3,0") < 0 and m["fora_css"] <= 0.0:
		return
	print("  RASTO «%s» (os últimos %d quadros; o último é o da medida do teste, fora %.4f %s):" % [onde, _linhas.size(), m["fora_css"], m["fora_no"]])
	for ln in _linhas:
		print("  RASTO   ", ln)
	var a = c._arena
	var guardado := {}
	for no in a._nos.values():
		var l := (no as Node).get_node_or_null("Rotulo") as Label3D
		if l != null:
			guardado[l] = [l.offset, l.pixel_size, l.visible, l.get_meta(META_OCULTO_SONDA) if l.has_meta(META_OCULTO_SONDA) else null]
	a.arrumar_nomes()
	var m2: Dictionary = c.medir_ecra()
	print("  RASTO   contraprova: os nomes arrumados outra vez com a câmara da medida dão fora %.4f (%s), nomes %d/%d" % [m2["fora_css"], m2["fora_no"], m2["n_nomes"], m2["n_nomes_total"]])
	for l in guardado:
		var g: Array = guardado[l]
		l.offset = g[0]
		l.pixel_size = g[1]
		l.visible = g[2]
		if g[3] == null:
			if l.has_meta(META_OCULTO_SONDA):
				l.remove_meta(META_OCULTO_SONDA)
		else:
			l.set_meta(META_OCULTO_SONDA, g[3])
