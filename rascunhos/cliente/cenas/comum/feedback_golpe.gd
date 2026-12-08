extends Node3D
## V1.2 (Plano 2, F5 §4): o feedback do golpe na arena — flash, recuo e VFX em flipbook no alvo, e o «indício de
## intenção» (a investida do atacante para o alvo). Os números de dano (28–36 px reais) são do HUD (hud.gd `_ao_dano`).
##
## REGRA (P3 V1.2): NADA disto aparece antes de o servidor confirmar. Este nó só ouve os EVENTOS que o servidor
## manda (Estado.evento_aplicado: `ataque`, `dano`, `dano_ambiente`); não ouve a intenção que sai, a fila, o recibo
## nem o toque da jogadora. Enviar um ataque não mexe em nada aqui; o golpe só se vê quando o `ataque`/`dano` chega.
##
## Só apresentação, só com o que o evento público já traz (atacanteId, alvoId, resultado, autorId): nada de vida,
## alma, CA nem RD — o flash e o recuo dizem «foi atingido», o que o evento `dano` já diz a toda a mesa.

## O que a arena dá: o nó da figura `id` em cena (Node3D com o filho «Marcador», cenas/comum/modelo_figura.gd).
var nos_das_figuras: Callable

## Flash: a figura acende a branco e apaga.
const FLASH_COR := Color(1.0, 1.0, 1.0, 0.85)
const FLASH_S := 0.16
## Recuo do alvo (afasta-se de quem bateu e volta) e investida do atacante (avança para o alvo e volta), em metros.
const RECUO_M := 0.28
const RECUO_IDA_S := 0.06
const RECUO_VOLTA_S := 0.22
const INVESTIDA_M := 0.4
const INVESTIDA_IDA_S := 0.09
const INVESTIDA_VOLTA_S := 0.2
## VFX em flipbook: uma folha de 4 × 2 quadros (gerada uma vez), tocada em 0,32 s por cima do alvo.
const FLIP_COLUNAS := 4
const FLIP_LINHAS := 2
const FLIP_QUADRO_PX := 64
const FLIP_S := 0.32
const FLIP_TAMANHO_M := 1.4
const FLIP_COR := Color(1.0, 0.86, 0.52)

static var _folha: ImageTexture

## Contagem do que já se mostrou (as provas lêem-na): {"investida", "flash", "recuo", "vfx"}.
var mostrados := {"investida": 0, "flash": 0, "recuo": 0, "vfx": 0}


## Liga ao Estado: SÓ os eventos do servidor.
func ligar(estado: Node) -> void:
	estado.evento_aplicado.connect(_ao_evento)


func _ao_evento(msg: Dictionary) -> void:
	var dados = msg.get("dados")
	if not (dados is Dictionary):
		return
	match str(msg.get("tipo", "")):
		"ataque":
			investida(str(dados.get("atacanteId", "")), str(dados.get("alvoId", "")))
		"dano":
			golpe(str(dados.get("alvoId", "")), str(dados.get("autorId", "")))
		"dano_ambiente":
			golpe(str(dados.get("alvoId", "")), "")


## O indício de intenção, já confirmado: o atacante investe para o alvo e volta.
func investida(atacante_id: String, alvo_id: String) -> void:
	var m := _modelo(atacante_id)
	var alvo := _no(alvo_id)
	if m == null or alvo == null:
		return
	var dir := _direcao(_no(atacante_id), alvo)
	if dir == Vector3.ZERO:
		return
	_empurrar(m, dir * INVESTIDA_M, INVESTIDA_IDA_S, INVESTIDA_VOLTA_S)
	mostrados["investida"] += 1


## O golpe no alvo: flash, recuo (para longe de quem bateu; sem autor, para trás da figura) e o VFX.
func golpe(alvo_id: String, autor_id: String) -> void:
	var no := _no(alvo_id)
	var m := _modelo(alvo_id)
	if no == null or m == null:
		return
	_flash(m)
	var dir := _direcao(_no(autor_id), no)
	if dir == Vector3.ZERO:
		dir = (no.global_transform.basis * Vector3.BACK).normalized()
		dir.y = 0.0
	if dir != Vector3.ZERO:
		_empurrar(m, dir.normalized() * RECUO_M, RECUO_IDA_S, RECUO_VOLTA_S)
		mostrados["recuo"] += 1
	_vfx(no, float(m.get_meta("altura_m", 2.25)))


func _no(id: String) -> Node3D:
	if id == "" or not nos_das_figuras.is_valid():
		return null
	var no = nos_das_figuras.call(id)
	return no as Node3D if no is Node3D and is_instance_valid(no) else null


func _modelo(id: String) -> Node3D:
	var no := _no(id)
	return no.get_node_or_null("Marcador") as Node3D if no != null else null


