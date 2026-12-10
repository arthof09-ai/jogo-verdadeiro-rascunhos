extends SceneTree
## medir_b3_sombra_diferencial.gd — Ordem B3-DIFERENCIAL (2026-12-09). A sombra do B3 medida pela DIFERENÇA entre a
## mesma cena com as sombras LIGADAS e DESLIGADAS, em vez do «quartil escuro» da VC5 (que a conferência CI-NOTAS
## suspendeu: não separa a sombra do albedo escuro). Só MEDE: nada do ciclo, do clima nem dos shaders muda no disco;
## o que se desliga/pinta é em memória e é reposto (e verificado) antes do quadro seguinte.
##
##   godot --path cliente -s res://cenas/arena/ferramentas/medir_b3_sombra_diferencial.gd -- --pasta=<pasta absoluta>
##   opções:  --horas=6.5,15,18.5,22  ·  --res=1920x1080,873x393  ·  --amostras=3  ·  --etiqueta=<texto>
##            --limiar=3       (ΔL* mínimo, desligadas − ligadas, para um píxel ser sombra)
##            --sem-vermelho   (não faz o controlo cruzado da cor_sombra vermelha)
##
## Precisa de janela (GPU): NÃO corre com --headless.
##
## A cena é a MESMA da medir_b3_horas.gd (VC5): arena.tscn, mapa da floresta, 4 marcadores nas mesmas casas, câmara
## Fixa zoom 1,5, 8 rumos, relógio parado, lua do arranque, sem clima, HUD escondida.
##
## «SOMBRAS DESLIGADAS» neste mapa (é isto que se liga e desliga, e mais nada):
##   - o FORNO VIVO das sombras (mapa/floresta/sombras_floresta.gd): escondem-se as suas 2 malhas (relevo e carimbos)
##     e repinta-se uma vez -> a textura `mapa_sombra` fica BRANCA = sol em todo o lado. É daqui que vêm TODAS as
##     sombras projectadas do mapa (árvores, pedras, marcos, relevo), em todos os materiais da floresta.
##   - a sombra da LUA (DirectionalLight3D `Lua`, shadow_enabled -> false): só pesa nas figuras (material com luz).
##   - o SOL tem shadow_enabled = false de origem (campo_floresta.gd): fica como está.
##   - a SOMBRA DE CONTACTO das figuras (nó «Contacto» do modelo comum): escondida.
##   O interruptor do perfil gráfico (aplicar_perfil.gd `sombra_sol`) NÃO serve aqui: só mexe no shadow_enabled do
##   sol, que neste mapa já está desligado.
##   A sombra PRÓPRIA (face de costas para a luz, N·L) não é um interruptor: não entra na diferença. Entra no controlo
##   vermelho (abaixo).
##
## Por quadro (rumo × amostra): A = ligadas · B = desligadas · C = ligadas outra vez · D = depuração (céu magenta).
## O mundo fica PARADO durante a captura (process_mode do mapa = DISABLED: o vento, a água e o rastro não andam),
## para que A e C sejam o mesmo quadro; |L*(A) − L*(C)| é o RUÍDO e fica medido.
##   - píxel de jogo: não é céu (D).
##   - estável: |L*(A) − L*(C)| < 1.
##   - SOMBRA (máscara diferencial): estável e L*(B) − L*(A) ≥ limiar (3 por defeito).
##   - zona cinzenta: estável e 0,5 ≤ ΔL* < limiar (diz se a máscara é ambígua).
##   Sobre a máscara, NO QUADRO A (o jogo como se vê): p5 de L*, mediana do croma, mediana circular do matiz — as
##   métricas do B3 (arte/README.md §«Métricas B3»).
## CONTROLO VERMELHO (Ordem, ponto 3; a verificação V1.1 do arte/README.md): no 1.º quadro de cada rumo, a
##   `cor_sombra` de todos os materiais do mapa passa a vermelho (1,0,0); R = esse quadro. Máscara: estável e
##   a*(R) − a*(A) ≥ 5. Repõe-se o valor exacto lido antes e verifica-se. Dá a sombra própria + projectada da tinta.
## COMPARAÇÃO com a máscara da VC5: no mesmo quadro A, o quartil escuro (L* ≤ p25 dos píxeis de jogo), com as
##   métricas da VC5 e a sobreposição com a máscara diferencial.

