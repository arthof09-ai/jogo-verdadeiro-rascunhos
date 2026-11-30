extends Node3D
## Arena 3D do ecrã do Mestre (§12 do desenho JV3.1, I0004 08/11/2026).
##
## Vive dentro de um SubViewport no lado esquerdo do ecrã do Mestre. Desenha a grelha da arena e TODAS as
## figuras colocadas (as não colocadas, as únicas que a Party não vê, ficam só na aba Figuras), com a
## mesma câmara da mesa (camera/camera_mesa.gd: fixa, 360°, panorama, zoom e arrasto). A figura da vez
## leva um anel. Pode destacar casas (as do «Mover» da aba Agir) e diz que casa o Mestre tocou
## (`casa_tocada`), para o «Colocar» e o «Mover». Nunca calcula regra: as casas destacadas vêm do servidor.
##
## Plano B (08/11/2026): as figuras desenham-se com o MARCADOR DO SITE (cenas/comum/marcador_figura.gd, os
## números do cena.js: anel de identificação pela ordem de entrada, sombra de contacto, corpo de pedra mate
## «marcador» ou «marcador-lobo», com a altura da ficha). As casas destacadas são as do «mover» do site
## (quadrado 0,94 da casa, cabb577 a 50%, contorno f5d59b); a grelha é a do site (c9c2a7). O GLB de cada
## figura entra pela V3.1 (Plano B), quando os pilotos do Plano C passarem a O8.1.
##
## ORDEM 45: o campo de batalha do Mestre é o MESMO mapa da floresta da arena do jogador (Ordem 42), montado
## pelo mesmo código (cenas/arena/campo_da_mesa.gd). A grelha fica no mesmo sítio do mapa
## (assentamento.gd `origem_no_mapa`), as linhas, os destaques, o fogo e o anel da vez colam-se ao relevo, o
## toque vai contra o relevo, e o pé de cada figura segue a regra da base inclinada da Ordem 44 (a mesma
## `Assentamento.pegada`: a altura é o `peM` do servidor). O céu e o sol são os do mapa, os mesmos da arena do
## jogador (um só céu). O clima (Ordens 40–42) assenta no mapa como na arena do jogador: as bacias do relevo
## real, os abrigos dos obstáculos reais, a relva a responder. Só apresentação, como antes.

signal casa_tocada(casa: Vector2i)
## Ordem 60: figuras que deixaram agora de ficar de pé (casa bloqueada pelo mapa): o texto do aviso, com o nome e o
## motivo de cada uma (campo_da_mesa.gd `aviso_das_recusas`). O ecrã do Mestre junta-o aos alertas.
signal recusas_novas(aviso: String)

const CameraMesa := preload("res://camera/camera_mesa.gd")
const Modelo := preload("res://cenas/mestre/modelo_mestre.gd")
const Marcador := preload("res://cenas/comum/marcador_figura.gd")
## Decisão 10 do Mestre (ordem 6; site REF_29): a câmara livre só existe aqui, na arena do Mestre.
const CamaraLivre := preload("res://cenas/mestre/camara_livre.gd")
## Ordem 15 (parte F): os nomes das figuras juntas não se sobrepõem no ecrã.
const NomesSemSobrepor := preload("res://cenas/comum/nomes_sem_sobrepor.gd")
## Ordem 40: o clima (chuva e neve) é um módulo de apresentação; a arena só o liga. Nunca calcula regra.
const Clima := preload("res://arte/clima/clima.gd")
## Ordem 45: o mesmo mapa, a mesma regra do assentamento e o mesmo código de montagem da arena do jogador.
const CampoDaMesa := preload("res://cenas/arena/campo_da_mesa.gd")
const Assentamento := preload("res://cenas/arena/assentamento.gd")
const Relevo := preload("res://mapa/floresta/relevo_floresta.gd")
const SH_SOBRE := preload("res://cenas/arena/sobre_relevo.gdshader")
## ORDEM-D-AUD-06: o marcador de alvo, o mesmo da arena da jogadora (anel + seta à altura da figura).
const MarcadorAlvo := preload("res://cenas/comum/marcador_alvo.gd")

