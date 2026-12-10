extends SceneTree
## Bancada do FOGO (Ordem FOGO-SMALL-MAGIC): a magia de fogo (cenas/comum/magia_fogo.gd) posta em cena na
## arena DO JOGO, para o Mestre VER — a personagem a PREPARAR a magia (o braço levanta-se, a bola de fogo
## forma-se e CRESCE na mão, com a luz a acompanhar), o LANÇAMENTO para o ponto escolhido (o manequim-alvo
## com o marcador de alvo do jogo) e o IMPACTO, com o fogo a pegar às casas vizinhas e o chão queimado.
## O arranjo é de DEMONSTRAÇÃO (como o da bancada da grama): os manequins de prova, o guião e a câmara não
## são o jogo; a magia, a arena, o feedback do golpe e o marcador são os do jogo.
##
## Corre COM render e --write-movie — nunca com --headless (que não desenha):
##   godot --path cliente --resolution 1280x720 --fixed-fps 30 --write-movie <saida>/prova-fogo.avi \
##     -s res://testes/video_fogo.gd -- --saida=<saida>
## Deixa em <saida>: as capturas <t>_<nome>.png dos momentos-chave e o resumo_fogo.json (o que se mostrou).

const CENA := "res://cenas/arena/arena.tscn"
const GLB := "res://testes/manequim/andar-v3.glb"
const MagiaFogo := preload("res://cenas/comum/magia_fogo.gd")
const FeedbackGolpe := preload("res://cenas/comum/feedback_golpe.gd")
const MarcadorAlvo := preload("res://cenas/comum/marcador_alvo.gd")
const Relevo := preload("res://mapa/floresta/relevo_floresta.gd")
const DT := 1.0 / 30.0

## As posições (mundo): quem conjura e o ponto escolhido (o manequim-alvo).
const POS_CONJURADORA := Vector2(-4.2, 1.2)
const POS_ALVO := Vector2(2.6, -1.6)
## O guião: [início da carga, lançamento] de cada conjuração (a 1ª a meia carga, a 2ª a carga cheia).
const CONJURACOES := [[1.8, 2.655], [8.4, 9.75]]
const FIM := 17.5

var _saida := ""
var _arena: Node3D
var _feitico: Node3D
var _feedback: Node3D
var _conjuradora: Node3D
var _esqueleto: Skeleton3D
var _ombro := -1
var _mao := -1
var _pose_base: Transform3D
var _q_carga: Quaternion
var _q_baixa: Quaternion
var _alvo_raiz: Node3D
var _ponto_alvo := Vector3.ZERO
var _t := 0.0
var _feito := {}
var _capturas: Array = [
	[2.45, "carga-a-crescer"], [2.62, "carga-cheia"], [3.05, "voo"], [3.62, "impacto"],
	[6.30, "propagacao"], [9.60, "carga-grande"], [10.80, "impacto-grande"], [16.50, "chao-queimado"]]
var _capturas_feitas := 0
var _cam_chaves: Array = []


func _init() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--saida="):
			_saida = a.trim_prefix("--saida=")
	if _saida == "":
		_saida = OS.get_user_data_dir().path_join("fogo")
	DirAccess.make_dir_recursive_absolute(_saida)
	process_frame.connect(_comecar, CONNECT_ONE_SHOT)


func _ponto(p: Vector2) -> Vector3:
	return Vector3(p.x, Relevo.altura(p.x, p.y), p.y)


func _comecar() -> void:
	print("== bancada do fogo · saída ", _saida, " · render: ", RenderingServer.get_video_adapter_name(), " ==")
	if DisplayServer.get_name() == "headless":
		printerr("a bancada do fogo precisa de janela (GPU): não corre com --headless")
		quit(1)
		return
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_VIEWPORT
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
	root.content_scale_size = Vector2i(1280, 720)
	var rede = root.get_node("/root/Rede")
	rede.persistir = false
	rede._ativo = true
	root.get_node("/root/Estado").aplicar_snapshot({"v": 2, "type": "ROOM_SNAPSHOT", "roomId": "demo-fogo", "seq": 1,
		"revision": 5, "fase": "combate", "rodada": 1, "mapa": {"largura": 20, "altura": 20, "casaM": 1.5},
		"figuras": [
			{"id": "fA", "nomePublico": "Ong", "x": 2, "y": 16, "lado": "jogadora", "orientacao": "N", "visivel": "de_pe"},
			{"id": "fC", "nomePublico": "Lobo", "x": 17, "y": 3, "lado": "criatura", "orientacao": "S", "visivel": "de_pe"}],
		"vezId": "fA", "propria": {"figuraId": "fA"}, "ambiente": {}})
	_arena = (load(CENA) as PackedScene).instantiate()
	root.add_child(_arena)
	await process_frame
	await process_frame
	_arena.get_node("HUD").visible = false
	_arena._perfis.aplicar("medio")
	_ponto_alvo = _ponto(POS_ALVO)
	# uma mancha de relva alta à volta do ponto escolhido: é ela que pega fogo
	_arena.mapa.definir_manchas_relva([{"rect": Rect2(0.6, -3.6, 4.0, 4.0), "altura": 0.5}])
	_por_conjuradora()
	_por_alvo()
	# a magia e o feedback do golpe, os do jogo
	_feitico = MagiaFogo.new()
	_feitico.name = "MagiaFogo"
	_arena.add_child(_feitico)
	_feitico.impactou.connect(_ao_impacto)
	_feedback = FeedbackGolpe.new()
	_feedback.name = "Feedback"
	_feedback.nos_das_figuras = func(id: String) -> Node3D: return _alvo_raiz if id == "alvo" else null
	_arena.add_child(_feedback)
	_preparar_camara()
	process_frame.connect(_quadro)
	print("[fogo] cena pronta: conjuradora ", _ponto(POS_CONJURADORA), " · alvo ", _ponto_alvo)