const Relevo := preload("res://mapa/floresta/relevo_floresta.gd")

const HORAS_PADRAO: Array = [6.5, 15.0, 18.5, 22.0]
const CEU_CHAVE := Color(1, 0, 1)
const VERMELHO := Color(1, 0, 0)
const ESTAVEL := 1.0
const LIMIAR_VERMELHO := 5.0

var _pasta := ""
var _etiqueta := "b3-diferencial"
var _horas: Array = HORAS_PADRAO.duplicate()
var _resolucoes: Array = [Vector2i(1920, 1080), Vector2i(873, 393)]
var _amostras := 3
var _limiar := 3.0
var _vermelho := true
var _rede: Node
var _seq := 0
var _vp: SubViewport
var _arena: Node
var _mapa: Node
var _lin := PackedFloat32Array()
var _contactos: Array = []
var _repostas_ok := 0
var _repostas_falha := 0


func _init() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--pasta="):
			_pasta = a.trim_prefix("--pasta=")
		elif a.begins_with("--etiqueta="):
			_etiqueta = a.trim_prefix("--etiqueta=")
		elif a.begins_with("--horas="):
			_horas = []
			for s in a.trim_prefix("--horas=").split(","):
				_horas.append(float(s))
		elif a.begins_with("--res="):
			_resolucoes = []
			for s in a.trim_prefix("--res=").split(","):
				var p := s.split("x")
				_resolucoes.append(Vector2i(int(p[0]), int(p[1])))
		elif a.begins_with("--amostras="):
			_amostras = int(a.trim_prefix("--amostras="))
		elif a.begins_with("--limiar="):
			_limiar = float(a.trim_prefix("--limiar="))
		elif a == "--sem-vermelho":
			_vermelho = false
	_lin.resize(256)
	for i in 256:
		var c := float(i) / 255.0
		_lin[i] = c / 12.92 if c <= 0.04045 else pow((c + 0.055) / 1.055, 2.4)
	process_frame.connect(_correr, CONNECT_ONE_SHOT)


func _quadros(n: int) -> void:
	for i in n:
		await process_frame


func _receber(msg: Dictionary) -> void:
	msg["v"] = 2
	msg["roomId"] = "sala-b3"
	_rede._ao_receber(JSON.stringify(msg))


func _imagem() -> Image:
	await RenderingServer.frame_post_draw
	var img := _vp.get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	return img


