extends SceneTree
## medir_b3_horas.gd — Volta de Código 5 (Plano 2 F6 §3 e §2/D-AUD-13). As MÉTRICAS B3 no MAPA DA FLORESTA, nas 4
## horas do ciclo (as do color script: 6,5 h · 15 h · 18,5 h · 22 h), na arena da jogadora a sério (arena.tscn, sem
## servidor), com 4 figuras de pé em seco perto do meio do campo. Só MEDE: não muda nenhum valor do ciclo nem do clima.
##
##   godot --path cliente -s res://cenas/arena/ferramentas/medir_b3_horas.gd -- --pasta=<pasta absoluta>
##   opções:  --horas=6.5,15,18.5,22  ·  --res=1920x1080,873x393  ·  --amostras=3  ·  --quadros-chamadas=30
##            --etiqueta=<texto>  (vai para o nome do JSON: medicao-<etiqueta>.json)
##            --luas=0,7,14,21  (VC8: idades da lua a medir em cada hora; sem a opção, a lua do arranque = cheia)
##            --reforco=a,l[,c[,p]] (VC8: c = compensação da fase na ambiente, `reforco_noite_compensa_fase`;
##                              p = `reforco_noite_piso`, o piso do peso no crepúsculo)
##            --reforcos=a/l/c/p,a/l/c/p...  (VC8: vários reforços na mesma corrida, para a grelha de calibração)
##            --sem-fotos       (não grava os JPG; para a grelha de calibração)
##
## Precisa de janela (GPU): NÃO corre com --headless.
##
## O protocolo (arte/README.md, «Métricas B3»), e como cada número sai daqui:
##   câmara FIXA com zoom 1,5 (o padrão da mesa), 8 orientações (rumo 0°, 45° … 315°), a 1920×1080 e no viewport do
##   telemóvel (873×393). A HUD (CanvasLayer) fica escondida: mede-se o tabuleiro 3D (os nomes 3D ficam).
##   Por cada orientação, `amostras` pares de quadros: o quadro NORMAL e, logo a seguir, um quadro de DEPURAÇÃO em que
##   cada figura é pintada de uma cor-chave sem luz nem névoa (o «passe de depuração: figuras a branco» do B3, com
##   uma cor por figura para as separar) e o céu é magenta. Do quadro de depuração saem as máscaras; os números
##   saem do quadro normal.
##   - píxeis de jogo: tudo o que não é céu (máscara magenta).
##   - L*: CIE L* (D65) do sRGB do quadro. «Nenhum píxel de jogo com L* < 5»: contagem dos píxeis de jogo com L* < 5.
##   - SOMBRA: os píxeis de jogo do quartil escuro do quadro (L* ≤ p25 dos píxeis de jogo). Critérios: p5 de L* da
##     sombra ≥ 15 de dia e ≥ 10 de noite; croma (mediana) ≥ 6 com matiz (mediana circular) entre 230° e 320°.
##     (O B3 não define a máscara da sombra; esta definição é desta medição e fica escrita no LEIA-ME.)
##   - SILHUETA: por figura visível (≥ 40 píxeis na máscara), o contraste (L1 + 0,05) / (L2 + 0,05) entre a
##     luminância relativa média da figura e a de um anel de 12 px à volta dela (dilatação quadrada de 12 px, sem os
##     píxeis de nenhuma figura). Critério: ≥ 2,0 em ≥ 95 % dos quadros (figura × quadro).
##   - (VC8) LAVAGEM: por quadro-figura, o L* da luminância média da figura e a % dos píxeis da figura com L* ≥ 90
##     («quase branca»). O critério (LEIA-ME de provas/vc8-noite-fases/) compara com a figura ao sol das 15 h.
##   - CHAMADAS: RenderingServer RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME (todas as passagens, sombras incluídas),
##     `quadros-chamadas` quadros normais por orientação; p95 por hora e resolução. Critério: ≤ 150.

const Relevo := preload("res://mapa/floresta/relevo_floresta.gd")

const HORAS_PADRAO: Array = [6.5, 15.0, 18.5, 22.0]
const CHAVES: Array = [Color(0, 1, 0), Color(0, 1, 1), Color(1, 1, 0), Color(0, 0, 1)]
const CEU_CHAVE := Color(1, 0, 1)
const ANEL_PX := 12
const MIN_PX_FIGURA := 40

