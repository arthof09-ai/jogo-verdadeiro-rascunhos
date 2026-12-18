extends Camera3D
## Câmera da mesa (JV2.2).
##
## Modos:
##   FIXA      — ângulo fixo, ZOOM 1,5 COMO PADRÃO (palavra do Mestre). Arrastar desloca.
##   LIVRE_360 — gira em volta do foco (arrastar ou botão direito), inclinação limitada.
##   PANORAMA  — vista de cima que enquadra a arena inteira (possibilidade a mais).
## Gestos: roda do rato e pinça (dois dedos, ou gesto de trackpad) fazem zoom;
## dois dedos arrastados deslocam. Um toque curto, sem arrasto, é emitido como `toque`.
##
## PROVISÓRIO: os ângulos da FIXA saem da Régua R0 (aceite ±2°, ±0,05 no zoom).

signal toque(posicao: Vector2)
## HUD-MESA-PROTÓTIPO (item 18): um arrasto na Fixa (que não roda nem desloca, como no protótipo) — a HUD diz porquê.
signal arrasto_na_fixa

enum Modo { FIXA, LIVRE_360, PANORAMA }

## ORDEM DADOS DE APRESENTAÇÃO: o zoom por omissão vem da tabela única.
const Apresentacao := preload("res://dados/apresentacao.gd")
const ZOOM_PADRAO := Apresentacao.ZOOM_PADRAO  # palavra do Mestre
const NOMES_MODO := {"fixa": Modo.FIXA, "360": Modo.LIVRE_360, "panorama": Modo.PANORAMA}

@export var zoom_min: float = 0.6
@export var zoom_max: float = 3.0
## Distância ao foco (m) com zoom 1,0. Com o padrão 1,5 fica 2/3 disto.
@export var distancia_no_zoom_1: float = 27.0
@export var inclinacao_fixa_graus: float = 55.0  # PROVISÓRIO (R0)
@export var rumo_fixa_graus: float = 0.0  # PROVISÓRIO (R0)
@export var inclinacao_panorama_graus: float = 78.0
@export var inclinacao_min_graus: float = 20.0
@export var inclinacao_max_graus: float = 85.0
@export var limiar_arrasto_px: float = 12.0
@export var suavidade: float = 10.0
@export var sensibilidade_orbita: float = 0.3
@export var passo_roda: float = 1.1

## Ordem 42: a altura do chão em (x, z) — a arena dá a do relevo do mapa. Sem ela, o chão é y = 0.
var altura_em: Callable = Callable()

var modo: int = Modo.FIXA
var zoom: float = ZOOM_PADRAO
var foco := Vector3.ZERO
var rumo := 0.0
var inclinacao := 55.0

## FU-1 volta 2 (ecrã do Mestre em retrato na web, 29/11/2026): onde, no ecrã, fica o ponto para onde a câmara olha
## (coordenadas normalizadas −1..1, y para baixo; zero = o meio, como sempre). Só nos modos Fixa e 360° (o Panorama
## enquadra a arena inteira). O Mestre põe-no para as figuras e os nomes caírem na parte do tabuleiro sem controlos.
var desvio_ecra := Vector2.ZERO
## FU-1 volta 2: o Mestre arrastou ou rodou a câmara desde que escolheu o modo (o enquadramento das figuras pára de
## a seguir até ele voltar a escolher um modo).
var mexida := false
## ORDEM PAISAGEM (ecrã do Mestre em paisagem na web, 29/11/2026): quanto a câmara se afasta ALÉM do zoom (1 = nada),
## para os nomes das figuras caberem lado a lado num tabuleiro estreito. O Mestre põe-no só com o zoom por omissão;
## o zoom (a palavra do Mestre) não muda. Fora do ecrã do Mestre em paisagem na web fica 1.
var afastar_ecra := 1.0

var _centro := Vector3.ZERO
var _tamanho := Vector2(30.0, 30.0)
var _dist_panorama := 40.0