func _correr() -> void:
	if DisplayServer.get_name() == "headless":
		printerr("medir_b3_sombra_diferencial: precisa de janela (GPU)")
		quit(2)
		return
	if _pasta == "":
		_pasta = ProjectSettings.globalize_path("user://b3-diferencial")
	DirAccess.make_dir_recursive_absolute(_pasta)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	_rede = root.get_node("Rede")
	_vp = SubViewport.new()
	_vp.size = _resolucoes[0]
	_vp.own_world_3d = true
	_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(_vp)
	var mostra := TextureRect.new()
	mostra.texture = _vp.get_texture()
	mostra.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	mostra.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	mostra.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(mostra)
	await process_frame
	# ---- a mesma montagem da medir_b3_horas.gd (VC5)
	_rede.persistir = false
	_rede.papel = "jogadora"
	_rede._ativo = true
	_rede.estado_ligacao = _rede.Ligacao.NA_MESA
	_rede._ws = WebSocketPeer.new()
	_receber({"type": "ROOM_WELCOME", "seatId": "s1", "seatToken": "t", "papel": "jogadora"})
	_arena = (load("res://cenas/arena/arena.tscn") as PackedScene).instantiate()
	_vp.add_child(_arena)
	await _quadros(4)
	_seq += 1
	_receber({"type": "ROOM_SNAPSHOT", "seq": _seq, "revision": 5, "ts": "2026-12-08T05:30:00.000Z", "fase": "combate",
		"mapa": {"largura": 50, "altura": 50, "casaM": 1.5}, "figuras": [], "iniciativa": [], "vezId": "", "rodada": 1,
		"ambiente": {"clima": null, "luz": null}, "fogo": {"casas": [], "aArder": []}})
	await _quadros(3)
	var casas := _casas_secas()
	var figs := [
		{"id": "j1", "nomePublico": "Heroína Teste", "lado": "jogadora", "visual": {"glb": null, "alturaM": 2.25, "marcador": "marcador"}},
		{"id": "j2", "nomePublico": "Aliada Teste", "lado": "jogadora", "visual": {"glb": null, "alturaM": 2.25, "marcador": "marcador"}},
		{"id": "c1", "nomePublico": "Orc 1", "lado": "criatura", "visual": {"glb": null, "alturaM": 3.6, "marcador": "marcador"}},
		{"id": "c2", "nomePublico": "Lobo 1", "lado": "criatura", "visual": {"glb": null, "alturaM": 1.35, "marcador": "marcador-lobo"}},
	]
	for i in figs.size():
		figs[i]["x"] = (casas[i] as Vector2i).x
		figs[i]["y"] = (casas[i] as Vector2i).y
		figs[i]["orientacao"] = "S"
		figs[i]["visivel"] = "de_pe"
	_seq += 1
	_receber({"type": "ROOM_SNAPSHOT", "seq": _seq, "revision": 6, "ts": "2026-12-08T05:30:01.000Z", "fase": "combate",
		"mapa": {"largura": 50, "altura": 50, "casaM": 1.5}, "figuras": figs, "iniciativa": ["j1", "j2", "c1", "c2"],
		"vezId": "j1", "rodada": 1, "ambiente": {"clima": null, "luz": null}, "fogo": {"casas": [], "aArder": []},
		"propria": {"figuraId": "j1", "vidaActual": 22, "vidaTotal": 22, "paLivre": 6, "paTotal": 6, "estadoMorte": null,
			"armaCaida": false, "armaQuebrada": false, "corpoPartido": false, "ficha": {}}})
	await _quadros(4)
	var hud := _arena.get_node_or_null("HUD") as CanvasLayer
	if hud != null:
		hud.visible = false
	var meio := Vector3.ZERO
	for c in casas:
		meio += _arena.centro_casa(c)
	meio /= float(casas.size())
	var cam = _arena.camera
	cam.focar(meio)
	cam.definir_zoom(1.5)
	await create_timer(0.6).timeout
	_mapa = _arena.mapa
	_mapa.ciclo.parado = true
	for f in figs:
		var no := _arena._nos.get(str(f["id"])) as Node3D
		if no != null:
			for c in no.find_children("Contacto", "Node3D", true, false):
				_contactos.append(c)
	var env: Environment = (_arena.get_node("Ambiente") as WorldEnvironment).environment
	var resultado := {
		"ferramenta": "cenas/arena/ferramentas/medir_b3_sombra_diferencial.gd",
		"motor": Engine.get_version_info()["string"],
		"placa": RenderingServer.get_video_adapter_name(),
		"metodo": str(ProjectSettings.get_setting("rendering/renderer/rendering_method")),
		"casas_das_figuras": casas.map(func(c): return [c.x, c.y]),
		"figuras": figs.map(func(f): return "%s (%s, %.2f m)" % [f["nomePublico"], f["visual"]["marcador"], f["visual"]["alturaM"]]),
		"fase_da_lua": _mapa.fase_da_lua(),
		"estacao": _mapa.estacao(),
		"camera": {"modo": "fixa", "zoom": 1.5, "inclinacao": cam.inclinacao, "orientacoes": 8},
		"amostras_por_orientacao": _amostras,
		"limiar_delta_L": _limiar, "limiar_estavel_L": ESTAVEL, "limiar_vermelho_delta_a": LIMIAR_VERMELHO,
		"interruptor": {"forno_malhas": _forno_malhas().size(), "lua_sombra_de_origem": _mapa.lua.shadow_enabled,
			"sol_sombra_de_origem": _mapa._sol.shadow_enabled, "contactos": _contactos.size(),
			"materiais_cor_sombra": _mapa._mats.size()},
		"medidas": [],
	}
	print("[b3d] interruptor: %s" % JSON.stringify(resultado["interruptor"]))
	for res in _resolucoes:
		_vp.size = res
		await _quadros(4)
		for h in _horas:
			_mapa.process_mode = Node.PROCESS_MODE_INHERIT
			_mapa.ciclo.definir_hora(float(h))
			_mapa.set("_hora_aplicada", -1.0)
			_mapa.aplicar_ciclo()
			await _quadros(90)  # o forno das sombras e o céu assentam (como na VC5)
			var m := await _medir_hora(float(h), res, cam, env)
			m["fase"] = _mapa.ciclo.fase()
			m["estado_ciclo"] = _resumo_ciclo(_mapa.ciclo.estado())
			resultado["medidas"].append(m)
			print("[b3d] %s" % JSON.stringify(_linha_curta(m)))
	_mapa.process_mode = Node.PROCESS_MODE_INHERIT
	resultado["reposicoes"] = {"ok": _repostas_ok, "falhas": _repostas_falha}
	var f := FileAccess.open(_pasta.path_join("medicao-%s.json" % _etiqueta), FileAccess.WRITE)
	f.store_string(JSON.stringify(resultado, "\t"))
	f.close()
	print("[b3d] reposicoes ok=%d falhas=%d" % [_repostas_ok, _repostas_falha])
	print("[b3d] gravado: ", _pasta.path_join("medicao-%s.json" % _etiqueta))
	quit(0)