func _novo_manequim() -> Node3D:
	var doc := GLTFDocument.new()
	var estado := GLTFState.new()
	if doc.append_from_file(GLB, estado) != OK:
		printerr("o manequim não abriu")
		quit(1)
		return null
	var man := doc.generate_scene(estado)
	var anim := man.find_child("AnimationPlayer", true, false) as AnimationPlayer
	anim.get_animation("andar_v3").loop_mode = Animation.LOOP_LINEAR
	anim.play("andar_v3")
	anim.speed_scale = 0.0   # de pé, quieto: quem se mexe é a pose do braço e a magia
	return man


func _por_conjuradora() -> void:
	_conjuradora = _novo_manequim()
	_conjuradora.name = "Conjuradora"
	_arena.add_child(_conjuradora)
	_conjuradora.position = _ponto(POS_CONJURADORA)
	var rumo := (POS_ALVO - POS_CONJURADORA).normalized()
	_conjuradora.rotation.y = atan2(-rumo.x, -rumo.y)
	_esqueleto = _conjuradora.find_children("*", "Skeleton3D", true, false)[0]
	_ombro = _esqueleto.find_bone("upperarm_r")
	_mao = _esqueleto.find_bone("hand_r")
	_pose_base = _esqueleto.get_bone_global_pose(_ombro)
	# a pose da carga (medida na bancada de pose): o braço levanta-se e roda para cima, a reunir poder
	var r := Basis.IDENTITY
	for par: Array in [[Vector3(0, 1, 0), -55.0], [Vector3(0, 0, 1), -100.0]]:
		r = Basis(par[0], deg_to_rad(float(par[1]))) * r
	_q_carga = Quaternion(r)
	_q_baixa = Quaternion(Basis(Vector3(0, 0, 1), deg_to_rad(-35.0)))


func _por_alvo() -> void:
	# a estrutura que o feedback do golpe espera: raiz → «Marcador» → «Pivo» → corpo
	_alvo_raiz = Node3D.new()
	_alvo_raiz.name = "FiguraAlvo"
	_alvo_raiz.set_meta("altura_m", 1.9)
	var marcador := Node3D.new()
	marcador.name = "Marcador"
	_alvo_raiz.add_child(marcador)
	var pivo := Node3D.new()
	pivo.name = "Pivo"
	marcador.add_child(pivo)
	var man := _novo_manequim()
	man.name = "ManequimAlvo"
	pivo.add_child(man)
	_arena.add_child(_alvo_raiz)
	_alvo_raiz.position = _ponto_alvo
	var rumo := (POS_CONJURADORA - POS_ALVO).normalized()
	_alvo_raiz.rotation.y = atan2(-rumo.x, -rumo.y)
	# o marcador de alvo DO JOGO à volta dele: é o ponto que ela escolheu
	var marca := MarcadorAlvo.criar()
	_alvo_raiz.add_child(marca)
	MarcadorAlvo.seguir(marca, _alvo_raiz)


func _preparar_camara() -> void:
	var meio := (_ponto(POS_CONJURADORA) + _ponto_alvo) * 0.5 + Vector3(0, 0.8, 0)
	var cabeca := _ponto(POS_CONJURADORA) + Vector3(0, 1.15, 0)
	var alvo := _ponto_alvo + Vector3(0, 0.6, 0)
	_cam_chaves = [
		[0.0, meio, 45.0, 38.0, 13.0], [1.8, meio, 45.0, 38.0, 13.0],
		[2.6, cabeca, 45.0, 24.0, 4.4], [3.1, cabeca, 45.0, 24.0, 4.4],
		[4.3, alvo, 45.0, 32.0, 7.5], [6.8, alvo, 45.0, 32.0, 7.5],
		[7.6, meio, 45.0, 36.0, 10.0], [8.4, meio, 45.0, 36.0, 10.0],
		[9.2, cabeca, 45.0, 24.0, 4.4], [10.1, cabeca, 45.0, 24.0, 4.4],
		[11.4, alvo, 45.0, 32.0, 7.5], [13.5, meio, 45.0, 38.0, 11.5],
		[FIM, meio, 45.0, 38.0, 11.5]]
	var cam = _arena.camera
	cam.zoom_max = 8.0   # a bancada afrouxa o limite do zoom para o grande plano da conjuração
	cam.definir_modo(1)