var _pasta := ""
var _etiqueta := "b3"
var _horas: Array = HORAS_PADRAO.duplicate()
var _resolucoes: Array = [Vector2i(1920, 1080), Vector2i(873, 393)]
var _amostras := 3
var _quadros_chamadas := 30
var _reforco: Array = []  # [ambiente, lua(, compensa(, piso))] só para calibrar (--reforco=a,l[,c[,p]]); vazio = os do mapa
var _luas: Array = []  # (VC8) idades da lua; vazio = a do arranque
var _fotos := true
var _reforcos: Array = []  # (VC8) [[a, l, c, p], ...]
var _rede: Node
var _seq := 0
var _vp: SubViewport
var _arena: Node
var _lin := PackedFloat32Array()  # sRGB 8 bits -> linear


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
		elif a.begins_with("--reforco="):
			var p := a.trim_prefix("--reforco=").split(",")
			_reforco = [float(p[0]), float(p[1])]
			for j in range(2, mini(p.size(), 4)):
				_reforco.append(float(p[j]))
		elif a.begins_with("--luas="):
			_luas = []
			for s in a.trim_prefix("--luas=").split(","):
				_luas.append(float(s))
		elif a.begins_with("--reforcos="):
			for item in a.trim_prefix("--reforcos=").split(","):
				var q := item.split("/")
				_reforcos.append([float(q[0]), float(q[1]), float(q[2]) if q.size() > 2 else 0.0, float(q[3]) if q.size() > 3 else 0.0])
		elif a == "--sem-fotos":
			_fotos = false
		elif a.begins_with("--quadros-chamadas="):
			_quadros_chamadas = int(a.trim_prefix("--quadros-chamadas="))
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
		printerr("medir_b3_horas: precisa de janela (GPU)")
		quit(2)
		return
	if _pasta == "":
		_pasta = ProjectSettings.globalize_path("user://b3")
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
	var mapa: Node = _arena.mapa
	mapa.ciclo.parado = true
	if not _reforco.is_empty():
		mapa.set("reforco_noite_ambiente", _reforco[0])
		mapa.set("reforco_noite_lua", _reforco[1])
		if _reforco.size() > 2:
			mapa.set("reforco_noite_compensa_fase", _reforco[2])
		if _reforco.size() > 3:
			mapa.set("reforco_noite_piso", _reforco[3])
	var malhas: Array = []  # por figura: [MeshInstance3D...]
	for f in figs:
		var no := _arena._nos.get(str(f["id"])) as Node3D
		var lista: Array = []
		if no != null:
			for m in no.find_children("*", "MeshInstance3D", true, false):
				if _no_corpo(m, no):
					lista.append(m)
		malhas.append(lista)
	var env: Environment = (_arena.get_node("Ambiente") as WorldEnvironment).environment
	var resultado := {
		"ferramenta": "cenas/arena/ferramentas/medir_b3_horas.gd",
		"motor": Engine.get_version_info()["string"],
		"placa": RenderingServer.get_video_adapter_name(),
		"metodo": str(ProjectSettings.get_setting("rendering/renderer/rendering_method")),
		"casas_das_figuras": casas.map(func(c): return [c.x, c.y]),
		"figuras": figs.map(func(f): return "%s (%s, %.2f m)" % [f["nomePublico"], f["visual"]["marcador"], f["visual"]["alturaM"]]),
		"fase_da_lua": mapa.fase_da_lua(),
		"reforco_noite": {"ambiente": mapa.get("reforco_noite_ambiente"), "lua": mapa.get("reforco_noite_lua"),
			"compensa_fase": mapa.get("reforco_noite_compensa_fase"), "piso": mapa.get("reforco_noite_piso")},
		"estacao": mapa.estacao(),
		"camera": {"modo": "fixa", "zoom": 1.5, "inclinacao": cam.inclinacao, "orientacoes": 8},
		"amostras_por_orientacao": _amostras,
		"medidas": [],
	}
	var luas: Array = _luas if not _luas.is_empty() else [mapa.ciclo.idade_da_lua()]
	var grelha: Array = _reforcos if not _reforcos.is_empty() else [null]
	for res in _resolucoes:
		for rf in grelha:
			if rf != null:
				mapa.set("reforco_noite_ambiente", rf[0])
				mapa.set("reforco_noite_lua", rf[1])
				mapa.set("reforco_noite_compensa_fase", rf[2])
				mapa.set("reforco_noite_piso", rf[3])
			_vp.size = res
			await _quadros(4)
			for idade in luas:
				mapa.ciclo.definir_idade_da_lua(float(idade))
				for h in _horas:
					mapa.ciclo.definir_hora(float(h))
					mapa.set("_hora_aplicada", -1.0)
					mapa.aplicar_ciclo()
					await _quadros(90)  # o forno das sombras e o céu (radiância incremental) assentam
					var m := await _medir_hora(float(h), res, cam, malhas, env, float(idade))
					m["fase"] = mapa.ciclo.fase()
					m["lua_idade"] = float(idade)
					m["reforco"] = [mapa.get("reforco_noite_ambiente"), mapa.get("reforco_noite_lua"), mapa.get("reforco_noite_compensa_fase"), mapa.get("reforco_noite_piso")]
					m["lua_fase"] = mapa.ciclo.fase_da_lua()
					m["estado_ciclo"] = _resumo_ciclo(mapa.ciclo.estado())
					m["luzes_figuras"] = {"ambiente_energia": snappedf(env.ambient_light_energy, 0.001),
						"lua_energia_luz": snappedf(mapa.lua.light_energy, 0.001) if mapa.lua.visible else 0.0,
						"sol_energia_luz": snappedf(mapa._sol.light_energy, 0.001) if mapa._sol.visible else 0.0}
					resultado["medidas"].append(m)
					print("[b3] %s" % JSON.stringify(_linha_curta(m)))
	var f := FileAccess.open(_pasta.path_join("medicao-%s.json" % _etiqueta), FileAccess.WRITE)
	f.store_string(JSON.stringify(resultado, "\t"))
	f.close()
	print("[b3] gravado: ", _pasta.path_join("medicao-%s.json" % _etiqueta))
	quit(0)


