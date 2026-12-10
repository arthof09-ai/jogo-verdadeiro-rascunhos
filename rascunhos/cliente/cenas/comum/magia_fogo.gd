extends Node3D
## magia_fogo.gd — a magia de FOGO da mesa (bancada da Ordem FOGO-SMALL-MAGIC): a conjuração com CARGA do
## Small Magic (MIT, v2.2.1) refeita com a língua visual DO JOGO — os materiais sem luz e os flipbooks gerados
## em código do feedback_golpe.gd, a cor de fogo da tabela única (Apresentacao.COR_FOGO) e as luzes pontuais
## que a cena já usa. Do original só vem o COMPORTAMENTO (medido em src/spells.js e src/fire.js):
##
##   - CARGA: 0,25 s de graça e 1,1 s até cheia — fracao_carga(t) = clamp((t − 0,25)/1,1). A bola CRESCE com a
##     carga (raio 0,10 → 0,40 m) e a luz acompanha.
##   - VOO: velocidade 36 − 12·carga (mais carga = maior e MAIS LENTO), com compensação para cair no ponto
##     mirado. Na arena de 30 m o tempo de voo é re-escalado (×3,2, preso a 0,7–1,8 s) para o arco se LER —
##     a lei (a relação carga↔velocidade) é a do original, a escala é a da nossa mesa.
##   - IMPACTO: explosão de partículas 70 + 150·carga, raio 1,5 + 2,3·carga; acende a casa do impacto.
##   - PROPAGAÇÃO (versão LEVE, palavra do Mestre): o fogo pega às casas vizinhas com atraso (1–2 passos) e
##     cada casa que arde deixa o chão MARCADO QUEIMADO (o disco escuro fica). A simulação celular completa
##     do src/fire.js (combustível/calor/vento) NÃO foi portada — só o comportamento visível essencial.
##
## Só apresentação: não lê nem escreve estado de jogo; quem chama decide a mão, o alvo e o momento.

const Apresentacao := preload("res://dados/apresentacao.gd")

## A carga: graça e tempo até cheia (s), do original.
const GRACA_S := 0.25
const CARGA_S := 1.1
## O voo: velocidade (m/s) = VEL_BASE − VEL_CARGA·carga; gravidade do arco (m/s²).
const VEL_BASE := 36.0
const VEL_CARGA := 12.0
const GRAVIDADE := 9.8
## O re-escalonamento do tempo de voo para a arena de 30 m (ver o cabeçalho).
const ESCALA_VOO := 3.2
const VOO_MIN_S := 0.7
const VOO_MAX_S := 1.8
## O impacto: partículas = PART_BASE + PART_CARGA·carga; raio (m) = RAIO_BASE + RAIO_CARGA·carga.
const PART_BASE := 70.0
const PART_CARGA := 150.0
const RAIO_BASE := 1.5
const RAIO_CARGA := 2.3
## A bola: raio (m) = BOLA_BASE + BOLA_CARGA·carga.
const BOLA_BASE := 0.10
const BOLA_CARGA := 0.30
## As cores: o miolo quente, o fogo da tabela única e a brasa funda.
const COR_MIOLO := Color(1.0, 0.74, 0.32)
const COR_CHAMA := Color(Apresentacao.COR_FOGO.r, Apresentacao.COR_FOGO.g, Apresentacao.COR_FOGO.b, 1.0)
const COR_BRASA := Color(0.62, 0.12, 0.02)

signal impactou(ponto: Vector3, fracao: float)

var _estado := "parada"   # "parada" | "carga" | "voo"
var _tempo_carga := 0.0
var _mao := Vector3.ZERO
var _relogio := 0.0

var _proj: Node3D          # o projéctil (bola + núcleo + luz + rasto), criado na primeira carga
var _bola: MeshInstance3D
var _nucleo: MeshInstance3D
var _luz: OmniLight3D
var _brasas: CPUParticles3D
var _rasto: CPUParticles3D