func _forno_malhas() -> Array:
	var r: Array = []
	for c in _mapa.sombras.get_children():
		if c is MeshInstance3D:
			r.append(c)
	return r


## Liga (true) ou desliga (false) as sombras do mapa — ver o cabeçalho. Ao religar, verifica que tudo voltou.
func _sombras(ligadas: bool) -> void:
	for mi in _forno_malhas():
		(mi as MeshInstance3D).visible = ligadas
	_mapa.sombras.render_target_update_mode = SubViewport.UPDATE_ONCE
	_mapa.lua.shadow_enabled = ligadas
	for c in _contactos:
		(c as Node3D).visible = ligadas
	await _quadros(4)
	if ligadas:
		var ok: bool = _mapa.lua.shadow_enabled
		for mi in _forno_malhas():
			ok = ok and (mi as MeshInstance3D).visible
		for c in _contactos:
			ok = ok and (c as Node3D).visible
		if ok:
			_repostas_ok += 1
		else:
			_repostas_falha += 1


## Controlo vermelho: cor_sombra = vermelho em todos os materiais do mapa; devolve os valores antigos para repor.
func _pintar_vermelho() -> Array:
	var antigos: Array = []
	for m: ShaderMaterial in _mapa._mats:
		antigos.append(m.get_shader_parameter("cor_sombra"))
		m.set_shader_parameter("cor_sombra", VERMELHO)
	await _quadros(4)
	return antigos


func _repor_cor(antigos: Array) -> void:
	var i := 0
	for m: ShaderMaterial in _mapa._mats:
		m.set_shader_parameter("cor_sombra", antigos[i])
		i += 1
	await _quadros(4)
	i = 0
	var ok := true
	for m: ShaderMaterial in _mapa._mats:
		ok = ok and m.get_shader_parameter("cor_sombra") == antigos[i]
		i += 1
	if ok:
		_repostas_ok += 1
	else:
		_repostas_falha += 1


func _casas_secas() -> Array:
	var c0 := Vector2i(int(_arena.largura) / 2, int(_arena.altura) / 2)
	var desvios := [Vector2i(-2, -1), Vector2i(1, -2), Vector2i(2, 1), Vector2i(-1, 2)]
	var casas: Array = []
	for d in desvios:
		var escolhida: Vector2i = c0 + d
		for r in 12:
			var achou := false
			for t in [Vector2i(r, 0), Vector2i(-r, 0), Vector2i(0, r), Vector2i(0, -r)]:
				var c: Vector2i = c0 + d * (1 + r / 3) + t
				var p: Vector3 = _arena.centro_casa(c)
				if Relevo.lago_fundura(p.x, p.z) <= 0.0 and not casas.has(c):
					escolhida = c
					achou = true
					break
			if achou:
				break
		casas.append(escolhida)
	return casas