# Do site (cena.js): grelha c9c2a7, casas do «mover» cab577 a 50% com contorno f5d59b, anel de destino ffd28b
# (raio 0,65). O fundo, o céu e o sol já não são os do site: são os do mapa (Ordem 45, um só céu).
## ORDEM DADOS DE APRESENTAÇÃO: as cores e os tamanhos de apresentação vêm da tabela única.
const Apresentacao := preload("res://dados/apresentacao.gd")
const COR_LINHAS := Apresentacao.COR_MESTRE_LINHAS  # c9c2a7
const COR_DESTAQUE := Apresentacao.COR_MESTRE_DESTAQUE  # cab577 a 50%
const COR_CONTORNO_DESTAQUE := Apresentacao.COR_MESTRE_CONTORNO_DESTAQUE
const COR_ANEL := Apresentacao.COR_MESTRE_ANEL
## Ordem 13: casa a arder (o fogo do ambiente; as casas vêm do servidor, na vista do Mestre).
const COR_FOGO := Apresentacao.COR_FOGO
## Os metros acima do relevo de cada camada colada ao chão (como na arena do jogador: 3–5 cm; o shader
## `sobre_relevo` resolve o resto, por cima da relva pisada).
const LEVANTA_LINHAS := 0.03
const LEVANTA_FOGO := 0.035
const LEVANTA_DESTAQUE := 0.04
const LEVANTA_CONTORNO := 0.045
## Raio (m) do cilindro câmara → foco onde as copas e os marcos do mapa somem (o da arena do jogador).
const RAIO_RECORTE_M := 5.0
## Ordem 45: o clima de jogo que o Mestre escolhe na aba Ambiente (vista.mestre.ambiente.clima) → o clima que
## o ecrã dele desenha (os nomes da preferência «clima» da arena do jogador). O que não está aqui não chove
## nem neva (limpo, nublado, nevoeiro). Só apresentação: a regra do clima é do servidor.
const CLIMA_DO_AMBIENTE := {
	"chuva": "chuva-fraca", "tempestade": "chuva-forte",
	"neve": "neve-forte", "neve_fraca": "neve-fraca", "neve-fraca": "neve-fraca", "nevasca": "neve-forte",
}

var largura := 0
var altura := 0
var casa_m := Apresentacao.CASA_M
## Ordem 45: canto noroeste da casa (0, 0) no mundo (x, z), como na arena do jogador.
var origem := Vector2(-15.0, -15.0)
## O mapa da floresta (o campo de batalha), filho desta arena.
var mapa: Node3D
var camera: CameraMesa
var camara_livre: CamaraLivre
var clima: Clima
## Ordem 52: o MESMO AplicadorPerfil da arena do jogador (arte/perfis/aplicar_perfil.gd, a tabela única). Só aplica
## quando o Mestre escolheu um perfil nas definições (aplicar_perfil); sem escolha não mexe em nada.
var perfis: AplicadorPerfil

var _ambiente: WorldEnvironment
var _sol: DirectionalLight3D
var _grelha: Node3D
var _figuras: Node3D
var _destaques: MeshInstance3D
## ORDEM-D-AUD-06: os marcadores dos alvos dos ataques da criatura da vez (aba Agir); filhos de «Alvos».
var _marcas_alvo: Node3D
var _ids_alvo: Array = []
var _fogo: MeshInstance3D
var _casas_fogo: Array[Vector2i] = []
var _contornos: MeshInstance3D
var _anel: MeshInstance3D
var _nos: Dictionary = {}  # figuraId -> Node3D
var _pes_recusados: Dictionary = {}  # Ordem 58: figuraId -> recusa do pé (casa bloqueada pelo mapa)
var _marcas_recusa: Dictionary = {}  # Ordem 60: figuraId -> a marca da figura recusada (campo_da_mesa.gd)
var _mat_recusa: ShaderMaterial  # Ordem 60: o material das marcas (o dos remendos, cor da instância)
var _entradas := 0  # ordem de entrada das figuras: a cor do anel (cena.js `units.size % 5`)
var _casas_destacadas: Array[Vector2i] = []
var _clima_do_ambiente := ""  # o último clima de jogo visto na vista (só se segue quando muda)
var _relva_com_clima := false


