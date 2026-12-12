extends RefCounted
## D-AUD-11 (Plano 2, F5 §3): UM SÓ modelo por figura — a mesma figura, o mesmo modelo, no ecrã da jogadora
## (cenas/arena/arena.gd) e no do Mestre (cenas/mestre/arena_mestre.gd). Os dois ecrãs criam e assentam a figura
## AQUI, a partir do `visual` que o servidor manda IGUAL aos dois (projecao.js `visualDaFigura`: glb, alturaM,
## marcador — só aparência; nunca vida, alma, CA nem RD):
##
## - com GLB (`visual.glb`, a entrada dos personagens da V3.1): o corpo é o GLB, escalado à altura da ficha e
##   assente com os pés no chão;
## - sem GLB, ou com um GLB que não abre: o RECURSO DECLARADO, o marcador do site (marcador_figura.gd). É o único
##   sítio onde o marcador ainda se usa para desenhar uma figura.
##
## Nos dois casos a figura é o mesmo nó: «Marcador» (raiz, deita-se no plano da base) → «Pivo» (o corpo: «Corpo»
## e, no marcador humanoide, «Cabeca») + «Anel» (identificação, a paleta do site) + «Contacto» (sombra no chão).
## Meta: `altura_m`, `forma` e `modelo` («glb» | «marcador»).

const Marcador := preload("res://cenas/comum/marcador_figura.gd")
const Clima := preload("res://arte/clima/clima.gd")
## O grupo do contorno do perfil gráfico (arte/perfis/aplicar_perfil.gd GRUPO_FIGURA): as malhas do corpo.
const GRUPO_PERFIL := &"figura"
## Só se abrem GLB de dentro do jogo: o texto vem da ficha (do servidor) e não pode apontar para o disco de ninguém.
const PREFIXO_GLB := "res://"
## A folga do anel de identificação acima da base (marcador_figura.gd: 0,035 m, a do site).
const ALTURA_ANEL := 0.035


## Só o pivô do corpo respira. O anel, o contacto e a posição usada pelo golpe
## continuam no modelo assente. O nó interno não acompanha a cópia do retrato.
class Respiracao extends Node:
	const PERIODO := 2.8
	const AMPLITUDE := 0.04

	var pivo: Node3D
	var repouso := Basis.IDENTITY
	var fase := 0.0

	func _process(delta: float) -> void:
		fase = fmod(fase + delta * TAU / PERIODO, TAU)
		aplicar()

	func aplicar() -> void:
		var altura := 1.0 + AMPLITUDE * sin(fase)
		pivo.basis = repouso.scaled_local(Vector3(1.0, altura, 1.0))


## O visual de uma figura tal como chega (Party: `visual`; Mestre: `visual`, e as vistas de antes desta ordem com
## `alturaM`/`marcador` soltos na figura) → {glb: String ("" = sem), alturaM: float (0 = padrão), marcador: String}.
static func visual_de(f: Dictionary) -> Dictionary:
	var v = f.get("visual")
	var d: Dictionary = v if v is Dictionary else {}
	var glb = d.get("glb")
	var altura = d.get("alturaM", f.get("alturaM"))
	var forma = d.get("marcador", f.get("marcador"))
	return {
		"glb": glb if glb is String else "",
		"alturaM": float(altura) if (altura is float or altura is int) and float(altura) > 0.0 else 0.0,
		"marcador": forma if forma is String and forma != "" else "marcador",
	}


## Cria o modelo da figura (ver o cabeçalho). `indice_cor`: a cor do anel pela ordem de entrada (cena.js
## `units.size % 5`), a mesma regra nos dois ecrãs.
static func criar(visual: Dictionary, indice_cor: int) -> Node3D:
	var vis := visual_de({"visual": visual})
	var raiz: Node3D = Marcador.criar(float(vis["alturaM"]), str(vis["marcador"]), indice_cor)
	raiz.set_meta("modelo", "marcador")
	var corpo_glb := abrir_glb(str(vis["glb"]))
	if corpo_glb != null:
		var pivo := raiz.get_node("Pivo") as Node3D
		for c in pivo.get_children():
			pivo.remove_child(c)
			c.free()
		corpo_glb.name = "Corpo"
		_escalar_a_altura(corpo_glb, float(raiz.get_meta("altura_m")))
		pivo.add_child(corpo_glb)
		raiz.set_meta("modelo", "glb")
	raiz.add_to_group(Clima.GRUPO_FIGURA)  # ordem 40: a figura responde ao clima (molhada, neve em cima)
	for mi in _malhas(raiz.get_node("Pivo")):
		mi.add_to_group(GRUPO_PERFIL)
	var respiracao := Respiracao.new()
	respiracao.name = "Respiracao"
	respiracao.pivo = raiz.get_node("Pivo")
	respiracao.fase = fposmod(indice_cor * 2.4, TAU)
	raiz.add_child(respiracao, false, Node.INTERNAL_MODE_BACK)
	return raiz