func _resumo_ciclo(e: Dictionary) -> Dictionary:
	var r := {}
	for k in ["sol_energia", "lua_energia", "noite", "sombra_forca", "ressalto", "sol_elevacao"]:
		if e.has(k):
			r[k] = snappedf(float(e[k]), 0.0001)
	for k in ["cor_ceu", "cor_sombra", "cor_luz"]:
		if e.has(k):
			r[k] = (e[k] as Color).to_html(false)
	return r


func _linha_curta(m: Dictionary) -> Dictionary:
	var d: Dictionary = m["diferencial"]
	var q: Dictionary = m["quartil_escuro"]
	var v: Dictionary = m.get("vermelho", {})
	return {"hora": m["hora"], "res": m["res"],
		"dif_px_%": d["px_%_jogo_mediana"], "dif_p5_L": d["p5_L_mediana"], "dif_croma": d["croma_mediana"], "dif_matiz": d["matiz_mediana"],
		"dif_cinzenta_%": d["cinzenta_%_jogo_mediana"], "ruido_%": m["ruido"]["px_instaveis_%_mediana"],
		"q_p5_L": q["p5_L_mediana"], "q_matiz": q["matiz_mediana"], "q_precisao_%": q["precisao_%_mediana"],
		"verm_p5_L": v.get("p5_L_mediana", -1), "verm_matiz": v.get("matiz_mediana", -1), "dif_em_verm_%": v.get("dif_dentro_verm_%_mediana", -1)}