var _s_foco := Vector3.ZERO
var _s_rumo := 0.0
var _s_incl := 55.0
var _s_dist := 18.0

## HUD-MESA-PROTÓTIPO (bloco D, itens 14–18): as REGRAS DO PROTÓTIPO (cena.js, ciclo da câmara :3458; zoomRange :2828;
## a Dinâmica :1860). Só a arena da jogadora as liga; o ecrã do Mestre fica com a câmara de sempre.
##   - Fixa: olha para o CENTRO do campo («você vê o campo todo»), não segue ninguém, e o arrasto não a mexe;
##   - 360°: olha para a figura dela (+0,8 m), que é o pivô da órbita; o arrasto roda;
##   - zoom: a largura visível no foco é a largura de base (o campo × 1,25) a dividir pelo zoom; de 0,45× até à largura de
##     3 m; um zoom por câmara (Fixa nasce a 1,5×, 360° a 1×), como o protótipo;
##   - Dinâmica (só na 360°): ao mover e ao atacar, vira o rumo para o lado da acção, com o arrasto a mandar sempre.
var regras_prototipo := false
## A figura que a 360° segue (a dela): devolve a posição (Vector3) ou null.
var alvo_seguido: Callable = Callable()
var dinamica := true
## Q/E: olhar à volta (graus somados ao rumo de qualquer câmara; não vira a personagem).
var olhar_graus := 0.0
var _zoom_por_modo := {}
var _arrasto_avisado := false
var _din_ativa := false
var _din_de := 0.0
var _din_delta := 0.0
var _din_t := 0.0
var _din_dur := 0.0
var _din_arrasto_s := -1000.0
var _relogio := 0.0
## Para os testes: o último motivo da Dinâmica («virou», «parada-*», «cancelada-arrasto»).
var dinamica_motivo := ""

var _toques: Dictionary = {}
var _pinca_dist := 0.0
var _pinca_meio := Vector2.ZERO
var _esq := false
var _dir := false
var _arrastando := false
var _inicio := Vector2.ZERO
var _fim_multitoque_ms := -100000
var _houve_multitoque := false


func _ready() -> void:
	rumo = rumo_fixa_graus
	inclinacao = inclinacao_fixa_graus
	get_viewport().size_changed.connect(_recalcular_panorama)
	_saltar()


func _process(delta: float) -> void:
	_relogio += delta
	_dinamica_passo(delta)
	var k := 1.0 - exp(-suavidade * delta)
	_s_foco = _s_foco.lerp(_foco_alvo(), k)
	_s_rumo = rad_to_deg(lerp_angle(deg_to_rad(_s_rumo), deg_to_rad(_rumo_alvo()), k))
	_s_incl = lerpf(_s_incl, _incl_alvo(), k)
	_s_dist = lerpf(_s_dist, _dist_alvo(), k)
	_posicionar(_s_foco, _s_rumo, _s_incl, _s_dist)


# ---------------------------------------------------------------- API

func configurar_arena(centro: Vector3, tamanho: Vector2) -> void:
	_centro = centro
	_tamanho = tamanho
	if regras_prototipo:
		_limites_prototipo()
	if foco == Vector3.ZERO:
		foco = centro
	_limitar()
	_recalcular_panorama()
	_saltar()


func focar(p: Vector3) -> void:
	foco = p
	_limitar()


func definir_modo(m: int) -> void:
	if regras_prototipo:
		_zoom_por_modo[modo] = zoom
		if m == Modo.PANORAMA:
			m = Modo.FIXA  # item 16: a jogadora não tem Panorama
		zoom = clampf(float(_zoom_por_modo.get(m, ZOOM_PADRAO if m == Modo.FIXA else 1.0)), zoom_min, zoom_max)
		_din_ativa = false
	modo = m
	mexida = false
	match m:
		Modo.FIXA:
			rumo = rumo_fixa_graus
			inclinacao = inclinacao_fixa_graus
		Modo.PANORAMA:
			_recalcular_panorama()
		_:
			pass