func _no_corpo(m: Node, raiz: Node) -> bool:
	# só o corpo (debaixo do «Pivo»): o anel e a sombra de contacto são do chão, não da silhueta
	var p := m.get_parent()
	while p != null and p != raiz:
		if p.name == "Pivo":
			return true
		p = p.get_parent()
	return false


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
	for k in ["sol_energia", "lua_energia", "lua_iluminada", "noite", "lume", "sombra_forca", "ressalto", "sol_elevacao"]:
		if e.has(k):
			r[k] = snappedf(float(e[k]), 0.0001)
	for k in ["cor_ceu", "cor_sombra", "cor_luz"]:
		if e.has(k):
			r[k] = (e[k] as Color).to_html(false)
	return r


func _linha_curta(m: Dictionary) -> Dictionary:
	return {"hora": m["hora"], "lua": m.get("lua_idade", -1.0), "reforco": m.get("reforco", []), "res": m["res"], "noite": m["estado_ciclo"].get("noite", -1.0),
		"fig_L_mediana": m["figura_luz"]["L_mediana"], "fig_L_max": m["figura_luz"]["L_max"],
		"fig_px_L90_%": m["figura_luz"]["px_L_maior_90_%"], "sombra_p5_L": m["sombra"]["p5_L_mediana"],
		"croma": m["sombra"]["croma_mediana"], "matiz": m["sombra"]["matiz_mediana"],
		"px_L_menor_5_%": m["px_L_menor_5_%"], "silhueta_%_ok": m["silhueta"]["percentagem_ok"],
		"silhueta_min": m["silhueta"]["minimo"], "chamadas_p95": m["chamadas"]["p95"]}