## Junta por quadro e resume (mediana e pior, como a VC5).
func _medir_hora(h: float, res: Vector2i, cam, env: Environment) -> Dictionary:
	var acc := {}
	var tag := "%s_%dx%d" % [str(h).replace(".", ","), res.x, res.y]
	for o in 8:
		_mapa.process_mode = Node.PROCESS_MODE_INHERIT
		cam.rumo = 45.0 * o
		cam._saltar()
		await _quadros(8)
		for a in _amostras:
			await _quadros(5)
			_mapa.process_mode = Node.PROCESS_MODE_DISABLED  # o mundo pára: A, B e C são o mesmo instante
			await _quadros(2)
			var qa := await _imagem()
			await _sombras(false)
			var qb := await _imagem()
			await _sombras(true)
			var qc := await _imagem()
			var qr: Image = null
			if _vermelho and a == 0:
				var antigos := await _pintar_vermelho()
				qr = await _imagem()
				await _repor_cor(antigos)
			var qd := await _depuracao(env)
			_mapa.process_mode = Node.PROCESS_MODE_INHERIT
			var foto := o == 0 and a == 0
			var r := _analisar(qa, qb, qc, qr, qd, foto)
			for k in r:
				if k == "mascara_img":
					continue
				if not acc.has(k):
					acc[k] = PackedFloat32Array()
				var lista: PackedFloat32Array = acc[k]
				lista.append(float(r[k]))
				acc[k] = lista
			if foto:
				qa.save_jpg(_pasta.path_join("%s_%s_rumo0_LIGADAS.jpg" % [_etiqueta, tag]), 0.92)
				qb.save_jpg(_pasta.path_join("%s_%s_rumo0_DESLIGADAS.jpg" % [_etiqueta, tag]), 0.92)
				(r["mascara_img"] as Image).save_png(_pasta.path_join("%s_%s_rumo0_MASCARA.png" % [_etiqueta, tag]))
				if qr != null:
					qr.save_jpg(_pasta.path_join("%s_%s_rumo0_VERMELHO.jpg" % [_etiqueta, tag]), 0.92)
	var dia := h > 6.0 and h < 19.0
	var med := func(k: String) -> float: return snappedf(_pct(acc.get(k, PackedFloat32Array()), 50.0), 0.01)
	var pior := func(k: String) -> float: return snappedf(_pct(acc.get(k, PackedFloat32Array()), 0.0), 0.01)
	var maxi_ := func(k: String) -> float: return snappedf(_pct(acc.get(k, PackedFloat32Array()), 100.0), 0.01)
	var circ := func(k: String) -> float: return snappedf(_mediana_circular(acc.get(k, PackedFloat32Array())), 0.1)
	var out := {
		"hora": h, "res": "%dx%d" % [res.x, res.y], "de_dia": dia, "quadros": acc.get("d_p5", PackedFloat32Array()).size(),
		"limiar_p5_L": 15.0 if dia else 10.0,
		"diferencial": {"p5_L_mediana": med.call("d_p5"), "p5_L_pior": pior.call("d_p5"),
			"croma_mediana": med.call("d_croma"), "croma_pior": pior.call("d_croma"),
			"matiz_mediana": circ.call("d_matiz"), "matiz_min_quadro": pior.call("d_matiz"), "matiz_max_quadro": maxi_.call("d_matiz"),
			"px_%_jogo_mediana": med.call("d_frac"), "px_%_jogo_min": pior.call("d_frac"),
			"delta_L_mediana": med.call("d_dL"), "L_desligadas_mediana": med.call("d_Loff"),
			"L_menor_5_%_da_sombra_mediana": med.call("d_abaixo5"),
			"cinzenta_%_jogo_mediana": med.call("d_cinz"), "cinzenta_%_jogo_max": maxi_.call("d_cinz")},
		"ruido": {"px_instaveis_%_mediana": med.call("ruido"), "px_instaveis_%_max": maxi_.call("ruido")},
		"quartil_escuro": {"p5_L_mediana": med.call("q_p5"), "croma_mediana": med.call("q_croma"), "matiz_mediana": circ.call("q_matiz"),
			"precisao_%_mediana": med.call("q_prec"), "cobertura_%_mediana": med.call("q_cob")},
	}
	if acc.has("v_p5"):
		out["vermelho"] = {"quadros": acc["v_p5"].size(), "p5_L_mediana": med.call("v_p5"), "p5_L_pior": pior.call("v_p5"),
			"croma_mediana": med.call("v_croma"), "matiz_mediana": circ.call("v_matiz"),
			"px_%_jogo_mediana": med.call("v_frac"),
			"dif_dentro_verm_%_mediana": med.call("v_dif_em_v"), "verm_dentro_dif_%_mediana": med.call("v_v_em_dif"),
			"so_verm_p5_L_mediana": med.call("v_so_p5"), "so_verm_matiz_mediana": circ.call("v_so_matiz")}
	return out


## O quadro de depuração: só o céu magenta (a máscara dos píxeis de jogo). Repõe a seguir.
func _depuracao(env: Environment) -> Image:
	var bg := env.background_mode
	var bgc := env.background_color
	env.background_mode = Environment.BG_COLOR
	env.background_color = CEU_CHAVE
	await _quadros(2)
	var img := await _imagem()
	env.background_mode = bg
	env.background_color = bgc
	await _quadros(2)
	return img


func _L(y: float) -> float:
	return 116.0 * _f_lab(y) - 16.0


func _Y(d: PackedByteArray, k: int) -> float:
	return 0.2126 * _lin[d[k]] + 0.7152 * _lin[d[k + 1]] + 0.0722 * _lin[d[k + 2]]


## Uma máscara (PackedByteArray 0/1) -> p5 L*, croma (mediana), matiz (mediana circular), nº de píxeis.
func _metricas(mask: PackedByteArray, La: PackedFloat32Array, da: PackedByteArray) -> Dictionary:
	var hist := PackedInt32Array()
	hist.resize(1001)
	var n := 0
	var cromas := PackedFloat32Array()
	var matizes := PackedFloat32Array()
	for p in mask.size():
		if mask[p] == 0:
			continue
		hist[clampi(int(La[p] * 10.0), 0, 1000)] += 1
		n += 1
		if n % 3 == 0:  # croma e matiz numa amostra de 1 em 3 (são medianas)
			var k := p * 3
			var ab := _ab(da[k], da[k + 1], da[k + 2])
			cromas.append(ab.length())
			matizes.append(fposmod(rad_to_deg(atan2(ab.y, ab.x)), 360.0))
	return {"n": n, "p5": _pct_hist(hist, n, 5.0), "croma": _pct(cromas, 50.0), "matiz": _mediana_circular(matizes)}