func _ready() -> void:
	# Ordem 45: o Ambiente e o Sol são os do mapa (o mapa monta neles o céu pintado, a névoa e a luz),
	# como na arena do jogador. Os valores aqui são só o arranque, antes de o mapa os escrever.
	_ambiente = WorldEnvironment.new()
	_ambiente.name = "Ambiente"
	_ambiente.add_to_group(&"ambiente")
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Apresentacao.COR_MESTRE_FUNDO_AMBIENTE
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Apresentacao.COR_MESTRE_LUZ_AMBIENTE
	env.ambient_light_energy = 0.55
	_ambiente.environment = env
	add_child(_ambiente)
	_sol = DirectionalLight3D.new()
	_sol.name = "Sol"
	_sol.add_to_group(&"sol")
	_sol.shadow_enabled = true
	add_child(_sol)
	camera = CameraMesa.new()
	camera.name = "Camera"
	add_child(camera)
	# ORDEM PAISAGEM (29/11/2026): os nomes arrumam-se DEPOIS de a câmara se mexer neste quadro (a arena, pai, corria
	# antes da câmara, filha: cada quadro desenhava os nomes arrumados para a câmara do quadro anterior; com a câmara
	# a reenquadrar, um nome encostado à borda saía 0,5–2,8 px CSS dela — o intermitente da FU-1 volta 2, zoom 3).
	process_priority = camera.process_priority + 1
	camera.current = true
	camera.altura_em = altura_chao
	camera.toque.connect(_ao_toque)
	camara_livre = CamaraLivre.new()
	camara_livre.altura_em = altura_chao
	add_child(camara_livre)
	_grelha = Node3D.new()
	_grelha.name = "Grelha"
	add_child(_grelha)
	_figuras = Node3D.new()
	_figuras.name = "Figuras"
	add_child(_figuras)
	_fogo = _nova_camada("Fogo", 1)
	_destaques = _nova_camada("Destaques", 2)
	_contornos = MeshInstance3D.new()
	_contornos.name = "ContornosDestaques"
	_contornos.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_contornos.material_override = _material_sobre(COR_CONTORNO_DESTAQUE, false, 3)
	add_child(_contornos)
	_anel = MeshInstance3D.new()
	_anel.name = "AnelDaVez"
	_anel.mesh = Marcador.anel_plano(0.65, COR_ANEL)  # o anel de destino do site (0,65, ffd28b)
	_anel.material_override = _material_sobre(COR_ANEL, false, 4)
	_anel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_anel.visible = false
	add_child(_anel)
	clima = CampoDaMesa.criar_clima()
	clima.name = "Clima"
	add_child(clima)
	# Ordem 52: o perfil gráfico chega à relva do mapa e às contagens do clima pelo código das duas arenas
	# (campo_da_mesa.gd). Sem perfil_inicial: enquanto o Mestre não escolher, a relva fica a 1,0 e o clima no Médio.
	perfis = AplicadorPerfil.new()
	perfis.name = "Perfis"
	add_child(perfis)
	CampoDaMesa.ligar_perfil(perfis, clima, func() -> Node3D: return mapa)
	construir_grelha(Apresentacao.GRELHA_LARGURA_PADRAO, Apresentacao.GRELHA_ALTURA_PADRAO, Apresentacao.CASA_M)


## Ordem 15 (parte F): a cada quadro, os nomes arrumam-se para a câmara activa (a da mesa ou a livre).
func _process(_delta: float) -> void:
	# Ordem 45 (como a arena do jogador, Ordem 42): o que fica entre a câmara da mesa e o foco (copas, marcos)
	# não tapa o jogo; na câmara livre não se recorta nada.
	if mapa != null and is_instance_valid(mapa):
		var raio := RAIO_RECORTE_M if camera.is_processing() else 0.0
		mapa.definir_recorte_vista(camera.foco_atual() + Vector3(0.0, 1.0, 0.0), raio)
		_relva_com_clima = CampoDaMesa.relva_segue_clima(clima, mapa, _relva_com_clima)
	arrumar_nomes()
	# ORDEM-D-AUD-06: o marcador de alvo segue a figura.
	if _marcas_alvo != null and _marcas_alvo.get_child_count() > 0:
		for m in _marcas_alvo.get_children():
			MarcadorAlvo.seguir(m, _nos.get(str(m.get_meta("alvo_id", ""))))


## ORDEM CORRECÇÃO DO ECRÃ DO MESTRE NA WEB (F1): a letra mínima dos nomes das figuras, em px DESTE viewport (o
## SubViewport do tabuleiro); 0 = sem mínimo (como sempre). Só o ecrã do Mestre em retrato na web a põe: lá, os nomes
## com o tamanho de sempre (0,48 m) saíam com ~4 px CSS. O nome cresce até ao mínimo; nunca fica menor do que era.
var nome_min_px := 0.0
const PIXEL_SIZE_NOME := 0.01
## FU-1 (28/11/2026): as caixas 2D que o ecrã do Mestre põe por cima do tabuleiro (a caixa da ordem, «Entrar na
## câmera livre», os controlos da câmara livre, os avisos), em px DESTE viewport. Os nomes desviam-se delas e ficam
## dentro do viewport (`nomes_dentro`); o que não cabe esconde-se nesse quadro. Vazias e false = como sempre (só o
## retrato da web as põe).
var obstaculos_nomes: Array = []
## FU-1 volta 2: a câmara livre entra a olhar para o meio das figuras (o ecrã do Mestre em retrato na web liga-o).
var livre_olha_figuras := false
var nomes_dentro := false