## O ponto para onde a câmara está a olhar agora (já suavizado).
func foco_atual() -> Vector3:
	return _s_foco


func definir_modo_por_nome(nome: String) -> void:
	definir_modo(int(NOMES_MODO.get(nome, Modo.FIXA)))


func definir_zoom(z: float) -> void:
	zoom = clampf(z, zoom_min, zoom_max)


func repor_zoom() -> void:
	zoom = ZOOM_PADRAO


# ---------------------------------------------------------------- alvos

func _foco_alvo() -> Vector3:
	if regras_prototipo:
		if modo == Modo.LIVRE_360 and alvo_seguido.is_valid():
			var p = alvo_seguido.call()
			if p is Vector3:
				return p + Vector3(0.0, 0.8, 0.0)
		return _centro if modo != Modo.LIVRE_360 else foco
	return _centro if modo == Modo.PANORAMA else foco


func _rumo_alvo() -> float:
	if regras_prototipo and modo == Modo.FIXA:
		return rumo_fixa_graus + olhar_graus
	return rumo_fixa_graus if modo == Modo.PANORAMA else rumo


func _incl_alvo() -> float:
	return inclinacao_panorama_graus if modo == Modo.PANORAMA else inclinacao


func _dist_alvo() -> float:
	if modo == Modo.PANORAMA:
		return _dist_panorama
	if regras_prototipo:
		return distancia_para_largura(largura_base() / zoom)
	return distancia_no_zoom_1 / zoom * maxf(1.0, afastar_ecra)


## Item 17: a largura de base do protótipo (cena.js baseWidthPadrao): a maior de duas — as colunas do campo × 1,25, e as
## linhas × sin(1,12) × 1,25 × largura / max(150, altura − 110) (para que, na altura do ecrã sem a faixa, caibam as linhas).
func largura_base() -> float:
	var vp := get_viewport().get_visible_rect().size if get_viewport() != null else Vector2(1920.0, 1080.0)
	var f := Apresentacao.LARGURA_BASE_FATOR
	var por_linhas := _tamanho.y * sin(Apresentacao.INCLINACAO_BASE_RAD) * f * vp.x / maxf(150.0, vp.y - Apresentacao.FAIXA_BASE_PX)
	return maxf(_tamanho.x * f, por_linhas)


## A distância ao foco a que a largura visível no plano do foco é `largura` (a câmara é de perspectiva; o protótipo é
## ortográfico — a largura do protótipo mede-se aqui no foco).
func distancia_para_largura(largura: float) -> float:
	var vp := get_viewport().get_visible_rect().size if get_viewport() != null else Vector2(16.0, 9.0)
	var aspecto := vp.x / maxf(1.0, vp.y)
	var meia_h := tan(deg_to_rad(fov) * 0.5) * aspecto
	return largura / (2.0 * maxf(0.01, meia_h))


## A largura visível no plano do foco, agora (para a ⚙ e os testes).
func largura_visivel() -> float:
	var vp := get_viewport().get_visible_rect().size if get_viewport() != null else Vector2(16.0, 9.0)
	return 2.0 * _dist_alvo() * tan(deg_to_rad(fov) * 0.5) * vp.x / maxf(1.0, vp.y)


## Item 17: os limites do zoom do protótipo — de 0,45× até à largura visível de 3 m.
func _limites_prototipo() -> void:
	zoom_min = Apresentacao.ZOOM_MIN_PROTOTIPO
	zoom_max = maxf(zoom_min, largura_base() / Apresentacao.LARGURA_VISIVEL_MIN_M)
	zoom = clampf(zoom, zoom_min, zoom_max)


## Liga as regras do protótipo (a arena da jogadora chama isto uma vez).
func usar_regras_prototipo(seguir: Callable) -> void:
	regras_prototipo = true
	alvo_seguido = seguir
	near = 0.05
	_limites_prototipo()