var _voo := {}             # {origem, alvo, t, duracao, fracao}
var _acesos: Array = []    # [{no: CPUParticles3D, fim: float}] — as chamas vivas
var _espalhar: Array = []  # [{aos: float, ponto, fracao, duracao, passos}] — propagações agendadas
var _descartar: Array = [] # [{no: Node, aos: float}] — nós temporários a libertar

static var _tex_disco: Texture2D
static var _tex_manchas: Texture2D


static func fracao_carga(tempo_segurado: float) -> float:
	return clampf((tempo_segurado - GRACA_S) / CARGA_S, 0.0, 1.0)


static func velocidade(fracao: float) -> float:
	return VEL_BASE - VEL_CARGA * fracao


static func raio_impacto(fracao: float) -> float:
	return RAIO_BASE + RAIO_CARGA * fracao


func fracao_atual() -> float:
	return fracao_carga(_tempo_carga)


## Começa a carga: a bola nasce na mão (definir_mao, todos os quadros) e cresce com fracao_carga.
func comecar_carga() -> void:
	_criar_projetil()
	_estado = "carga"
	_tempo_carga = 0.0
	_proj.visible = true
	_brasas.emitting = true
	_rasto.emitting = false
	_atualizar_bola()


## A posição da mão de quem conjura, neste quadro (a bancada tira-a do osso da mão).
func definir_mao(p: Vector3) -> void:
	_mao = p
	if _estado == "carga" and is_instance_valid(_proj):
		_proj.global_position = p


## Lança a bola que está a carregar para `alvo`: o arco é resolvido para cair exactamente lá.
func lancar(alvo: Vector3) -> void:
	if _estado != "carga":
		return
	var f := fracao_atual()
	var origem: Vector3 = _proj.global_position
	var dist := Vector2(alvo.x - origem.x, alvo.z - origem.z).length()
	var duracao := clampf(dist / velocidade(f) * ESCALA_VOO, VOO_MIN_S, VOO_MAX_S)
	_voo = {"origem": origem, "alvo": alvo, "t": 0.0, "duracao": duracao, "fracao": f}
	_estado = "voo"
	_brasas.emitting = false
	_rasto.emitting = true


func _process(delta: float) -> void:
	_relogio += delta
	if _estado == "carga":
		_tempo_carga += delta
		_atualizar_bola()
	elif _estado == "voo":
		_avancar_voo(delta)
	# propagações agendadas
	for i in range(_espalhar.size() - 1, -1, -1):
		var e: Dictionary = _espalhar[i]
		if _relogio >= float(e["aos"]):
			_espalhar.remove_at(i)
			acender(e["ponto"], e["fracao"], e["duracao"], int(e["passos"]))
	# chamas que acabaram: apagam-se e o nó sai passado um segundo
	for i in range(_acesos.size() - 1, -1, -1):
		var a: Dictionary = _acesos[i]
		if _relogio >= float(a["fim"]):
			(a["no"] as CPUParticles3D).emitting = false
			_descartar.append({"no": a["no"], "aos": _relogio + 1.0})
			_acesos.remove_at(i)
	# nós temporários (explosões, flashes)
	for i in range(_descartar.size() - 1, -1, -1):
		var d: Dictionary = _descartar[i]
		if _relogio >= float(d["aos"]):
			if is_instance_valid(d["no"]):
				(d["no"] as Node).queue_free()
			_descartar.remove_at(i)
	# a luz da bola respira (a chama nunca está quieta: dois ritmos somados, como nos vagalumes)
	if is_instance_valid(_luz) and _estado != "parada":
		var f := fracao_atual() if _estado == "carga" else float(_voo.get("fracao", 1.0))
		_luz.light_energy = (0.6 + 1.9 * f) * (1.0 + 0.07 * sin(_relogio * 23.0) + 0.05 * sin(_relogio * 37.7))


# ------------------------------------------------------------------ a bola e o voo