## Arruma os nomes das figuras no ecrã (sobe os de trás que tocavam noutro). Devolve as caixas no ecrã.
func arrumar_nomes() -> Array[Rect2]:
	var rotulos: Array = []
	var cam := get_viewport().get_camera_3d() if is_inside_tree() else null
	for no in _nos.values():
		if is_instance_valid(no) and (no as Node).has_node("Rotulo"):
			var l := (no as Node).get_node("Rotulo") as Label3D
			_tamanho_nome(l, cam)
			rotulos.append(l)
	var caixas := NomesSemSobrepor.arrumar(rotulos, cam, obstaculos_nomes, nomes_dentro)
	if nome_min_px > 0.0:
		# O nome que subiu para não tocar noutro ficou mais longe da câmara: mede-se outra vez onde ficou.
		for l in rotulos:
			_tamanho_nome(l, cam)
		# FU-1: com as caixas do ecrã, arruma-se outra vez com a letra que ficou (a folga contra as caixas é de 4 px).
		if nomes_dentro or not obstaculos_nomes.is_empty():
			caixas = NomesSemSobrepor.arrumar(rotulos, cam, obstaculos_nomes, nomes_dentro)
	return caixas


## F1: o pixel_size do nome para a letra dele ter pelo menos `nome_min_px` no ecrã (a câmara mexe-se: a cada quadro).
func _tamanho_nome(l: Label3D, cam: Camera3D) -> void:
	var ps := PIXEL_SIZE_NOME
	if nome_min_px > 0.0 and cam != null and l.is_inside_tree():
		var ancora := l.global_position
		if not cam.is_position_behind(ancora):
			var px_por_m := cam.unproject_position(ancora + cam.global_basis.y).distance_to(cam.unproject_position(ancora))
			if px_por_m > 0.001:
				ps = maxf(ps, nome_min_px / (float(l.font_size) * px_por_m))
	if not is_equal_approx(l.pixel_size, ps):
		l.pixel_size = ps


func construir_grelha(w: int, h: int, c: float) -> void:
	if w == largura and h == altura and is_equal_approx(c, casa_m) and _grelha.get_child_count() > 0:
		return
	largura = maxi(1, w)
	altura = maxi(1, h)
	casa_m = c if c > 0.0 else Apresentacao.CASA_M
	for n in _grelha.get_children():
		_grelha.remove_child(n)  # sai já: o «Linhas» novo fica com o nome dele
		n.queue_free()
	var tam := Vector2(largura * casa_m, altura * casa_m)
	origem = Assentamento.origem_no_mapa(tam, casa_m)
	var zona := Rect2(origem, tam)
	_garantir_mapa(zona)
	# Sem chão próprio: o chão é o do mapa. As linhas seguem o relevo (amostra a cada 1/4 de casa).
	var linhas := MeshInstance3D.new()
	linhas.name = "Linhas"
	linhas.mesh = CampoDaMesa.linhas_grelha(origem, casa_m, largura, altura, _material_sobre(COR_LINHAS, false, 0), LEVANTA_LINHAS)
	linhas.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_grelha.add_child(linhas)
	var meio := origem + tam * 0.5
	var centro := Vector3(meio.x, altura_chao(meio.x, meio.y), meio.y)
	camera.configurar_arena(centro, tam)
	clima.configurar_area(centro, tam)
	clima.definir_grelha(Vector3(origem.x, centro.y, origem.y), casa_m)
	CampoDaMesa.ligar_clima(clima, mapa, zona, _grelha, altura_chao)
	# Os destaques e o fogo da grelha velha voltam a assentar na nova (as figuras, na vista que se segue).
	destacar(_casas_destacadas.filter(func(k): return dentro(k)))
	_desenhar_casas_fogo()


## O mapa é construído para a zona jogável; se a grelha mudar de tamanho, o mapa refaz-se para a zona nova.
func _garantir_mapa(zona: Rect2) -> void:
	if mapa != null and is_instance_valid(mapa) and mapa.zona_jogo.is_equal_approx(zona):
		return
	if mapa != null and is_instance_valid(mapa):
		remove_child(mapa)
		mapa.free()
	mapa = CampoDaMesa.montar_mapa(self, zona, ^"../Ambiente", ^"../Sol", ^"../Camera")
	# Ordem 52: o mapa novo nasce com a relva a 1,0; se o Mestre escolheu um perfil, volta à densidade dele.
	if perfis != null and perfis.atual != "":
		CampoDaMesa.perfil_no_mapa(perfis, mapa, perfis.atual)


## Ordem 52: o perfil gráfico que o Mestre escolheu nas definições («baixo», «medio», «alto»), pelo mesmo
## AplicadorPerfil da arena do jogador: a relva do mapa, as contagens do clima e o resto da tabela (escala 3D deste
## SubViewport, MSAA, sombras, contorno). Devolve false se o nome não é um perfil (e nada muda).
func aplicar_perfil(nome: String) -> bool:
	return perfis.aplicar(nome)


## O perfil aplicado agora, ou "" se o Mestre ainda não escolheu nenhum (o comportamento de antes da Ordem 52).
func perfil_atual() -> String:
	return perfis.atual


## A altura do chão do mapa em (x, z) do mundo: a altura final única (malha = colisão = consulta).
func altura_chao(x: float, z: float) -> float:
	return Relevo.altura(x, z)