func _analisar(qa: Image, qb: Image, qc: Image, qr: Image, qd: Image, com_img: bool) -> Dictionary:
	var w := qa.get_width()
	var h := qa.get_height()
	var total := w * h
	var da := qa.get_data()
	var db := qb.get_data()
	var dc := qc.get_data()
	var dd := qd.get_data()
	var dr := qr.get_data() if qr != null else PackedByteArray()
	var La := PackedFloat32Array()
	La.resize(total)
	var jogo := PackedByteArray()
	jogo.resize(total)
	var md := PackedByteArray()  # máscara diferencial
	md.resize(total)
	var mv := PackedByteArray()  # máscara vermelha
	mv.resize(total)
	var hist_jogo := PackedInt32Array()
	hist_jogo.resize(1001)
	var n_jogo := 0
	var n_instavel := 0
	var n_cinz := 0
	var n_abaixo5 := 0
	var dLs := PackedFloat32Array()
	var Loffs := PackedFloat32Array()
	for p in total:
		var k := p * 3
		if dd[k] > 230 and dd[k + 1] < 25 and dd[k + 2] > 230:
			continue
		jogo[p] = 1
		n_jogo += 1
		var la := _L(_Y(da, k))
		La[p] = la
		hist_jogo[clampi(int(la * 10.0), 0, 1000)] += 1
		var lc := _L(_Y(dc, k))
		if absf(la - lc) >= ESTAVEL:
			n_instavel += 1
			continue
		var lb := _L(_Y(db, k))
		var dl := lb - la
		if dl >= _limiar:
			md[p] = 1
			if la < 5.0:
				n_abaixo5 += 1
			if p % 5 == 0:
				dLs.append(dl)
				Loffs.append(lb)
		elif dl >= 0.5:
			n_cinz += 1
		if qr != null:
			if _ab(dr[k], dr[k + 1], dr[k + 2]).x - _ab(da[k], da[k + 1], da[k + 2]).x >= LIMIAR_VERMELHO:
				mv[p] = 1
	var n_dif := 0
	for p in total:
		n_dif += md[p]
	var rd := _metricas(md, La, da)
	var r := {
		"d_p5": rd["p5"], "d_croma": rd["croma"], "d_matiz": rd["matiz"],
		"d_frac": 100.0 * n_dif / maxf(1.0, n_jogo), "d_cinz": 100.0 * n_cinz / maxf(1.0, n_jogo),
		"d_dL": _pct(dLs, 50.0), "d_Loff": _pct(Loffs, 50.0), "d_abaixo5": 100.0 * n_abaixo5 / maxf(1.0, n_dif),
		"ruido": 100.0 * n_instavel / maxf(1.0, n_jogo),
	}
	# o quartil escuro da VC5, no mesmo quadro A
	var p25 := _pct_hist(hist_jogo, n_jogo, 25.0)
	var mq := PackedByteArray()
	mq.resize(total)
	var n_q := 0
	var n_q_dif := 0
	for p in total:
		if jogo[p] == 1 and La[p] <= p25:
			mq[p] = 1
			n_q += 1
			n_q_dif += md[p]
	var rq := _metricas(mq, La, da)
	r["q_p5"] = rq["p5"]
	r["q_croma"] = rq["croma"]
	r["q_matiz"] = rq["matiz"]
	r["q_prec"] = 100.0 * n_q_dif / maxf(1.0, n_q)    # do quartil escuro, quanto é sombra
	r["q_cob"] = 100.0 * n_q_dif / maxf(1.0, n_dif)   # da sombra, quanto cai no quartil escuro
	if qr != null:
		var n_v := 0
		var n_v_dif := 0
		var so_v := PackedByteArray()
		so_v.resize(total)
		for p in total:
			if mv[p] == 1:
				n_v += 1
				n_v_dif += md[p]
				if md[p] == 0:
					so_v[p] = 1
		var rv := _metricas(mv, La, da)
		var rs := _metricas(so_v, La, da)
		r["v_p5"] = rv["p5"]
		r["v_croma"] = rv["croma"]
		r["v_matiz"] = rv["matiz"]
		r["v_frac"] = 100.0 * n_v / maxf(1.0, n_jogo)
		r["v_dif_em_v"] = 100.0 * n_v_dif / maxf(1.0, n_dif)  # da sombra diferencial, quanto o vermelho apanha
		r["v_v_em_dif"] = 100.0 * n_v_dif / maxf(1.0, n_v)    # do vermelho, quanto é sombra diferencial
		r["v_so_p5"] = rs["p5"]                              # só vermelho (≈ sombra própria): p5 e matiz
		r["v_so_matiz"] = rs["matiz"]
	if com_img:
		# a máscara para ver: cinzento = o quadro A escurecido; vermelho = diferencial; azul = só no quartil escuro;
		# amarelo = só no controlo vermelho; magenta = céu
		var im := Image.create(w, h, false, Image.FORMAT_RGB8)
		var out := PackedByteArray()
		out.resize(total * 3)
		for p in total:
			var k := p * 3
			var c := Color(1, 0, 1)
			if jogo[p] == 1:
				var g := 0.35 * La[p] / 100.0
				c = Color(g, g, g)
				if md[p] == 1:
					c = Color(1.0, 0.15, 0.1)
				elif mq[p] == 1:
					c = Color(0.15, 0.35, 1.0)
				elif mv[p] == 1:
					c = Color(1.0, 0.9, 0.1)
			out[k] = int(c.r * 255.0)
			out[k + 1] = int(c.g * 255.0)
			out[k + 2] = int(c.b * 255.0)
		im.set_data(w, h, false, Image.FORMAT_RGB8, out)
		r["mascara_img"] = im
	return r


