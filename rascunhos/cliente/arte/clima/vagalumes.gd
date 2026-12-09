extends Node3D
## vagalumes.gd — V2.0c (Plano 2, F6 §4), feitos DE RAIZ. Pontos de luz suaves a flutuar devagar sobre a relva,
## fortes ao anoitecer e de noite, discretos de dia. SÓ APRESENTAÇÃO: não lê estado de jogo nenhum.
##
## Não é um sistema novo: é mais uma NUVEM do sistema de partículas do clima (arte/clima/clima.gd), com a mesma
## receita e o mesmo ciclo de vida:
##   - vive DENTRO do nó do Clima (filho dele): nasce, segue o perfil gráfico (lê `clima.perfil`) e morre com ele;
##   - uma MultiMesh de cartões com a conta toda no vértice (zero trabalho por vagalume na CPU), as instâncias e os
##     pesos sorteados por `Integrador.sortear` / `Integrador.empacotar` e lidos no shader por `clima_pesos`
##     (clima_comum.gdshaderinc) — 1 nó, 1 malha, 1 material: UMA chamada de desenho, sem sombra;
##   - quantos se vêem sobe e desce até ao alvo sem estalo (`visible_instance_count`, como `Clima._mostrar`);
##   - o movimento vem de ACUMULADORES SOMADOS QUADRO A QUADRO na CPU (a lição da REF_85, integrador_vento.gd):
##     nunca «velocidade × tempo total»; mudar um ritmo só muda o que se soma daqui para a frente.
##   - a hora vem do relógio do mundo (ciclo_dia.gd, grupo «relogio_mundo»): `estado()["noite"]` e a elevação do sol.
##
## O MOVIMENTO (lei do movimento único: deriva lenta e contínua, sem ciclo mecânico que se repita à vista):
##   3 canais. Em cada canal c um rumo θ_c roda com uma velocidade que ela própria varia (ω_c × (1 + 0,45 sin ψ_c)),
##   e o canal soma A_c += v_c (cos θ_c, sin θ_c) dt e B_c += u_c cos χ_c dt. Cada vagalume mistura os 3 canais com
##   os seus pesos (−8..8)/8, rodados pelo seu ângulo próprio: rumos e ritmos todos diferentes, contínuos, e — com
##   ω incomensuráveis e moduladas — sem período. Os acumuladores são limitados (rumo que roda sempre para o mesmo
##   lado) e têm uma fuga lenta: o vagalume fica a vaguear à volta do seu sítio, e a precisão não se gasta com as horas.
##   O brilho pulsa pelo mesmo princípio: fases somadas quadro a quadro, misturadas com multiplicadores inteiros.
##
## Uso (é o CampoDaMesa.ligar_clima que o faz, nas duas arenas):
##   var v := Vagalumes.de(clima)                         # o do clima (cria-o na primeira vez; nunca duplica)
##   v.ligar(relogio, zona, altura_chao)                   # o ciclo do dia, a zona (Rect2 x/z) e a altura do chão

const Integrador := preload("res://arte/clima/integrador_vento.gd")
const SH_VAGALUMES: Shader = preload("res://arte/clima/vagalumes.gdshader")
const NOME := "Vagalumes"
const SEMENTE := 4207
## Quantos, por perfil gráfico, na noite cheia (o alvo de dia é uma fracção disto).
const CONTAGEM := {"baixo": 110, "medio": 200, "alto": 300}
## De dia ficam só estes (fracção), e ténues: discretos, não desaparecem de vez.
const FRACAO_DIA := 0.12
const BRILHO_DIA := 0.22
## A faixa de voo, acima do chão (m).
const ALTURA_MIN := 0.30
const ALTURA_MAX := 2.10
## Folga à volta da zona jogável (m): também os há à beira do campo.
const MARGEM_M := 4.0
## A grelha da altura do chão que vai para o shader (amostras por lado).
const LADO_CHAO := 64
## Os canais do movimento: velocidade média do rumo (rad/s), velocidade de deriva (m/s), ritmo vertical.
const OMEGA: Array[float] = [0.113, 0.171, 0.287]
const MODULA: Array[float] = [0.0419, 0.0677, 0.0931]
const DERIVA_M_S: Array[float] = [0.16, 0.12, 0.09]
const OMEGA_SOBE: Array[float] = [0.149, 0.233, 0.371]
const SOBE_M_S: Array[float] = [0.07, 0.05, 0.04]
## O brilho: 2 fases que andam a ritmos incomensuráveis (rad/s).
const OMEGA_BRILHO: Array[float] = [0.61, 0.97]
## Fuga dos acumuladores (1/s): mantém-nos perto da origem sem se notar no movimento.
const FUGA := 0.004
## dt preso, como no Integrador: um engasgo não vira um salto.
const DT_MAXIMO := Integrador.DT_MAXIMO
## Segundos para a contagem ir de 0 ao máximo quando o perfil gráfico muda (a troca não estala).
const SEGUNDOS_TRANSICAO := 4.0
## Uma mudança do «escuro» maior do que isto num só quadro é um salto da hora (não o relógio a andar): assenta logo.
const SALTO_DE_HORA := 0.02