## Desenha a vista do Mestre: a grelha do mapa e as figuras colocadas.
func aplicar_vista(vista: Dictionary) -> void:
	var m = vista.get("mapa")
	if m is Dictionary:
		construir_grelha(int(m.get("largura", 20)), int(m.get("altura", 20)), float(m.get("casaM", Apresentacao.CASA_M)))
	var vistos := {}
	var recusados := {}
	var marcas := {}
	var novas: Array = []
	for f in Modelo.figuras(vista):
		if not (f is Dictionary) or f.get("colocada") != true:
			continue
		var id := str(f.get("id", ""))
		var c := Vector2i(int(f.get("x", 0)), int(f.get("y", 0)))
		# Ordem 58: numa casa que o mapa bloqueia a figura não se põe de pé (recusa com nome: campo_da_mesa.gd),
		# como na arena do jogador. A figura continua na folha do Mestre.
		# Ordem 60: e não some em silêncio — fica marcada na casa dela, e a recusa nova vai aos alertas do Mestre.
		var recusa := CampoDaMesa.recusa_do_pe(mapa, origem, casa_m, c)
		if recusa != "":
			var e := {"nome": Modelo.nome_mestre(f), "casa": c, "recusa": recusa}
			marcas[id] = e
			if CampoDaMesa.anotar_recusa(_pes_recusados, recusados, id, recusa):
				novas.append(e)
			continue
		vistos[id] = true
		var no: Node3D = _nos.get(id)
		if no == null:
			no = _nova_figura(f)
			_nos[id] = no
			_figuras.add_child(no)
		no.position = pe_figura(c)
		(no.get_node("Rotulo") as Label3D).text = Modelo.nome_mestre(f)
		# Morta: deitada como no site. Caída (viva): também deitada, para o Mestre a ver no chão.
		var deitada: bool = f.get("caido") == true or f.get("vivo") == false
		var marcador := no.get_node("Marcador") as Node3D
		_repor_prumo(marcador)
		Marcador.deitar(marcador, deitada)
		_assentar(marcador, c, deitada)
		# ORDEM MAPA-JOGÁVEL: a casa de água pisa-se; a figura mexe o lago (salpico, anéis — ORDEM ÁGUA-REAÇÃO).
		CampoDaMesa.seguir_na_agua(mapa, no, casa_m * Assentamento.RAIO_PEGADA_FRAC)
	for id in _nos.keys():
		if not vistos.has(id):
			(_nos[id] as Node).queue_free()
			_nos.erase(id)
	_pes_recusados = recusados
	if _mat_recusa == null:
		_mat_recusa = _material_sobre(Color.WHITE, true, 2)
	CampoDaMesa.marcar_recusas(self, _marcas_recusa, marcas, origem, casa_m, _mat_recusa)
	var aviso := CampoDaMesa.aviso_das_recusas(novas, true)
	if aviso != "":
		recusas_novas.emit(aviso)
	desenhar_fogo(vista)
	var vez := str(vista.get("vezId", "")) if vista.get("vezId") is String else ""
	_anel.visible = _nos.has(vez)
	if _anel.visible:
		var cv := casa_de_ponto((_nos[vez] as Node3D).position)
		var pg := pegada_figura(cv)
		_anel.transform = Transform3D(_inclinacao(pg), (_nos[vez] as Node3D).position + (pg["normal"] as Vector3) * 0.045)
	# ORDEM-D-AUD-06: os marcadores de alvo acompanham as figuras refeitas (uma figura que saiu leva o seu).
	if not _ids_alvo.is_empty():
		marcar_alvos(_ids_alvo)
	_seguir_clima_do_ambiente(vista)


# ---------------------------------------------------------------- o pé das figuras (Ordem 44, parte B)

## Onde pousa o pé de uma figura na casa: no centro, à altura da BASE INCLINADA com a encosta (assentamento.gd
## `pegada`, com o raio da pegada da arena do jogador: a altura é o `peM` que o servidor tem para a casa).
func pe_figura(c: Vector2i) -> Vector3:
	var p := centro_da_casa(c)
	return Vector3(p.x, float(pegada_figura(c)["y"]), p.z)


## A base de uma figura na casa `c`: {y, gradiente, normal, enterra, flutua} (assentamento.gd `pegada`).
func pegada_figura(c: Vector2i) -> Dictionary:
	var p := centro_da_casa(c)
	return Assentamento.pegada(p.x, p.z, Assentamento.raio_pegada(casa_m))