func _f_lab(t: float) -> float:
	return pow(t, 1.0 / 3.0) if t > 0.008856 else 7.787 * t + 16.0 / 116.0


func _ab(r8: int, g8: int, b8: int) -> Vector2:
	var r := _lin[r8]
	var g := _lin[g8]
	var b := _lin[b8]
	var x := (0.4124 * r + 0.3576 * g + 0.1805 * b) / 0.95047
	var y := 0.2126 * r + 0.7152 * g + 0.0722 * b
	var z := (0.0193 * r + 0.1192 * g + 0.9505 * b) / 1.08883
	var fx := _f_lab(x)
	var fy := _f_lab(y)
	var fz := _f_lab(z)
	return Vector2(500.0 * (fx - fy), 200.0 * (fy - fz))


func _pct_hist(hist: PackedInt32Array, n: int, p: float) -> float:
	if n <= 0:
		return -1.0
	var alvo := int(ceil(n * p / 100.0))
	var acum := 0
	for i in hist.size():
		acum += hist[i]
		if acum >= maxi(alvo, 1):
			return i / 10.0
	return 100.0


func _pct(v: PackedFloat32Array, p: float) -> float:
	if v.is_empty():
		return -1.0
	var s := v.duplicate()
	s.sort()
	var i := clampi(int(ceil(s.size() * p / 100.0)) - 1, 0, s.size() - 1)
	return s[i]


func _mediana_circular(graus: PackedFloat32Array) -> float:
	if graus.is_empty():
		return -1.0
	var sx := 0.0
	var sy := 0.0
	for g in graus:
		if g < 0.0:
			continue
		sx += cos(deg_to_rad(g))
		sy += sin(deg_to_rad(g))
	var media := fposmod(rad_to_deg(atan2(sy, sx)), 360.0)
	var d := PackedFloat32Array()
	for g in graus:
		if g < 0.0:
			continue
		d.append(fposmod(g - media + 180.0, 360.0) - 180.0)
	return fposmod(media + _pct(d, 50.0), 360.0)