## A cor do vagalume (verde-amarelado quente) e o tamanho do núcleo (m).
@export var cor := Color(0.86, 1.0, 0.45)
@export var tamanho_m: float = 0.15

var perfil := "medio"
## 0 (dia claro) .. 1 (noite): o que a hora dá. Público para os testes e para a medição.
var escuro := 0.0
var _relogio: WeakRef = null
var _zona := Rect2(-15.0, -15.0, 30.0, 30.0)
var _n := 0.0
var _brilho := 0.0
var _nuvem: MultiMeshInstance3D
var _mat: ShaderMaterial
var _theta := PackedFloat32Array([0.0, 2.1, 4.4])
var _psi := PackedFloat32Array([0.0, 1.3, 3.7])
var _chi := PackedFloat32Array([0.5, 2.9, 5.1])
var _a := PackedVector2Array([Vector2.ZERO, Vector2.ZERO, Vector2.ZERO])
var _b := PackedFloat32Array([0.0, 0.0, 0.0])
var _fase := PackedFloat32Array([0.0, 1.7])
var _chao_min := 0.0
var _chao_alcance := 1.0
var _chao_tex: ImageTexture
var _sorteio: Dictionary = {}


## O vagalume do clima `clima` (o nó filho «Vagalumes»): cria-o na primeira vez. Chamar de novo (o mapa refaz-se
## quando a grelha muda de tamanho) devolve o mesmo — nunca há dois.
static func de(clima: Node) -> Node3D:
	var v := clima.get_node_or_null(NOME) as Node3D
	if v == null:
		v = (load("res://arte/clima/vagalumes.gd") as GDScript).new()
		v.name = NOME
		clima.add_child(v)
	return v


func _ready() -> void:
	set_process(true)


## Liga ao relógio do mundo (ciclo_dia.gd ou qualquer nó com estado()), à zona (x/z, m) e à altura do chão.
func ligar(relogio: Node, zona: Rect2, altura_chao: Callable = Callable()) -> void:
	_relogio = weakref(relogio) if relogio != null else null
	_zona = zona
	_criar_nuvem()
	_fazer_chao(altura_chao)
	_ajustar_caixa()
	_atualizar_hora()
	_n = _alvo()
	_brilho = _brilho_alvo()
	_empurrar()


func relogio() -> Node:
	if _relogio == null:
		return null
	var r = _relogio.get_ref()
	return r if r != null and is_instance_valid(r) else null


## O perfil gráfico ("baixo" | "medio" | "alto"). Normalmente vem do Clima (o pai), que o AplicadorPerfil já liga.
func definir_perfil(nome: String) -> void:
	var p := nome.strip_edges().to_lower().replace("é", "e")
	if CONTAGEM.has(p):
		perfil = p


func contagem_alvo() -> int:
	return int(_alvo())


func contagem_atual() -> int:
	return int(_n)


func brilho() -> float:
	return _brilho


func caixa_minimo() -> Vector3:
	return Vector3(_zona.position.x - MARGEM_M, _chao_min, _zona.position.y - MARGEM_M)


func caixa_tamanho() -> Vector3:
	return Vector3(_zona.size.x + 2.0 * MARGEM_M, _chao_alcance + ALTURA_MAX + 1.0, _zona.size.y + 2.0 * MARGEM_M)


func nuvem() -> MultiMeshInstance3D:
	return _nuvem


func _process(delta: float) -> void:
	avancar(delta)