func _criar_projetil() -> void:
	if is_instance_valid(_proj):
		return
	_proj = Node3D.new()
	_proj.name = "ProjetilDeFogo"
	add_child(_proj)
	var mat_fora := StandardMaterial3D.new()
	mat_fora.albedo_color = Color(0.82, 0.30, 0.04)
	mat_fora.emission_enabled = true
	mat_fora.emission = Color(1.0, 0.45, 0.10)
	mat_fora.emission_energy_multiplier = 0.85
	_bola = MeshInstance3D.new()
	_bola.name = "Bola"
	var esfera := SphereMesh.new()
	esfera.radius = 1.0
	esfera.height = 2.0
	esfera.radial_segments = 24
	esfera.rings = 16
	_bola.mesh = esfera
	_bola.material_override = mat_fora
	_proj.add_child(_bola)
	var mat_miolo := StandardMaterial3D.new()
	mat_miolo.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_miolo.albedo_color = COR_MIOLO
	_nucleo = MeshInstance3D.new()
	_nucleo.name = "Miolo"
	_nucleo.mesh = esfera
	_nucleo.material_override = mat_miolo
	_nucleo.scale = Vector3.ONE * 0.55
	_proj.add_child(_nucleo)
	_luz = OmniLight3D.new()
	_luz.name = "LuzDaBola"
	_luz.light_color = Color(1.0, 0.55, 0.18)
	_luz.omni_range = 5.0
	_proj.add_child(_luz)
	# as brasas que se juntam à volta da bola enquanto carrega
	_brasas = _particulas({
		"amount": 26, "lifetime": 0.55, "local_coords": true,
		"emission_shape": CPUParticles3D.EMISSION_SHAPE_SPHERE, "emission_sphere_radius": 0.5,
		"direction": Vector3.ZERO, "spread": 180.0, "gravity": Vector3.ZERO,
		"vel_min": 0.05, "vel_max": 0.22, "tam": 0.05})
	_brasas.name = "BrasasDaCarga"
	_proj.add_child(_brasas)
	# o rasto do voo (fica no mundo: local_coords desligado)
	_rasto = _particulas({
		"amount": 110, "lifetime": 0.32, "local_coords": false,
		"emission_shape": CPUParticles3D.EMISSION_SHAPE_POINT,
		"direction": Vector3.ZERO, "spread": 180.0, "gravity": Vector3.ZERO,
		"vel_min": 0.0, "vel_max": 0.15, "tam": 0.13})
	_rasto.name = "Rasto"
	_rasto.emitting = false
	_proj.add_child(_rasto)


func _atualizar_bola() -> void:
	var f := fracao_atual()
	var r := BOLA_BASE + BOLA_CARGA * f
	var pulso := 1.0 + 0.05 * sin(_relogio * 13.0) * f
	_bola.scale = Vector3.ONE * r * pulso
	_nucleo.scale = Vector3.ONE * r * 0.55 * pulso
	_luz.omni_range = 2.5 + 4.0 * f
	_brasas.emission_sphere_radius = r * 1.9
	_rasto.amount = int(80.0 + 60.0 * f)


func _avancar_voo(delta: float) -> void:
	_voo["t"] = float(_voo["t"]) + delta
	var t: float = _voo["t"]
	var duracao: float = _voo["duracao"]
	var origem: Vector3 = _voo["origem"]
	var alvo: Vector3 = _voo["alvo"]
	if t >= duracao:
		_proj.global_position = alvo
		_impacto(alvo, float(_voo["fracao"]))
		return
	var u := t / duracao
	var pos := origem.lerp(alvo, u)
	# o arco: sobe e desce uma parábola com o pico a meio (0,5·g·(T/2)² com a gravidade da lei)
	pos.y = lerpf(origem.y, alvo.y, u) + 0.5 * GRAVIDADE * (duracao * 0.5) * (duracao * 0.5) * 4.0 * u * (1.0 - u)
	_proj.global_position = pos


# ------------------------------------------------------------------ o impacto e o fogo no chão