## A direcção no chão (no mundo), de `de` para `para` (zero se não há os dois).
static func _direcao(de: Node3D, para: Node3D) -> Vector3:
	if de == null or para == null:
		return Vector3.ZERO
	var d := para.global_position - de.global_position
	d.y = 0.0
	if d.length() < 0.001:
		return Vector3.ZERO
	return d.normalized()


## Leva o modelo `deslocamento` (no mundo) e trá-lo de volta à origem (a pose do assentar fica: só a posição mexe).
func _empurrar(m: Node3D, deslocamento: Vector3, ida: float, volta: float) -> void:
	var pai := m.get_parent() as Node3D
	var local := pai.global_transform.basis.inverse() * deslocamento if pai != null else deslocamento
	var tw := m.create_tween()
	tw.tween_property(m, "position", local, ida).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(m, "position", Vector3.ZERO, volta).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)


## Flash: uma camada branca sem luz por cima de cada malha do corpo, que se apaga em FLASH_S.
func _flash(m: Node3D) -> void:
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = FLASH_COR
	var malhas: Array[MeshInstance3D] = []
	_juntar_malhas(m.get_node_or_null("Pivo"), malhas)
	if malhas.is_empty():
		return
	for mi in malhas:
		mi.material_overlay = mat
	var tw := m.create_tween()
	tw.tween_property(mat, "albedo_color:a", 0.0, FLASH_S).set_ease(Tween.EASE_IN)
	tw.tween_callback(func():
		for mi in malhas:
			if is_instance_valid(mi) and mi.material_overlay == mat:
				mi.material_overlay = null)
	mostrados["flash"] += 1


static func _juntar_malhas(no: Node, saida: Array[MeshInstance3D]) -> void:
	if no == null:
		return
	if no is MeshInstance3D:
		saida.append(no as MeshInstance3D)
	for c in no.get_children():
		_juntar_malhas(c, saida)


## O VFX em flipbook: um Sprite3D virado para a câmara, a meio do corpo, que corre os 8 quadros da folha e some.
func _vfx(no: Node3D, altura_m: float) -> void:
	var s := Sprite3D.new()
	s.name = "VfxGolpe"
	s.texture = folha_flipbook()
	s.hframes = FLIP_COLUNAS
	s.vframes = FLIP_LINHAS
	s.frame = 0
	s.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	s.shaded = false
	s.no_depth_test = true
	s.render_priority = 8
	s.modulate = FLIP_COR
	s.pixel_size = FLIP_TAMANHO_M / float(FLIP_QUADRO_PX)
	s.position = Vector3(0.0, altura_m * 0.6, 0.0)
	s.add_to_group(&"vfx_golpe")
	no.add_child(s)
	var tw := s.create_tween()
	tw.tween_property(s, "frame", FLIP_COLUNAS * FLIP_LINHAS - 1, FLIP_S)
	tw.tween_callback(s.queue_free)
	mostrados["vfx"] += 1


## A folha do flipbook (4 × 2 quadros de 64 px): um estalo — um anel que abre e raios que crescem e se apagam.
## Gerada uma vez (sem ficheiros de arte novos); branca com alfa, a cor vem do `modulate`.
static func folha_flipbook() -> ImageTexture:
	if _folha != null:
		return _folha
	var q := FLIP_QUADRO_PX
	var img := Image.create(q * FLIP_COLUNAS, q * FLIP_LINHAS, false, Image.FORMAT_RGBA8)
	img.fill(Color(1, 1, 1, 0))
	var n := FLIP_COLUNAS * FLIP_LINHAS
	var raios := 8
	for k in n:
		var t := float(k) / float(n - 1)  # 0 → 1 ao longo do golpe
		var ox := (k % FLIP_COLUNAS) * q
		var oy := (k / FLIP_COLUNAS) * q
		var c := Vector2(q, q) * 0.5
		var r_anel := lerpf(4.0, q * 0.46, t)
		var esp_anel := lerpf(6.0, 1.5, t)
		var alfa := 1.0 - t * t
		for y in q:
			for x in q:
				var d := Vector2(x + 0.5, y + 0.5) - c
				var dist := d.length()
				var a := 0.0
				# o anel que abre
				a = maxf(a, clampf(1.0 - absf(dist - r_anel) / esp_anel, 0.0, 1.0))
				# o miolo (só nos primeiros quadros)
				a = maxf(a, clampf(1.0 - dist / lerpf(14.0, 0.1, minf(t * 2.0, 1.0)), 0.0, 1.0))
				# os raios
				var ang := fposmod(d.angle(), TAU / raios) - TAU / raios * 0.5
				var largura := lerpf(0.22, 0.05, t)
				if dist < lerpf(10.0, q * 0.5, t) and dist > lerpf(0.0, q * 0.2, t):
					a = maxf(a, clampf(1.0 - absf(ang) / largura, 0.0, 1.0) * 0.9)
				if a > 0.0:
					img.set_pixel(ox + x, oy + y, Color(1, 1, 1, a * alfa))
	_folha = ImageTexture.create_from_image(img)
	return _folha