## Um quadro (o _process chama-o; os testes também, sem janela).
func avancar(delta: float) -> void:
	var dt := clampf(delta, 0.0, DT_MAXIMO)
	var pai := get_parent()
	if pai != null and pai.get("perfil") != null:
		definir_perfil(str(pai.get("perfil")))
	var escuro_antes := escuro
	_atualizar_hora()
	# O relógio do mundo já é contínuo (1 min real = 1 h): a contagem e o brilho seguem-no directamente. Um SALTO
	# da hora (pôr a hora à mão, abrir a cena noutra hora) assenta logo, como a luz do mapa assenta. Só a troca de
	# perfil gráfico sobe e desce devagar, sem estalo.
	if absf(escuro - escuro_antes) > SALTO_DE_HORA:
		_n = _alvo()
	else:
		_n = move_toward(_n, _alvo(), maxf(dt * float(CONTAGEM["alto"]) / SEGUNDOS_TRANSICAO, 1.0))
	_brilho = _brilho_alvo()
	# Os acumuladores: só o que ESTE quadro andou.
	var fuga := 1.0 - FUGA * dt
	for c in 3:
		_psi[c] = fposmod(_psi[c] + MODULA[c] * dt, TAU)
		_theta[c] = fposmod(_theta[c] + OMEGA[c] * (1.0 + 0.45 * sin(_psi[c])) * dt, TAU)
		_chi[c] = fposmod(_chi[c] + OMEGA_SOBE[c] * (1.0 + 0.35 * cos(_psi[c] * 2.0 + 1.0)) * dt, TAU)
		_a[c] = _a[c] * fuga + Vector2(cos(_theta[c]), sin(_theta[c])) * DERIVA_M_S[c] * dt
		_b[c] = _b[c] * fuga + cos(_chi[c]) * SOBE_M_S[c] * dt
	for c in 2:
		_fase[c] = fposmod(_fase[c] + OMEGA_BRILHO[c] * dt, TAU)
	_mostrar()
	_empurrar()


## A posição do vagalume `i` AGORA (m, mundo), com a mesma conta do shader — para os testes e a medição.
## Sem o relevo: devolve a altura acima do chão em y.
func posicao(i: int) -> Vector3:
	var s := _sorteio_de()
	var base: Vector3 = s["bases"][i]
	var l: Vector3i = s["l"][i]
	var r: int = s["r"][i]
	var ang := float(r) / 64.0 * TAU
	var rot := Vector2(cos(ang), sin(ang))
	var h := Vector2.ZERO
	var lw := PackedFloat32Array([float(l.x) / 8.0, float(l.y) / 8.0, float(l.z) / 8.0])
	for c in 3:
		h += _a[c] * lw[c]
	h = Vector2(h.x * rot.x - h.y * rot.y, h.x * rot.y + h.y * rot.x)
	var y := lerpf(ALTURA_MIN, ALTURA_MAX, base.y) + _b[0] * lw[1] + _b[1] * lw[2] + _b[2] * lw[0]
	y = ALTURA_MIN + _dobrar(y - ALTURA_MIN, ALTURA_MAX - ALTURA_MIN)
	var cmin := caixa_minimo()
	var ctam := caixa_tamanho()
	return Vector3(cmin.x + base.x * ctam.x + h.x, y, cmin.z + base.z * ctam.z + h.y)


# ---------------------------------------------------------------- interno

static func _dobrar(x: float, faixa: float) -> float:
	var p := fposmod(x, 2.0 * faixa)
	return p if p <= faixa else 2.0 * faixa - p


## 0 de dia claro, 1 de noite: a noite do ciclo e o crepúsculo (sol abaixo de ~14°).
func _atualizar_hora() -> void:
	var r := relogio()
	if r == null or not r.has_method(&"estado"):
		return
	var e: Dictionary = r.call(&"estado")
	var noite := float(e.get("noite", 0.0))
	var elev := float(e.get("sol_elevacao", 30.0))
	var crepusculo := 1.0 - smoothstep(-4.0, 14.0, elev)
	escuro = clampf(maxf(noite, crepusculo), 0.0, 1.0)


func _alvo() -> float:
	var m := float(CONTAGEM.get(perfil, CONTAGEM["medio"]))
	return roundf(m * lerpf(FRACAO_DIA, 1.0, escuro))


func _brilho_alvo() -> float:
	return lerpf(BRILHO_DIA, 1.0, escuro)


func _sorteio_de() -> Dictionary:
	if _sorteio.is_empty():
		_sorteio = Integrador.sortear(int(CONTAGEM["alto"]), SEMENTE, true)
	return _sorteio