func _camara_em(t: float) -> void:
	var a: Array = _cam_chaves[0]
	var b: Array = _cam_chaves[_cam_chaves.size() - 1]
	for i in range(_cam_chaves.size() - 1):
		if t >= float(_cam_chaves[i][0]) and t <= float(_cam_chaves[i + 1][0]):
			a = _cam_chaves[i]
			b = _cam_chaves[i + 1]
			break
	var u := 1.0
	if float(b[0]) > float(a[0]):
		u = clampf((t - float(a[0])) / (float(b[0]) - float(a[0])), 0.0, 1.0)
	u = u * u * (3.0 - 2.0 * u)
	var cam = _arena.camera
	cam.foco = (a[1] as Vector3).lerp(b[1], u)
	cam.rumo = lerpf(float(a[2]), float(b[2]), u)
	cam.inclinacao = lerpf(float(a[3]), float(b[3]), u)
	cam.definir_zoom(cam.distancia_no_zoom_1 / lerpf(float(a[4]), float(b[4]), u))
	cam._saltar()


func _pose_em(t: float) -> Array:
	# [peso, quaternião]: sobe para a carga, varre para baixo no lançamento, e assenta
	for c: Array in CONJURACOES:
		var ini := float(c[0])
		var lan := float(c[1])
		if t >= ini and t < lan:
			return [clampf((t - ini) / 0.3, 0.0, 1.0), _q_carga]
		if t >= lan and t < lan + 0.45:
			return [1.0, _q_carga.slerp(_q_baixa, (t - lan) / 0.45)]
		if t >= lan + 0.45 and t < lan + 0.95:
			return [1.0 - (t - lan - 0.45) / 0.5, _q_baixa]
	return [0.0, _q_carga]


func _pos_mao() -> Vector3:
	return (_esqueleto.global_transform * _esqueleto.get_bone_global_pose(_mao)).origin


func _ao_impacto(_ponto_i: Vector3, _f: float) -> void:
	_feedback.golpe("alvo", "")
	print("[fogo] t=", snappedf(_t, 0.01), " impacto · feedback ", _feedback.mostrados)


func _quadro() -> void:
	_t += DT
	# a pose de repouso lê-se depois de o esqueleto assentar (a animação precisa de quadros)
	if not _feito.has("pose") and _t > 0.2:
		_feito["pose"] = true
		_pose_base = _esqueleto.get_bone_global_pose(_ombro)
	# o guião das conjurações
	for i in CONJURACOES.size():
		var c: Array = CONJURACOES[i]
		if not _feito.has("carga" + str(i)) and _t >= float(c[0]):
			_feito["carga" + str(i)] = true
			_feitico.comecar_carga()
			print("[fogo] t=", snappedf(_t, 0.01), " carga ", i + 1, " começa")
		if not _feito.has("lanca" + str(i)) and _t >= float(c[1]):
			_feito["lanca" + str(i)] = true
			_feitico.lancar(_ponto_alvo)
			print("[fogo] t=", snappedf(_t, 0.01), " lançamento ", i + 1, " · carga ", snappedf(_feitico.fracao_atual(), 0.01))
	# a pose do braço e a mão que alimenta a bola
	var pose := _pose_em(_t)
	_esqueleto.set_bone_global_pose_override(_ombro,
		Transform3D(Basis(pose[1]) * _pose_base.basis, _pose_base.origin), float(pose[0]), true)
	_feitico.definir_mao(_pos_mao())
	_camara_em(_t)
	while _capturas_feitas < _capturas.size() and _t >= float(_capturas[_capturas_feitas][0]):
		var img := root.get_texture().get_image()
		var nome := "%s_%s.png" % [str(float(_capturas[_capturas_feitas][0])).replace(".", "_"), str(_capturas[_capturas_feitas][1])]
		img.save_png(_saida.path_join(nome))
		print("[fogo] captura ", nome)
		_capturas_feitas += 1
	if _t >= FIM:
		var f := FileAccess.open(_saida.path_join("resumo_fogo.json"), FileAccess.WRITE)
		f.store_string(JSON.stringify({"duracao_s": _t, "feedback": _feedback.mostrados,
			"conjuracoes": CONJURACOES}, "  "))
		f.close()
		print("[fogo] fim · feedback ", _feedback.mostrados)
		quit(0)