## A regra da base inclinada no marcador do site. A raiz do marcador deita-se no plano da base: o anel e a
## sombra de contacto (filhos dela) ficam no plano da encosta, à folga do site (0,035 e 0,018 m). O corpo de
## pé fica a prumo: o pivô desfaz a inclinação e segue o plano por baixo com um cisalhamento vertical (cada
## ponto do corpo sobe o que o plano sobe debaixo dele) — o fundo plano do cilindro do site assenta inteiro
## no plano, sem flutuar nem atravessar, e o eixo continua vertical. A cabeça desfaz o cisalhamento (fica
## redonda, no mesmo sítio). A cápsula da arena do jogador tem o fundo redondo e por isso sobe
## `subida_do_corpo`; um fundo plano rígido e a prumo não pode tocar um plano inclinado sem flutuar de um lado.
## O corpo caído deita-se no plano da base (Marcador.deitar no espaço da raiz inclinada). Num chão plano é
## tudo a identidade: o marcador fica como o site o desenha.
func _assentar(marcador: Node3D, c: Vector2i, deitada: bool) -> void:
	var pg := pegada_figura(c)
	var inclina := _inclinacao(pg)
	marcador.transform = Transform3D(inclina, Vector3.ZERO)
	if deitada:
		return
	var s := _cisalha(pg["gradiente"])
	var pivo := marcador.get_node("Pivo") as Node3D
	pivo.transform = Transform3D(inclina.inverse() * s, Vector3.ZERO)
	var cabeca := pivo.get_node_or_null("Cabeca") as Node3D
	if cabeca != null:
		cabeca.transform = Transform3D(s.inverse(), cabeca.position)


## Antes de deitar ou de assentar outra vez: o pivô e a cabeça como o site os cria (sem inclinação).
func _repor_prumo(marcador: Node3D) -> void:
	var pivo := marcador.get_node("Pivo") as Node3D
	pivo.transform = Transform3D.IDENTITY
	var cabeca := pivo.get_node_or_null("Cabeca") as Node3D
	if cabeca != null:
		cabeca.transform = Transform3D(Basis.IDENTITY, cabeca.position)


## A rotação que leva o «para cima» à normal do plano da base (identidade num chão plano).
func _inclinacao(pg: Dictionary) -> Basis:
	return Basis(Quaternion(Vector3.UP, (pg["normal"] as Vector3).normalized()))


## O cisalhamento vertical do plano y = gx·x + gz·z: (x, y, z) → (x, y + gx·x + gz·z, z).
static func _cisalha(g: Vector2) -> Basis:
	return Basis(Vector3(1.0, g.x, 0.0), Vector3(0.0, 1.0, 0.0), Vector3(0.0, g.y, 1.0))


# ---------------------------------------------------------------- clima (Ordens 40–42; Ordem 45)

## Liga o clima do ecrã do Mestre pelo nome da preferência «clima» da arena do jogador («nenhum», «chuva-fraca»,
## «chuva-forte», «neve-fraca», «neve-forte»). Só apresentação.
func definir_clima(nome: String) -> bool:
	return clima.definir_por_nome(nome)


## O clima de jogo que o Mestre escolheu (aba Ambiente → servidor → vista) passa ao ecrã dele quando muda.
## Entre mudanças, o que se ligou à mão (definir_clima) fica.
func _seguir_clima_do_ambiente(vista: Dictionary) -> void:
	var a := Modelo.painel_ambiente(vista)
	var nome := str(a.get("clima")) if a.get("clima") is String else ""
	if nome == _clima_do_ambiente:
		return
	_clima_do_ambiente = nome
	var alvo := str(CLIMA_DO_AMBIENTE.get(nome, "nenhum"))
	if alvo == "nenhum" and clima.tipo == "nenhum":
		return  # já não chove nem neva: não se acorda o módulo para nada
	definir_clima(alvo)


# ---------------------------------------------------------------- câmara livre (decisão 10; site REF_29)

## Entra na câmara livre. A câmara da mesa fica congelada (sem processo nem gestos): sair é exacto.
func entrar_camara_livre() -> void:
	if camara_livre.ativa:
		return
	camera.set_process(false)
	camera.set_process_unhandled_input(false)
	var tam := Vector2(largura * casa_m, altura * casa_m)
	var meio := origem + tam * 0.5
	var alvo := Vector3.INF
	# FU-1 volta 2: o ecrã do Mestre em retrato pede para a câmara livre entrar a olhar para o meio das figuras.
	if livre_olha_figuras and not _nos.is_empty():
		var soma := Vector3.ZERO
		for no in _nos.values():
			soma += (no as Node3D).global_position
		alvo = soma / float(_nos.size())
	camara_livre.entrar(Vector3(meio.x, altura_chao(meio.x, meio.y), meio.y), tam, alvo)


## Volta à câmara do jogo, tal como estava.
func sair_camara_livre() -> void:
	camara_livre.sair()
	camera.current = true
	camera.set_process(true)
	camera.set_process_unhandled_input(true)


func camara_livre_ativa() -> bool:
	return camara_livre != null and camara_livre.ativa