func _criar_nuvem() -> void:
	if _nuvem != null:
		return
	_mat = ShaderMaterial.new()
	_mat.shader = SH_VAGALUMES
	_mat.render_priority = 20  # como as nuvens do clima: depois dos outros transparentes
	var quad := QuadMesh.new()
	quad.size = Vector2(1.0, 1.0)
	quad.material = _mat
	var maximo := int(CONTAGEM["alto"])
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = quad
	mm.instance_count = maximo
	var s := _sorteio_de()
	var bases: PackedVector3Array = s["bases"]
	var ks: PackedInt32Array = s["k"]
	var ws: Array[Vector3i] = s["w"]
	var ls: Array[Vector3i] = s["l"]
	var rs: PackedInt32Array = s["r"]
	for i in maximo:
		mm.set_instance_transform(i, Transform3D(Basis(), bases[i]))
		mm.set_instance_custom_data(i, Integrador.empacotar(ks[i], ws[i], ls[i], rs[i]))
	mm.visible_instance_count = 0
	_nuvem = MultiMeshInstance3D.new()
	_nuvem.name = "Nuvem"
	_nuvem.multimesh = mm
	_nuvem.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_nuvem.top_level = true  # as contas são no mundo
	add_child(_nuvem)
	_nuvem.global_transform = Transform3D.IDENTITY


## A altura do chão na caixa, numa grelha pequena em 8 bits (vai ao vértice: o vagalume voa sobre o relevo).
func _fazer_chao(altura_chao: Callable) -> void:
	var alturas := PackedFloat32Array()
	alturas.resize(LADO_CHAO * LADO_CHAO)
	var x0 := _zona.position.x - MARGEM_M
	var z0 := _zona.position.y - MARGEM_M
	var tx := _zona.size.x + 2.0 * MARGEM_M
	var tz := _zona.size.y + 2.0 * MARGEM_M
	var lo := INF
	var hi := -INF
	for j in LADO_CHAO:
		for i in LADO_CHAO:
			var x := x0 + (float(i) + 0.5) / float(LADO_CHAO) * tx
			var z := z0 + (float(j) + 0.5) / float(LADO_CHAO) * tz
			var y := float(altura_chao.call(x, z)) if altura_chao.is_valid() else 0.0
			alturas[j * LADO_CHAO + i] = y
			lo = minf(lo, y)
			hi = maxf(hi, y)
	_chao_min = lo
	_chao_alcance = maxf(hi - lo, 0.01)
	var img := Image.create_empty(LADO_CHAO, LADO_CHAO, false, Image.FORMAT_L8)
	for j in LADO_CHAO:
		for i in LADO_CHAO:
			var v := (alturas[j * LADO_CHAO + i] - lo) / _chao_alcance
			img.set_pixel(i, j, Color(v, v, v))
	_chao_tex = ImageTexture.create_from_image(img)


## As instâncias guardam fracções, não posições: a caixa de recorte diz-se à mão (com a folga do vaguear).
func _ajustar_caixa() -> void:
	if _nuvem == null:
		return
	var folga := Vector3(8.0, 1.0, 8.0)
	_nuvem.custom_aabb = AABB(caixa_minimo() - folga, caixa_tamanho() + 2.0 * folga)


func _mostrar() -> void:
	if _nuvem == null:
		return
	var quantos := mini(int(_n), _nuvem.multimesh.instance_count)
	_nuvem.visible = quantos > 0
	_nuvem.multimesh.visible_instance_count = quantos


func _empurrar() -> void:
	if _mat == null:
		return
	_mat.set_shader_parameter(&"caixa_min", caixa_minimo())
	_mat.set_shader_parameter(&"caixa_tam", caixa_tamanho())
	_mat.set_shader_parameter(&"chao", _chao_tex)
	_mat.set_shader_parameter(&"chao_min", _chao_min)
	_mat.set_shader_parameter(&"chao_alcance", _chao_alcance)
	_mat.set_shader_parameter(&"altura_min", ALTURA_MIN)
	_mat.set_shader_parameter(&"altura_max", ALTURA_MAX)
	_mat.set_shader_parameter(&"vag_a", _a)
	_mat.set_shader_parameter(&"vag_b", Vector3(_b[0], _b[1], _b[2]))
	_mat.set_shader_parameter(&"vag_fase", Vector2(_fase[0], _fase[1]))
	_mat.set_shader_parameter(&"brilho", _brilho)
	_mat.set_shader_parameter(&"cor", cor)
	_mat.set_shader_parameter(&"tamanho_m", tamanho_m)