func _medir_hora(h: float, res: Vector2i, cam, malhas: Array, env: Environment, idade: float = -1.0) -> Dictionary:
	var chamadas := PackedFloat32Array()
	var p5s := PackedFloat32Array()
	var cromas := PackedFloat32Array()
	var matizes := PackedFloat32Array()
	var abaixo5_total := 0
	var px_jogo_total := 0
	var contrastes: Array = []  # [orientação, figura, contraste]
	var nao_visiveis := 0
	var fig_L := PackedFloat32Array()  # (VC8) L* da luminância média de cada quadro-figura
	var fig_px := 0
	var fig_px90 := 0
	var tag := "%s_%dx%d" % [str(h).replace(".", ","), res.x, res.y]
	if idade >= 0.0:
		tag += "_lua%s" % str(idade).replace(".", ",")
	for o in 8:
		cam.rumo = 45.0 * o
		cam._saltar()
		await _quadros(8)
		for q in _quadros_chamadas:
			await RenderingServer.frame_post_draw
			chamadas.append(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
		for a in _amostras:
			await _quadros(5)
			var normal := await _imagem()
			var depur := await _depuracao(malhas, env)
			var r := _analisar(normal, depur, malhas.size())
			p5s.append(r["sombra_p5_L"])
			cromas.append(r["sombra_croma"])
			matizes.append(r["sombra_matiz"])
			abaixo5_total += int(r["px_L_menor_5"])
			px_jogo_total += int(r["px_jogo"])
			for i in malhas.size():
				var c: float = r["contrastes"][i]
				if c < 0.0:
					nao_visiveis += 1
				else:
					contrastes.append([o, i, c])
					fig_L.append(r["fig_L"][i])
			fig_px += int(r["fig_px"])
			fig_px90 += int(r["fig_px90"])
			if o == 0 and a == 0 and _fotos:
				normal.save_jpg(_pasta.path_join("%s_%s_rumo0.jpg" % [_etiqueta, tag]), 0.92)
				if res.x >= 1920:
					depur.save_jpg(_pasta.path_join("%s_%s_rumo0_DEPURACAO.jpg" % [_etiqueta, tag]), 0.92)
	var vals := PackedFloat32Array()
	var ok := 0
	var por_figura := {}
	for c in contrastes:
		vals.append(c[2])
		if c[2] >= 2.0:
			ok += 1
		var k := str(c[1])
		if not por_figura.has(k):
			por_figura[k] = PackedFloat32Array()
		var lista: PackedFloat32Array = por_figura[k]
		lista.append(c[2])
		por_figura[k] = lista  # PackedFloat32Array vai por valor: sem isto o resumo por figura ficava vazio
	var fig_resumo := {}
	for k in por_figura:
		var v: PackedFloat32Array = por_figura[k]
		var n_ok := 0
		for x in v:
			if x >= 2.0:
				n_ok += 1
		fig_resumo[k] = {"n": v.size(), "ok": n_ok, "min": snappedf(_pct(v, 0.0), 0.001), "mediana": snappedf(_pct(v, 50.0), 0.001)}
	var dia := h > 6.0 and h < 19.0
	return {
		"hora": h, "res": "%dx%d" % [res.x, res.y], "de_dia": dia,
		"sombra": {"p5_L_por_quadro_min": snappedf(_pct(p5s, 0.0), 0.01), "p5_L_mediana": snappedf(_pct(p5s, 50.0), 0.01),
			"limiar_p5_L": 15.0 if dia else 10.0,
			"croma_mediana": snappedf(_pct(cromas, 50.0), 0.01), "matiz_mediana": snappedf(_mediana_circular(matizes), 0.1)},
		"px_L_menor_5_total": abaixo5_total, "px_jogo_total": px_jogo_total,
		"px_L_menor_5_%": snappedf(100.0 * abaixo5_total / maxf(1.0, px_jogo_total), 0.01),
		"silhueta": {"quadros_figura": vals.size(), "ok_maior_igual_2": ok,
			"percentagem_ok": snappedf(100.0 * ok / maxf(1.0, vals.size()), 0.1),
			"minimo": snappedf(_pct(vals, 0.0), 0.001), "p5": snappedf(_pct(vals, 5.0), 0.001),
			"mediana": snappedf(_pct(vals, 50.0), 0.001), "figura_fora_da_imagem": nao_visiveis, "por_figura": fig_resumo},
		"figura_luz": {"L_min": snappedf(_pct(fig_L, 0.0), 0.1), "L_mediana": snappedf(_pct(fig_L, 50.0), 0.1),
			"L_max": snappedf(_pct(fig_L, 100.0), 0.1), "px": fig_px, "px_L_maior_90": fig_px90,
			"px_L_maior_90_%": snappedf(100.0 * fig_px90 / maxf(1.0, fig_px), 0.01)},
		"chamadas": {"n": chamadas.size(), "p50": _pct(chamadas, 50.0), "p95": _pct(chamadas, 95.0), "max": _pct(chamadas, 100.0)},
	}


## O quadro de depuração: cada figura numa cor-chave sem luz nem névoa, o céu magenta. Repõe tudo a seguir.
func _depuracao(malhas: Array, env: Environment) -> Image:
	var guardado: Array = []
	for i in malhas.size():
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.albedo_color = CHAVES[i]
		mat.disable_fog = true
		for m in malhas[i]:
			var gi := m as GeometryInstance3D
			guardado.append([gi, gi.material_override, gi.material_overlay])
			gi.material_override = mat
			gi.material_overlay = null
	var bg := env.background_mode
	var bgc := env.background_color
	env.background_mode = Environment.BG_COLOR
	env.background_color = CEU_CHAVE
	await _quadros(2)
	var img := await _imagem()
	for g in guardado:
		(g[0] as GeometryInstance3D).material_override = g[1]
		(g[0] as GeometryInstance3D).material_overlay = g[2]
	env.background_mode = bg
	env.background_color = bgc
	await _quadros(2)
	return img


func _chave(r: int, g: int, b: int, c: Color) -> bool:
	return absi(r - int(c.r * 255.0)) < 24 and absi(g - int(c.g * 255.0)) < 24 and absi(b - int(c.b * 255.0)) < 24


func _analisar(normal: Image, depur: Image, n_fig: int) -> Dictionary:
	var w := normal.get_width()
	var hh := normal.get_height()
	var dn := normal.get_data()
	var dd := depur.get_data()
	var total := w * hh
	# rótulo por píxel: -2 céu, -1 jogo, 0..n-1 figura
	var rot := PackedInt32Array()
	rot.resize(total)
	var hist := PackedInt32Array()
	hist.resize(1001)
	var Lpx := PackedFloat32Array()
	Lpx.resize(total)
	var Ypx := PackedFloat32Array()
	Ypx.resize(total)
	var n_jogo := 0
	var abaixo5 := 0
	var fig_soma := PackedFloat32Array()
	fig_soma.resize(n_fig)
	var fig_n := PackedInt32Array()
	fig_n.resize(n_fig)
	var fig_px := 0
	var fig_px90 := 0
	for p in total:
		var k := p * 3
		var r := dd[k]
		var g := dd[k + 1]
		var b := dd[k + 2]
		var lab := -1
		if r > 230 and g < 25 and b > 230:
			lab = -2
		else:
			for i in n_fig:
				if _chave(r, g, b, CHAVES[i]):
					lab = i
					break
		rot[p] = lab
		var y := 0.2126 * _lin[dn[k]] + 0.7152 * _lin[dn[k + 1]] + 0.0722 * _lin[dn[k + 2]]
		Ypx[p] = y
		if lab == -2:
			continue
		var L := 116.0 * _f_lab(y) - 16.0
		Lpx[p] = L
		hist[clampi(int(L * 10.0), 0, 1000)] += 1
		n_jogo += 1
		if L < 5.0:
			abaixo5 += 1
		if lab >= 0:
			fig_soma[lab] += y
			fig_n[lab] += 1
			fig_px += 1
			if L >= 90.0:
				fig_px90 += 1
	# p25 dos píxeis de jogo -> a sombra; p5 de L* dentro dela; croma e matiz
	var p25 := _pct_hist(hist, n_jogo, 25.0)
	var hist_s := PackedInt32Array()
	hist_s.resize(1001)
	var n_s := 0
	var cromas := PackedFloat32Array()
	var matizes := PackedFloat32Array()
	var passo := 0
	for p in total:
		if rot[p] == -2 or Lpx[p] > p25:
			continue
		hist_s[clampi(int(Lpx[p] * 10.0), 0, 1000)] += 1
		n_s += 1
		passo += 1
		if passo % 7 == 0:  # croma e matiz numa amostra de 1 em 7 (são medianas)
			var k := p * 3
			var ab := _ab(dn[k], dn[k + 1], dn[k + 2])
			cromas.append(ab.length())
			matizes.append(fposmod(rad_to_deg(atan2(ab.y, ab.x)), 360.0))
	var p5_s := _pct_hist(hist_s, n_s, 5.0)
	# silhueta por figura
	var contrastes: Array = []
	for i in n_fig:
		contrastes.append(_contraste(rot, Ypx, w, hh, i))
	var fig_L := PackedFloat32Array()
	for i in n_fig:
		fig_L.append(116.0 * _f_lab(fig_soma[i] / maxf(1.0, fig_n[i])) - 16.0 if fig_n[i] > 0 else -1.0)
	return {"fig_L": fig_L, "fig_px": fig_px, "fig_px90": fig_px90, "sombra_p5_L": p5_s, "sombra_croma": _pct(cromas, 50.0), "sombra_matiz": _mediana_circular(matizes),
		"px_L_menor_5": abaixo5, "px_jogo": n_jogo, "contrastes": contrastes}


func _contraste(rot: PackedInt32Array, Ypx: PackedFloat32Array, w: int, h: int, i: int) -> float:
	var x0 := w
	var y0 := h
	var x1 := -1
	var y1 := -1
	var n := 0
	var soma_f := 0.0
	for y in h:
		var base := y * w
		for x in w:
			if rot[base + x] == i:
				n += 1
				soma_f += Ypx[base + x]
				x0 = mini(x0, x)
				x1 = maxi(x1, x)
				y0 = mini(y0, y)
				y1 = maxi(y1, y)
	if n < MIN_PX_FIGURA:
		return -1.0
	var bx0 := maxi(0, x0 - ANEL_PX)
	var by0 := maxi(0, y0 - ANEL_PX)
	var bx1 := mini(w - 1, x1 + ANEL_PX)
	var by1 := mini(h - 1, y1 + ANEL_PX)
	var bw := bx1 - bx0 + 1
	var bh := by1 - by0 + 1
	# dilatação quadrada de ANEL_PX: primeiro em x, depois em y
	var dx := PackedByteArray()
	dx.resize(bw * bh)
	for y in bh:
		var ultimo := -100000
		for x in bw:
			if rot[(by0 + y) * w + bx0 + x] == i:
				ultimo = x
			if x - ultimo <= ANEL_PX:
				dx[y * bw + x] = 1
		ultimo = 100000
		for x in range(bw - 1, -1, -1):
			if rot[(by0 + y) * w + bx0 + x] == i:
				ultimo = x
			if ultimo - x <= ANEL_PX:
				dx[y * bw + x] = 1
	var soma_a := 0.0
	var n_a := 0
	for x in bw:
		var ultimo := -100000
		var col := PackedByteArray()
		col.resize(bh)
		for y in bh:
			if dx[y * bw + x] == 1:
				ultimo = y
			if y - ultimo <= ANEL_PX:
				col[y] = 1
		ultimo = 100000
		for y in range(bh - 1, -1, -1):
			if dx[y * bw + x] == 1:
				ultimo = y
			if ultimo - y <= ANEL_PX:
				col[y] = 1
		for y in bh:
			if col[y] == 1:
				var p := (by0 + y) * w + bx0 + x
				if rot[p] < 0:  # nem esta nem outra figura
					soma_a += Ypx[p]
					n_a += 1
	if n_a == 0:
		return -1.0
	var l1 := soma_f / float(n)
	var l2 := soma_a / float(n_a)
	return (maxf(l1, l2) + 0.05) / (minf(l1, l2) + 0.05)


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
		sx += cos(deg_to_rad(g))
		sy += sin(deg_to_rad(g))
	var media := fposmod(rad_to_deg(atan2(sy, sx)), 360.0)
	# a «mediana circular» aqui: os ângulos desenrolados à volta da média, e a mediana deles
	var d := PackedFloat32Array()
	for g in graus:
		d.append(fposmod(g - media + 180.0, 360.0) - 180.0)
	return fposmod(media + _pct(d, 50.0), 360.0)