## Ordem HUD: o nó do modelo 3D da figura em cena (o marcador do site), para o retrato dela (hud/retratos.gd).
func modelo_da_figura(id: String) -> Node3D:
	var no: Node3D = _nos.get(id)
	return no.get_node_or_null("Marcador") as Node3D if no != null else null


func figuras_desenhadas() -> int:
	return _nos.size()


## Ordem 58: as figuras colocadas em casas que o mapa bloqueia e que por isso não se põem de pé na arena:
## figuraId -> «FLORESTA-E08-CASA-BLOQUEADA: (x,y) motivo» (campo_da_mesa.gd `recusa_do_pe`).
func pes_recusados() -> Dictionary:
	return _pes_recusados.duplicate()


## Ordem 60: o motivo por que a figura `id` não está de pé («escarpa», «água funda»…), ou "" se está (a folha).
func motivo_do_pe_recusado(id: String) -> String:
	return CampoDaMesa.motivo_da_recusa(str(_pes_recusados[id])) if _pes_recusados.has(id) else ""


## Centro da casa, em cima do chão do mapa (a altura do relevo nesse ponto), como na arena do jogador.
func centro_da_casa(c: Vector2i) -> Vector3:
	return Assentamento.centro_casa(origem, casa_m, c)


func casa_de_ponto(p: Vector3) -> Vector2i:
	return Vector2i(floori((p.x - origem.x) / casa_m), floori((p.z - origem.y) / casa_m))


func dentro(c: Vector2i) -> bool:
	return c.x >= 0 and c.y >= 0 and c.x < largura and c.y < altura


## Destaca as casas que o servidor mandou (o cliente não as escolhe): remendos no relevo (0,94 da casa, cab577 a
## 50%) e o contorno de cada casa (f5d59b) amostrado no relevo.
func destacar(casas: Array) -> void:
	var lista: Array[Vector2i] = []
	for c in casas:
		lista.append(c)
	_casas_destacadas = lista
	if lista.is_empty():
		_destaques.mesh = null
		_contornos.mesh = null
		return
	var remendos: Array = []
	for c in lista:
		remendos.append([c, COR_DESTAQUE])
	_destaques.mesh = CampoDaMesa.malha_casas(origem, casa_m, remendos, 0.94, LEVANTA_DESTAQUE)
	var im := ImmediateMesh.new()
	im.surface_begin(Mesh.PRIMITIVE_LINES)
	var m := casa_m * 0.47
	var n := CampoDaMesa.DIVISOES_CASA
	for c in lista:
		var o := centro_da_casa(c)
		var cantos := [Vector2(o.x - m, o.z - m), Vector2(o.x + m, o.z - m), Vector2(o.x + m, o.z + m), Vector2(o.x - m, o.z + m)]
		for k in 4:
			var a: Vector2 = cantos[k]
			var b: Vector2 = cantos[(k + 1) % 4]
			for i in n:
				var p0 := a.lerp(b, float(i) / n)
				var p1 := a.lerp(b, float(i + 1) / n)
				im.surface_add_vertex(CampoDaMesa.no_chao(p0.x, p0.y, LEVANTA_CONTORNO))
				im.surface_add_vertex(CampoDaMesa.no_chao(p1.x, p1.y, LEVANTA_CONTORNO))
	im.surface_end()
	_contornos.mesh = im


func casas_destacadas() -> Array[Vector2i]:
	return _casas_destacadas


## ORDEM-D-AUD-06: marca as figuras `ids` (os alvos que o servidor mandou nas opções da criatura da vez) com o
## marcador de alvo da jogadora (cenas/comum/marcador_alvo.gd). Lista vazia tira-os. Devolve quantos ficaram.
func marcar_alvos(ids: Array) -> int:
	_ids_alvo = []
	for id in ids:
		if not _ids_alvo.has(str(id)):
			_ids_alvo.append(str(id))
	if _marcas_alvo == null or not is_instance_valid(_marcas_alvo):
		if _ids_alvo.is_empty():
			return 0
		_marcas_alvo = Node3D.new()
		_marcas_alvo.name = "Alvos"
		add_child(_marcas_alvo)
	return MarcadorAlvo.sincronizar(_marcas_alvo, _ids_alvo, func(id): return _nos.get(id))


## ORDEM-D-AUD-06: os marcadores de alvo em cena, por id da figura.
func marcadores_alvo() -> Dictionary:
	var saida := {}
	if _marcas_alvo != null and is_instance_valid(_marcas_alvo):
		for m in _marcas_alvo.get_children():
			if not m.is_queued_for_deletion():
				saida[str(m.get_meta("alvo_id", ""))] = m
	return saida