## Q/E (tabela de Controles): olhar à volta — roda a vista 15° de cada vez, em qualquer câmara. Na 360° é o rumo.
func olhar(sentido: int) -> void:
	if modo == Modo.LIVRE_360:
		rumo = fmod(rumo - 15.0 * float(sentido), 360.0)
		_din_cancelar("cancelada-olhar")
		_din_arrasto_s = _relogio
	else:
		olhar_graus = fmod(olhar_graus - 15.0 * float(sentido), 360.0)


# ---------------------------------------------------------------- item 14: a Dinâmica (só na 360°)

## Uma acção visível (mover ou atacar) de `de` para `para` (mundo). Se a Dinâmica está ligada, na 360°, e não houve
## arrasto há menos de 1,5 s (a imunidade do protótipo), vira o rumo para o lado da acção: escolhe, entre o rumo de agora,
## os 16 rumos de 22,5° e os quatro à volta da perpendicular da acção, o que melhor a mostra de lado (lat) sem virar
## demais (prox), com o bónus cardinal do protótipo; só vira se ganhar. A duração e a curva são as do protótipo
## (clamp(1,875 × |Δ°| / 150, 0,35, 1,2) s; smootherstep quíntico). Simplificação declarada: sem a conta das oclusões.
func dinamica_evento(de: Vector3, para: Vector3) -> bool:
	if not regras_prototipo or not dinamica or modo != Modo.LIVRE_360:
		dinamica_motivo = "parada-modo"
		return false
	if _relogio - _din_arrasto_s < 1.5:
		dinamica_motivo = "parada-imunidade-arrasto"
		return false
	var u := Vector2(para.x - de.x, para.z - de.z)
	if u.length() < 0.01:
		dinamica_motivo = "parada-sem-direcao"
		return false
	u = u.normalized()
	var theta := rad_to_deg(atan2(u.x, u.y))
	var candidatos: Array = [rumo]
	for k in 16:
		candidatos.append(22.5 * float(k))
	for d in [90.0, -90.0, 45.0, -45.0]:
		candidatos.append(theta + d)
	var melhor := rumo
	var melhor_s := -INF
	var atual_s := 0.0
	for i in candidatos.size():
		var a := float(candidatos[i])
		var s := _din_pontuar(a, u)
		if i == 0:
			atual_s = s
		if s > melhor_s + 0.005 or (absf(s - melhor_s) <= 0.005 and absf(_dif(rumo, a)) < absf(_dif(rumo, melhor))):
			melhor_s = s
			melhor = a
	if melhor_s <= atual_s + 0.05:
		dinamica_motivo = "parada-ja-bom"
		return false
	_din_de = rumo
	_din_delta = _dif(rumo, melhor)
	_din_t = 0.0
	_din_dur = clampf(1.875 * absf(_din_delta) / 150.0, 0.35, 1.2)
	_din_ativa = true
	dinamica_motivo = "virou"
	return true


func dinamica_a_virar() -> bool:
	return _din_ativa


func _din_pontuar(a: float, u: Vector2) -> float:
	var r := deg_to_rad(a)
	var v := Vector2(-sin(r), -cos(r))  # para onde a câmara olha (x, z)
	var lat := absf(v.x * u.y - v.y * u.x)
	var prox := 1.0 - absf(_dif(rumo, a)) / 180.0
	var s := 0.6 * lat + 0.25 * prox
	var k := roundf(a / 45.0)
	if absf(_dif(a, k * 45.0)) <= 5.0:
		s += 0.02  # bónus cardinal (§2.3)
	return s


static func _dif(de: float, para: float) -> float:
	return wrapf(para - de, -180.0, 180.0)


