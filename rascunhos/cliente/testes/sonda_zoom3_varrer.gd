extends "res://testes/sonda_intermitente_zoom3.gd"
## FU-1 VOLTA 3 (30/11/2026), Parte A: a sonda DETERMINISTA do intermitente do zoom 3.
##
## O teste do ecrã corre tal qual (com o rasto da sonda_intermitente_zoom3.gd). Na medida «abas escondidas, fixa nas
## figuras, zoom 3,0» (retrato), depois de o teste medir, faz-se uma experiência: o enquadramento das figuras (o
## `desvio_ecra` da câmara, que o Mestre corrige metade por quadro) parte de cada desvio de uma grelha — em vez de partir
## do sítio onde o deixaram os quadros anteriores, que dependem do relógio (`delta`) — e anda VARRER_QUADROS quadros
## sozinho (sem _saltar, como no jogo). Em cada quadro, no início (o momento em que o teste mede): a medida do ecrã
## (`fora`, nomes à vista, o Lobo dentro ou fora da câmara) e se a câmara do desenho é a do arranjo dos nomes. No fim de
## cada partida: parou (a câmara igual há 10 quadros) ou não, e o `fora` máximo nos últimos 10 quadros.
## No fim, a câmara e o desvio voltam a ser os do teste.
##
## Uso: godot --headless --path rascunhos/cliente -s res://testes/sonda_zoom3_varrer.gd

const VARRER_QUADROS := 90
const ESTADO_VARRER := "abas escondidas, fixa nas figuras, zoom 3,0"


func _criterio(c: Node, onde: String) -> void:
	await super(c, onde)
	if onde != ESTADO_VARRER:
		return
	var a = c._arena
	var cam = a.camera
	var d_teste: Vector2 = cam.desvio_ecra
	print("  VARRER «%s»: o teste parou com desvio %s; prioridade arena %d / câmara %d (a arena arruma %s da câmara)" % [
		onde, d_teste, a.process_priority, cam.process_priority, "DEPOIS" if a.process_priority > cam.process_priority else "ANTES"])
	var partidas: Array = []
	for iy in range(-6, 7):
		for ix in [-6, -3, 0, 3]:
			partidas.append(d_teste + Vector2(ix * 0.05, iy * 0.05))
	var resumo := {"pararam": 0, "oscilam": 0, "falham": 0}
	for d0 in partidas:
		cam.desvio_ecra = d0
		cam._saltar()
		var fora_q: Array = []
		var lobo_q: Array = []
		var mov_q: Array = []
		var desv_q: Array = []
		var prev := Transform3D()
		var prev_v := 0.0
		var prev_h := 0.0
		_linhas.clear()
		for q in VARRER_QUADROS:
			await process_frame
			var m: Dictionary = c.medir_ecra()
			var cam_at: Camera3D = a.get_viewport().get_camera_3d()
			var mexeu: bool = cam_at.global_transform != prev or cam_at.v_offset != prev_v or cam_at.h_offset != prev_h
			prev = cam_at.global_transform
			prev_v = cam_at.v_offset
			prev_h = cam_at.h_offset
			fora_q.append(m["fora_css"])
			lobo_q.append((m["nomes_fora_do_tabuleiro"] as Array).size())
			mov_q.append(mexeu)
			desv_q.append(cam.desvio_ecra)
		var ult := VARRER_QUADROS - 10
		var parou := true
		var fora_fim := 0.0
		for q in range(ult, VARRER_QUADROS):
			parou = parou and not mov_q[q]
			fora_fim = maxf(fora_fim, fora_q[q])
		var fora_max := 0.0
		for f in fora_q:
			fora_max = maxf(fora_max, f)
		resumo["pararam" if parou else "oscilam"] += 1
		if fora_fim > 0.0:
			resumo["falham"] += 1
		var lobo_fim: Array = lobo_q.slice(ult)
		print("  VARRER partida %s → %s; desvio final %s; últimos 10 quadros: fora máx %.4f, nomes com a figura fora da câmara %s; fora máx em todos os %d quadros %.4f" % [
			d0, "PAROU" if parou else "NÃO PAROU (a câmara mexe nos últimos 10 quadros)", desv_q[-1], fora_fim, lobo_fim, VARRER_QUADROS, fora_max])
		if not parou or fora_fim > 0.0:
			for ln in _linhas.slice(maxi(0, _linhas.size() - 12)):
				print("  VARRER   ", ln)
	print("  VARRER RESUMO: %d partidas — %d pararam, %d não pararam; %d com fora > 0 nos últimos 10 quadros" % [
		partidas.size(), resumo["pararam"], resumo["oscilam"], resumo["falham"]])
	cam.desvio_ecra = d_teste
	cam._saltar()
	await _quadros(3)