## Ordem 13: as casas a arder da vista (o combustível de cada uma está na aba Ambiente).
func desenhar_fogo(vista: Dictionary) -> void:
	_casas_fogo.clear()
	var m = vista.get("mestre")
	var fogo = m.get("fogo") if m is Dictionary else null
	if fogo is Dictionary and fogo.get("casas") is Array:
		for k in fogo["casas"]:
			if k is Dictionary:
				var c := Vector2i(int(k.get("x", -1)), int(k.get("y", -1)))
				if dentro(c):
					_casas_fogo.append(c)
	_desenhar_casas_fogo()


func _desenhar_casas_fogo() -> void:
	var lista: Array = []
	for c in _casas_fogo:
		if dentro(c):
			lista.append([c, COR_FOGO])
	_fogo.mesh = CampoDaMesa.malha_casas(origem, casa_m, lista, 0.96, LEVANTA_FOGO)


func casas_a_arder() -> Array[Vector2i]:
	return _casas_fogo


## O toque: o raio da câmara contra o relevo do mapa (como na arena do jogador).
func casa_em_tela(posicao: Vector2) -> Vector2i:
	var hit = CampoDaMesa.ponto_no_chao(camera.project_ray_origin(posicao), camera.project_ray_normal(posicao))
	if hit == null:
		return Vector2i(-1, -1)
	var c := casa_de_ponto(hit)
	return c if dentro(c) else Vector2i(-1, -1)


func _ao_toque(posicao: Vector2) -> void:
	var c := casa_em_tela(posicao)
	if dentro(c):
		casa_tocada.emit(c)


## FU-1 VOLTA 3 (F3): a prioridade de desenho dos nomes das figuras, acima de todas as camadas do tabuleiro (≤ 4).
const PRIORIDADE_NOME := 10


func _nova_figura(f: Dictionary) -> Node3D:
	var no := Node3D.new()
	no.name = "Figura_" + str(f.get("id", ""))
	var altura_m := float(f.get("alturaM")) if (f.get("alturaM") is float or f.get("alturaM") is int) else 0.0
	var forma := str(f.get("marcador")) if f.get("marcador") is String else "marcador"
	var marcador: Node3D = Marcador.criar(altura_m, forma, _entradas)
	marcador.add_to_group(Clima.GRUPO_FIGURA)  # ordem 40: a figura responde ao clima (molhada, neve em cima)
	_entradas += 1
	_por_cima_da_relva(marcador.get_node("Anel") as MeshInstance3D, 4)
	_por_cima_da_relva(marcador.get_node("Contacto") as MeshInstance3D, 3)
	no.add_child(marcador)
	var rotulo := Label3D.new()
	rotulo.name = "Rotulo"
	rotulo.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	rotulo.no_depth_test = true
	rotulo.font_size = 48
	rotulo.pixel_size = 0.01
	rotulo.outline_size = 8
	# FU-1 VOLTA 3 (F3, 30/11/2026): o nome desenha-se DEPOIS dos anéis, sombras de contacto, destaques e marcas do
	# tabuleiro (prioridades 0–4, `_material_sobre`): o anel de outro peão já não passa por cima das letras (fotos
	# 04a/08a da volta 2: o anel laranja sobre o «Ba» de «Bancada»). O contorno das letras fica logo por baixo delas.
	rotulo.render_priority = PRIORIDADE_NOME
	rotulo.outline_render_priority = PRIORIDADE_NOME - 1
	rotulo.position.y = float(marcador.get_meta("altura_m")) + 0.35
	no.add_child(rotulo)
	return no


## Ordem 45: o anel e a sombra de contacto do site ficam a 0,035 e 0,018 m do chão — debaixo da relva pisada do
## mapa (0,18–0,33 m). Desenham-se com o shader `sobre_relevo` (o das linhas e destaques: puxado para a câmara,
## por cima da relva), com a cor do site. A malha e o material do site ficam como são (o material de cima é
## transparente e sem luz, por isso o clima continua a deixá-los de fora, como os deixava).
func _por_cima_da_relva(mi: MeshInstance3D, prioridade: int) -> void:
	var original := mi.mesh.surface_get_material(0) as StandardMaterial3D
	var cor := original.albedo_color if original != null else Color.WHITE
	var vazio := StandardMaterial3D.new()
	vazio.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	vazio.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	vazio.albedo_color = Color(cor, 0.0)
	vazio.next_pass = _material_sobre(cor, false, prioridade)
	mi.material_override = vazio
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _nova_camada(nome: String, prioridade: int) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = nome
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.material_override = _material_sobre(Color.WHITE, true, prioridade)
	add_child(mi)
	return mi


func _material_sobre(cor: Color, da_instancia: bool, prioridade: int) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = SH_SOBRE
	m.set_shader_parameter("cor", cor)
	m.set_shader_parameter("cor_da_instancia", da_instancia)
	m.render_priority = prioridade
	return m