func _dinamica_passo(delta: float) -> void:
	if not _din_ativa:
		return
	_din_t += delta
	var u := clampf(_din_t / maxf(0.01, _din_dur), 0.0, 1.0)
	var sq := u * u * u * (u * (u * 6.0 - 15.0) + 10.0)
	rumo = _din_de + _din_delta * sq
	if _din_t >= _din_dur:
		rumo = fmod(_din_de + _din_delta, 360.0)
		_din_ativa = false


func _din_cancelar(motivo: String) -> void:
	if _din_ativa:
		_din_ativa = false
		dinamica_motivo = motivo


func _saltar() -> void:
	_s_foco = _foco_alvo()
	_s_rumo = _rumo_alvo()
	_s_incl = _incl_alvo()
	_s_dist = _dist_alvo()
	if is_inside_tree():
		_posicionar(_s_foco, _s_rumo, _s_incl, _s_dist)


func _posicionar(alvo: Vector3, rumo_g: float, incl_g: float, dist: float) -> void:
	if not is_inside_tree():
		return
	var desvio: Vector3 = Basis(Vector3.UP, deg_to_rad(rumo_g)) * (Basis(Vector3.RIGHT, -deg_to_rad(incl_g)) * Vector3(0.0, 0.0, dist))
	look_at_from_position(alvo + desvio, alvo, Vector3.UP)
	# FU-1 volta 2: o foco desce/vai para o lado no ecrã (deslocando a câmara no plano dela, sem rodar).
	var meia := dist * tan(deg_to_rad(fov) * 0.5)
	var d := desvio_ecra if modo != Modo.PANORAMA else Vector2.ZERO
	var vp := get_viewport().get_visible_rect().size if get_viewport() != null else Vector2.ONE
	v_offset = d.y * meia
	h_offset = -d.x * meia * (vp.x / maxf(1.0, vp.y))


func _chao(x: float, z: float) -> float:
	return float(altura_em.call(x, z)) if altura_em.is_valid() else 0.0


## Afasta até os cantos da arena (no chão e à altura das cabeças) caberem no ecrã.
## Ordem 42: os cantos e os meios das bordas à altura do relevo nesse ponto (o chão não é plano).
func _recalcular_panorama() -> void:
	if not is_inside_tree():
		return
	var meio := _tamanho * 0.5
	var cantos: Array = []
	for altura in [0.0, 1.8]:
		for f: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1), Vector2(0, -1), Vector2(0, 1), Vector2(-1, 0), Vector2(1, 0)]:
			var x := _centro.x + meio.x * f.x
			var z := _centro.z + meio.y * f.y
			cantos.append(Vector3(x, _chao(x, z) + altura, z))
	var guardado := global_transform
	var d := maxf(_tamanho.x, _tamanho.y) * 0.5
	for i in 60:
		_posicionar(_centro, rumo_fixa_graus, inclinacao_panorama_graus, d)
		var cabe := true
		for p in cantos:
			if not is_position_in_frustum(p):
				cabe = false
				break
		if cabe:
			break
		d *= 1.06
	_dist_panorama = d * 1.03
	global_transform = guardado


func _limitar() -> void:
	var meio := _tamanho * 0.5
	foco.x = clampf(foco.x, _centro.x - meio.x, _centro.x + meio.x)
	foco.z = clampf(foco.z, _centro.z - meio.y, _centro.z + meio.y)
	foco.y = _chao(foco.x, foco.z)