## O corpo do GLB `caminho` (uma cena nova), ou null se não há GLB ou ele não abre (aí fica o recurso: o marcador).
static func abrir_glb(caminho: String) -> Node3D:
	if caminho == "":
		return null
	if not caminho.begins_with(PREFIXO_GLB) or not caminho.to_lower().ends_with(".glb"):
		push_warning("modelo da figura: GLB recusado (só %s….glb): %s — fica o marcador" % [PREFIXO_GLB, caminho])
		return null
	if ResourceLoader.exists(caminho):
		var cena = load(caminho)
		if cena is PackedScene:
			var no = (cena as PackedScene).instantiate()
			if no is Node3D:
				return no
			if no != null:
				no.free()
	elif FileAccess.file_exists(caminho):
		var doc := GLTFDocument.new()
		var est := GLTFState.new()
		if doc.append_from_file(caminho, est) == OK:
			var no = doc.generate_scene(est)
			if no is Node3D:
				return no
			if no != null:
				no.free()
	push_warning("modelo da figura: o GLB não abre: %s — fica o marcador" % caminho)
	return null


## A regra da base inclinada (Ordem 44, parte B; era `_assentar` da arena do Mestre), agora a MESMA nos dois ecrãs.
## `normal`: a normal do plano da base no espaço do pai do modelo. A raiz deita-se no plano: o anel e a sombra de
## contacto ficam na encosta. O corpo de pé fica a prumo: o pivô desfaz a inclinação e segue o plano com um
## cisalhamento vertical (o fundo plano assenta inteiro, sem flutuar nem atravessar); a cabeça desfaz o
## cisalhamento. Deitada: o corpo deita-se no plano (Marcador.deitar). Num chão plano é tudo a identidade.
## D-AUD-02: `tona` = os metros de água acima da base (0 em seco). Na água o ANEL de identificação sobe à tona
## (fica à vista onde a figura está, por mais funda que vá); a sombra de contacto (do chão) não se desenha.
static func assentar(modelo: Node3D, normal: Vector3, deitada: bool, tona: float = 0.0, viva: bool = true) -> void:
	var pivo := modelo.get_node("Pivo") as Node3D
	var cabeca := pivo.get_node_or_null("Cabeca") as Node3D
	# repor o prumo (como o site o cria) antes de deitar ou de assentar outra vez
	pivo.transform = Transform3D.IDENTITY
	if cabeca != null:
		cabeca.transform = Transform3D(Basis.IDENTITY, cabeca.position)
	Marcador.deitar(modelo, deitada)
	var n := normal.normalized() if normal.y > 0.0 else Vector3.UP
	var inclina := Basis(Quaternion(Vector3.UP, n))
	modelo.transform = Transform3D(inclina, Vector3.ZERO)
	var anel := modelo.get_node_or_null("Anel") as Node3D
	if anel != null:
		anel.position.y = ALTURA_ANEL + maxf(tona, 0.0)
	# na água o corpo não toca o chão: a sombra de contacto (no leito) não se desenha — por cima da tona via-se como
	# uma mancha escura deslocada (o shader `sobre_relevo` puxa-a para a câmara)
	var contacto := modelo.get_node_or_null("Contacto") as Node3D
	if contacto != null:
		contacto.visible = tona <= 0.0
	if not deitada:
		var s := cisalha(Vector2(-n.x / n.y, -n.z / n.y))
		pivo.transform = Transform3D(inclina.inverse() * s, Vector3.ZERO)
		if cabeca != null:
			cabeca.transform = Transform3D(s.inverse(), cabeca.position)
	var respiracao: Respiracao = modelo.get_node("Respiracao")
	respiracao.repouso = pivo.basis
	respiracao.set_process(viva)
	if viva and modelo.is_inside_tree():
		respiracao.aplicar()


## O cisalhamento vertical do plano y = gx·x + gz·z: (x, y, z) → (x, y + gx·x + gz·z, z).
static func cisalha(g: Vector2) -> Basis:
	return Basis(Vector3(1.0, g.x, 0.0), Vector3(0.0, 1.0, 0.0), Vector3(0.0, g.y, 1.0))


## As malhas do corpo (o GLB pode tê-las fundo na árvore).
static func _malhas(no: Node) -> Array[MeshInstance3D]:
	var saida: Array[MeshInstance3D] = []
	if no is MeshInstance3D:
		saida.append(no as MeshInstance3D)
	for c in no.get_children():
		saida.append_array(_malhas(c))
	return saida


## A caixa das malhas de `no` no espaço de `no` (sem estar na árvore: compõe as transformações à mão).
static func caixa_local(no: Node3D) -> AABB:
	var caixa := AABB()
	var tem := false
	for par in _malhas_com_transformacao(no, Transform3D.IDENTITY):
		var mi: MeshInstance3D = par[0]
		if mi.mesh == null:
			continue
		var c: AABB = (par[1] as Transform3D) * mi.mesh.get_aabb()
		caixa = c if not tem else caixa.merge(c)
		tem = true
	return caixa


static func _malhas_com_transformacao(no: Node, t: Transform3D) -> Array:
	var saida: Array = []
	if no is MeshInstance3D:
		saida.append([no, t])
	for c in no.get_children():
		var tc := t * (c as Node3D).transform if c is Node3D else t
		saida.append_array(_malhas_com_transformacao(c, tc))
	return saida


## Escala o GLB por igual até a altura da caixa ser `altura_m`, e assenta o fundo dela em y = 0.
static func _escalar_a_altura(corpo: Node3D, altura_m: float) -> void:
	var caixa := caixa_local(corpo)
	if caixa.size.y <= 0.0001:
		return
	var k := altura_m / caixa.size.y
	corpo.scale = corpo.scale * k
	corpo.position.y -= caixa.position.y * k