func _impacto(ponto: Vector3, f: float) -> void:
	_estado = "parada"
	_proj.visible = false
	_rasto.emitting = false
	# a explosão de partículas (a conta do original: 70 + 150·carga)
	var expl := _particulas({
		"amount": int(PART_BASE + PART_CARGA * f), "lifetime": 0.8, "one_shot": true,
		"emission_shape": CPUParticles3D.EMISSION_SHAPE_SPHERE, "emission_sphere_radius": 0.25,
		"direction": Vector3(0, 1, 0), "spread": 90.0, "gravity": Vector3(0, -2.5, 0),
		"vel_min": 2.2, "vel_max": 3.0 + 3.5 * f, "tam": 0.20})
	expl.global_position = ponto + Vector3(0, 0.25, 0)
	add_child(expl)
	expl.emitting = true
	_descartar.append({"no": expl, "aos": _relogio + 1.6})
	# o clarão: uma luz forte que se apaga num quarto de segundo
	var flash := OmniLight3D.new()
	flash.light_color = Color(1.0, 0.6, 0.22)
	flash.light_energy = 4.0 + 5.0 * f
	flash.omni_range = 4.0 + 6.0 * f
	flash.global_position = ponto + Vector3(0, 0.8, 0)
	add_child(flash)
	var tw := flash.create_tween()
	tw.tween_property(flash, "light_energy", 0.0, 0.28).set_ease(Tween.EASE_OUT)
	tw.tween_callback(flash.queue_free)
	acender(ponto, f, 5.0, 1)
	impactou.emit(ponto, f)


## Acende a casa de `ponto` (o centro da chama): arde `duracao` s e deixa o chão queimado. Com `passos` > 0,
## agenda a propagação para duas casas vizinhas (a versão leve da propagação celular do original).
func acender(ponto: Vector3, f: float, duracao: float, passos: int) -> void:
	var chama := _particulas({
		"amount": 64, "lifetime": 0.75, "local_coords": false,
		"emission_shape": CPUParticles3D.EMISSION_SHAPE_SPHERE, "emission_sphere_radius": 0.45,
		"direction": Vector3(0, 1, 0), "spread": 16.0, "gravity": Vector3(0, 1.6, 0),
		"vel_min": 0.9, "vel_max": 1.9, "tam": 0.36})
	chama.global_position = ponto + Vector3(0, 0.08, 0)
	add_child(chama)
	chama.emitting = true
	_acesos.append({"no": chama, "fim": _relogio + duracao})
	marcar_queimado(ponto, raio_impacto(f) * 0.62)
	if passos > 0:
		var vizinhos := [Vector3(1.5, 0, 0), Vector3(0, 0, -1.5)]
		for i in vizinhos.size():
			var v: Vector3 = vizinhos[i]
			var destino := Vector3(ponto.x + v.x, ponto.y, ponto.z + v.z)
			_espalhar.append({"aos": _relogio + 1.6 + 1.3 * float(i), "ponto": destino,
				"fracao": f * 0.8, "duracao": duracao * 0.75, "passos": passos - 1})


## O chão queimado: um disco escuro de borda esfiapada que fica (a marca do mundo, como o `world.mark`).
func marcar_queimado(ponto: Vector3, raio: float) -> void:
	var mi := MeshInstance3D.new()
	var plano := PlaneMesh.new()
	plano.size = Vector2(raio * 2.0, raio * 2.0)
	mi.mesh = plano
	var mat := StandardMaterial3D.new()
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_texture = _textura_queimado()
	mat.albedo_color = Color(1, 1, 1, 0.0)
	mi.material_override = mat
	mi.global_position = ponto + Vector3(0, 0.03, 0)
	add_child(mi)
	var tw := mi.create_tween()
	tw.tween_property(mat, "albedo_color:a", 0.92, 1.2).set_ease(Tween.EASE_IN)


# ------------------------------------------------------------------ a fábrica de partículas