# ---------------------------------------------------------------- gestos

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			_toques[event.index] = event.position
		else:
			_toques.erase(event.index)
		if _toques.size() >= 2:
			_arrastando = true  # nunca vira toque
			_houve_multitoque = true
			_iniciar_pinca()
		elif _houve_multitoque and not event.pressed:
			_fim_multitoque_ms = Time.get_ticks_msec()
			if _toques.is_empty():
				_houve_multitoque = false
		return

	if event is InputEventScreenDrag:
		_toques[event.index] = event.position
		if _toques.size() >= 2:
			_atualizar_pinca()
			get_viewport().set_input_as_handled()
		return

	if event is InputEventMagnifyGesture:
		if modo != Modo.PANORAMA:
			definir_zoom(zoom * event.factor)
		get_viewport().set_input_as_handled()
		return

	if event is InputEventPanGesture:
		_deslocar(-event.delta * 12.0)
		get_viewport().set_input_as_handled()
		return

	if event is InputEventMouseButton:
		match event.button_index:
			MOUSE_BUTTON_WHEEL_UP:
				if event.pressed and modo != Modo.PANORAMA:
					definir_zoom(zoom * passo_roda)
			MOUSE_BUTTON_WHEEL_DOWN:
				if event.pressed and modo != Modo.PANORAMA:
					definir_zoom(zoom / passo_roda)
			MOUSE_BUTTON_LEFT:
				if event.pressed:
					_esq = true
					_arrastando = _toques.size() >= 2
					_inicio = event.position
					_arrasto_avisado = false
				else:
					var foi_toque := _esq and not _arrastando and _toques.size() < 2 \
						and Time.get_ticks_msec() - _fim_multitoque_ms > 250
					_esq = false
					_arrastando = false
					if foi_toque:
						toque.emit(event.position)
			MOUSE_BUTTON_RIGHT:
				_dir = event.pressed
		return

	if event is InputEventMouseMotion:
		if _toques.size() >= 2:
			return
		if _dir:
			_orbitar(event.relative)
		elif _esq:
			if not _arrastando and event.position.distance_to(_inicio) > limiar_arrasto_px:
				_arrastando = true
			if _arrastando:
				if modo == Modo.LIVRE_360:
					_orbitar(event.relative)
				else:
					_deslocar(event.relative)


func _pontos_pinca() -> Array:
	var pts: Array = _toques.values()
	var a: Vector2 = pts[0]
	var b: Vector2 = pts[1]
	return [a.distance_to(b), (a + b) * 0.5]


func _iniciar_pinca() -> void:
	var e := _pontos_pinca()
	_pinca_dist = e[0]
	_pinca_meio = e[1]


func _atualizar_pinca() -> void:
	var e := _pontos_pinca()
	var dist: float = e[0]
	var meio: Vector2 = e[1]
	if _pinca_dist > 1.0 and modo != Modo.PANORAMA:
		definir_zoom(zoom * dist / _pinca_dist)
	_deslocar(meio - _pinca_meio)
	_pinca_dist = dist
	_pinca_meio = meio


func _deslocar(rel: Vector2) -> void:
	if modo == Modo.PANORAMA:
		return
	if regras_prototipo:
		# Item 18 (jogo.js fraseArrasto): na Fixa o arrasto não mexe a vista — avisa-se uma vez por gesto. Na 360° o foco
		# é a figura dela (o arrasto roda, em `_orbitar`).
		if modo == Modo.FIXA and not rel.is_zero_approx() and not _arrasto_avisado:
			_arrasto_avisado = true
			arrasto_na_fixa.emit()
		return
	var b := global_transform.basis
	var direita := Vector3(b.x.x, 0.0, b.x.z).normalized()
	var frente := Vector3(-b.z.x, 0.0, -b.z.z).normalized()
	var k := _dist_alvo() * 0.0014
	foco += (-direita * rel.x + frente * rel.y) * k
	if not rel.is_zero_approx():
		mexida = true
	_limitar()


func _orbitar(rel: Vector2) -> void:
	if modo != Modo.LIVRE_360:
		return
	mexida = true
	# Item 14: o arrasto manda sempre — cancela a Dinâmica e abre 1,5 s de imunidade.
	_din_cancelar("cancelada-arrasto")
	_din_arrasto_s = _relogio
	rumo = fmod(rumo - rel.x * sensibilidade_orbita, 360.0)
	inclinacao = clampf(inclinacao + rel.y * sensibilidade_orbita * 0.6, inclinacao_min_graus, inclinacao_max_graus)