## Um emissor CPUParticles com o cartão macio da casa e a rampa miolo→chama→brasa. As chaves de `cfg` são as
## abreviaturas usadas nas chamadas acima; o resto fica nos valores por omissão sensatos da bancada.
func _particulas(cfg: Dictionary) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.amount = int(cfg.get("amount", 32))
	p.lifetime = float(cfg.get("lifetime", 0.6))
	p.one_shot = bool(cfg.get("one_shot", false))
	if p.one_shot:
		p.explosiveness = 0.92
	p.local_coords = bool(cfg.get("local_coords", true))
	p.emission_shape = int(cfg.get("emission_shape", CPUParticles3D.EMISSION_SHAPE_POINT))
	if cfg.has("emission_sphere_radius"):
		p.emission_sphere_radius = float(cfg["emission_sphere_radius"])
	p.direction = cfg.get("direction", Vector3(0, 1, 0))
	p.spread = float(cfg.get("spread", 25.0))
	p.gravity = cfg.get("gravity", Vector3.ZERO)
	p.initial_velocity_min = float(cfg.get("vel_min", 0.5))
	p.initial_velocity_max = float(cfg.get("vel_max", 1.0))
	p.damping_min = 0.8
	p.damping_max = 1.6
	p.scale_amount_min = 0.7
	p.scale_amount_max = 1.3
	var curva := Curve.new()
	curva.add_point(Vector2(0.0, 0.55))
	curva.add_point(Vector2(0.30, 1.15))
	curva.add_point(Vector2(1.0, 0.15))
	p.scale_amount_curve = curva
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.35, 1.0])
	grad.colors = PackedColorArray([COR_MIOLO, COR_CHAMA, Color(COR_BRASA.r, COR_BRASA.g, COR_BRASA.b, 0.0)])
	p.color_ramp = grad
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE * float(cfg.get("tam", 0.2))
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	mat.vertex_color_use_as_albedo = true   # sem isto a rampa de cor das partículas não chega ao cartão
	mat.albedo_texture = _textura_disco()
	p.mesh = quad
	quad.material = mat
	p.visibility_aabb = AABB(Vector3.ONE * -12.0, Vector3.ONE * 24.0)
	return p


## O cartão macio (disco radial: cheio no centro, some na borda) — gerado em código, como o flipbook do golpe.
static func _textura_disco() -> Texture2D:
	if _tex_disco != null:
		return _tex_disco
	var q := 64
	var img := Image.create(q, q, false, Image.FORMAT_RGBA8)
	var c := Vector2(q, q) * 0.5
	for y in q:
		for x in q:
			var d := (Vector2(x + 0.5, y + 0.5) - c).length() / (q * 0.5)
			var a := clampf(1.0 - d, 0.0, 1.0)
			img.set_pixel(x, y, Color(1, 1, 1, a * a))
	_tex_disco = ImageTexture.create_from_image(img)
	return _tex_disco


## A mancha do queimado: escura no centro, a borda quebra-se em manchas (ruído simples por anéis e ângulos).
static func _textura_queimado() -> Texture2D:
	if _tex_manchas != null:
		return _tex_manchas
	var q := 128
	var img := Image.create(q, q, false, Image.FORMAT_RGBA8)
	var c := Vector2(q, q) * 0.5
	for y in q:
		for x in q:
			var d := Vector2(x + 0.5, y + 0.5) - c
			var r := d.length() / (q * 0.5)
			var ang := d.angle()
			var quebra := 0.82 + 0.18 * sin(ang * 5.0 + r * 9.0) * sin(ang * 3.0 - r * 5.0)
			var a := clampf((quebra - r) / 0.35, 0.0, 1.0) * clampf(1.15 - r, 0.0, 1.0)
			var escuro := lerpf(0.16, 0.02, clampf(r * 1.4, 0.0, 1.0))
			img.set_pixel(x, y, Color(escuro, escuro * 0.8, escuro * 0.6, a))
	_tex_manchas = ImageTexture.create_from_image(img)
	return _tex_manchas
