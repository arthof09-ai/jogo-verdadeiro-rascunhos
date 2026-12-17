extends CanvasLayer
## HUD da jogadora (JV2.3, pelo que o Mestre aprovou; o visual fino é da V1.2).
##
## - Barra SÓ com Ataque · Mover · Consumível, e Encerrar quando a vez é dela (palavra do Mestre).
## - ⚙ no canto SUPERIOR ESQUERDO com TODAS as configurações (gráficos, câmera, zoom,
##   tela vermelha com 2 interruptores, sair da mesa).
## - Painéis a 55% de opacidade, texto sólido.
## - Números de dano flutuantes por tipo, também nos golpes recebidos (só os que o servidor deixa ela ver).
## - Tela vermelha gradual desde 25% da vida DELA, com pulso.
## - Safe-area; textos com 12 px reais ou mais; nada técnico na tela.
## - Mostra ROOM_OPTIONS como o servidor as manda: nunca calcula alcance, caminho nem CA.
## - Ordem CAIXA-HUD-JOGADORA: a CAIXA DA ORDEM DE TURNOS (a mesma do Mestre: hud/caixa_ordem.gd) no canto de cima,
##   à direita, como o Mestre a escolheu — ligada/desligada e o modo (dinâmico/iniciativa) vêm do servidor
##   (ROOM_SNAPSHOT `caixa`). A jogadora não a muda (sem o botão «Modo iniciativa»). A ordem dinâmica é a DA PARTY
##   (só pelos eventos que ela recebe); a de iniciativa é a `iniciativa`/`vezId` do snapshot. Nada do Mestre.
## A entrada (nome e senha) é do lobby (cenas/lobby).

signal modo_pedido(modo: int, extra: Dictionary)
signal acao_pedida(acao: Dictionary)
signal preferencia_mudou(chave: String, valor: Variant)

const Arena := preload("res://cenas/arena/arena.gd")
## ORDEM DADOS DE APRESENTAÇÃO: as cores e os tamanhos de apresentação vêm da tabela única.
const Apresentacao := preload("res://dados/apresentacao.gd")
## Ordem 52: a escolha do perfil gráfico (lista, nomes, ficheiro, linha «Gráficos») vive num só sítio, partilhado
## com o ecrã do Mestre (aba Sala). Os valores são os de antes.
const EscolhaPerfil := preload("res://arte/perfis/escolha_perfil.gd")
## Ordem CAIXA-HUD-JOGADORA: o modelo da ordem, a caixa e os retratos — as MESMAS peças do ecrã do Mestre (Ordem HUD).
## As cores da caixa lêem todas da tabela (dados/apresentacao.gd, em caixa_ordem.gd e retratos.gd): painel, moldura,
## letras e fundo do retrato (Ordem CAIXA-TESTE-ESTETICA, teste visual). Nenhuma cor nova aqui.
## Ordem CAIXA-JANELA (B3): a frase mais comprida da faixa em combate (`_texto_faixa`): a largura que se lhe guarda.
const FAIXA_MAIS_LONGA := "A mesa está em pausa. O Mestre já volta."
const OrdemTurnos := preload("res://hud/ordem_turnos.gd")
## Plano 2, F3: o contador de Vantagem/Desvantagem (DESENHO-CONTADOR-VD-v2) e a fórmula do dado (§7.3).
const ContadorVD := preload("res://hud/contador_vd.gd")
const FormulaDado := preload("res://hud/formula_dado.gd")
## Plano 2, F3 item 2: quanto tempo a frase do ataque DELA (com a fórmula) fica no ecrã. A forma mais simples que
## cumpre o critério (OCR a 500 ms): o Aviso de cima, como as frases da batalha. O desenho exacto é do Mestre.
const SEGUNDOS_FORMULA := 6.0
const CaixaOrdem := preload("res://hud/caixa_ordem.gd")
const Retratos := preload("res://hud/retratos.gd")

const ARQ_PREF := EscolhaPerfil.ARQ
const LARGURA_BASE := Apresentacao.LARGURA_BASE
const ALTURA_BASE := Apresentacao.ALTURA_BASE
const FONTE_BASE := Apresentacao.FONTE_BASE
const FONTE_MIN_PX_REAIS := Apresentacao.FONTE_MIN_PX_REAIS
const MARGEM_BASE := Apresentacao.MARGEM_BASE
const OPACIDADE_PAINEL := Apresentacao.OPACIDADE_PAINEL
const LIMIAR_TELA_VERMELHA := 0.25
const PERFIS := EscolhaPerfil.PERFIS
const NOMES_PERFIS := EscolhaPerfil.NOMES
const CAMERAS := ["fixa", "360", "panorama"]
const NOMES_CAMERAS := ["Fixa", "360°", "Panorama"]
## PROVISÓRIO: a paleta final é da V1.2 (Plano B). As chaves "cortante" e "perfurante"
## são as das fichas de exemplo do servidor (campo `tipo`/`tipos` das técnicas).
const CORES_DANO := Apresentacao.CORES_DANO
## `resultado` do evento `ataque` (sala.js RESULTADOS) → frase simples.
const FRASES_ATAQUE := {
	"acerto": "Acertou!",
	"erro": "Errou.",
	"critico": "Crítico!",
	"falha_critica": "Falha crítica!",
}
## As frases das desgraças, do relógio de morte e do fim vêm prontas do Estado (`frase_batalha`),
## iguais às do site vivo: ver hud/frases_batalha.gd.
const SEGUNDOS_FRASE_BATALHA := 6.0
const SHADER_TELA_VERMELHA := """
shader_type canvas_item;
uniform float intensidade : hint_range(0.0, 1.0) = 0.0;
uniform vec4 cor : source_color = vec4(0.75, 0.0, 0.0, 1.0);
void fragment() {
	vec2 c = (UV - vec2(0.5)) * vec2(2.0, 2.0);
	float d = length(c * vec2(1.0, 0.8));
	float borda = smoothstep(0.30, 1.15, d);
	COLOR = vec4(cor.rgb, intensidade * mix(0.18, 0.85, borda));
}
"""

var arena = null  # a cena da arena (definida por ela)
## Ordem DEFINIÇÕES-INTERRUPTORES (auditoria mesa × protótipo, 12/12): «numeros_dano» e «ajuda_grid» nascem Ligados e
## guardam-se com as outras (user://preferencias.cfg, [pref]); são preferência de ecrã deste aparelho, nada vai ao servidor.
var pref := {"perfil": "medio", "camera": "fixa", "tela_vermelha": true, "pulso": true, "contador_vd": true,
	"numeros_dano": true, "ajuda_grid": true}

@onready var _raiz: Control = $Raiz
@onready var _tela_vermelha: ColorRect = $Raiz/TelaVermelha
@onready var _numeros: Control = $Raiz/Numeros
@onready var _seguro: MarginContainer = $Raiz/Seguro
@onready var _faixa: Label = $Raiz/Seguro/Camadas/Faixa
@onready var _aviso: Label = $Raiz/Seguro/Camadas/Aviso
@onready var _coluna: VBoxContainer = $Raiz/Seguro/Camadas/ColunaEsquerda
@onready var _botao_config: Button = $Raiz/Seguro/Camadas/ColunaEsquerda/BotaoConfig
@onready var _painel_config: PanelContainer = $Raiz/Seguro/Camadas/ColunaEsquerda/PainelConfig
@onready var _barra: HBoxContainer = $Raiz/Seguro/Camadas/Barra
@onready var _b_ataque: Button = $Raiz/Seguro/Camadas/Barra/BotaoAtaque
@onready var _b_mover: Button = $Raiz/Seguro/Camadas/Barra/BotaoMover
@onready var _b_consumivel: Button = $Raiz/Seguro/Camadas/Barra/BotaoConsumivel
@onready var _b_encerrar: Button = $Raiz/Seguro/Camadas/Barra/BotaoEncerrar
@onready var _painel_escolha: PanelContainer = $Raiz/Seguro/Camadas/PainelEscolha

var _tema := Theme.new()
var _escala := 1.0
var _fonte := FONTE_BASE
var _modo_atual: int = Arena.Modo.NENHUM
var _tempo := 0.0
var _aviso_restante := 0.0
var _mat_vermelha: ShaderMaterial
var _reacao_mostrada := ""

var _op_perfil: OptionButton
var _op_camera: OptionButton
var _chk_vermelha: CheckButton
var _chk_pulso: CheckButton
var _chk_contador: CheckButton
var _chk_numeros: CheckButton
var _chk_ajuda_grid: CheckButton
var _placa_aviso: Panel
var _contador: ContadorVD
## Plano 2, F3 (§4.2): a caixa em DECLARAÇÃO contra o alvo marcado (a `vd` da opção de ataque); vazio = repouso.
var _vd_declarado: Dictionary = {}
var _vd_alvo := ""
## Plano 2, F3 item 1: os números do MESMO golpe saem lado a lado (um por tipo), não por cima uns dos outros.
var _dano_quadro := -1
var _dano_alvo := ""
var _dano_x := 0.0
var _fonte_numero: FontVariation = null
var _caixa_escolha: VBoxContainer
var _titulo_escolha: Label

# Gavetas do site (jogo.js renderAcoes, lido no site vivo a 08/11/2026): a barra de baixo continua só com
# Ataque, Mover, Consumível (e Encerrar) — regra do Mestre. As outras acções vivem onde o site as tem:
# - no modo Mover: «Sair c/ segurança» (Desvincular: uma intenção que se gasta na partida) e «Correr»;
#   ordem 15: e «Apagar o fogo» (a arder, sem chuva: gasta a Acção de Movimento). No site é um botão da faixa base;
#   aqui fica na gaveta do Mover, porque a barra continua só com as quatro (regra do Mestre) e é o movimento que paga;
# - na gaveta do Ataque: «Transformação · N PA», com Confirmar;
# - na ficha (o chip «FICHA ▸»), secção Reacção: «Declarar Defender».
var _gaveta: HBoxContainer
var _g_seguranca: Button
var _g_correr: Button
var _g_transformar: Button
var _g_apagar: Button
var _gaveta_de: int = 0  # Arena.Modo.NENHUM; o modo cuja gaveta está aberta
var sair_com_seguranca := false  # a intenção do Desvincular, que a arena gasta na partida
var _a_correr := false
var _correr_pedido := false
var _avisar_corrida := false
var _b_ficha: Button
var _painel_ficha: PanelContainer
var _b_defender: Button
var _texto_defender: Label

## HUD-MESA-PROTÓTIPO (itens 1, 3, 7 e 21): os estados da faixa de baixo que faltavam (jogo.js renderAcoes): a prévia
## (← Voltar · ✓ Confirmar), a rolagem (✓ Confirmar), a andar (■ Parar), confirmar o fim da vez (← Voltar · ✓ Sim,
## encerrar) e o fim da batalha. No estado de base a barra é a de sempre (as quatro); nos outros, a barra dá lugar às
## acções do estado, no mesmo sítio — a faixa nunca muda de tamanho.
var _acoes_estado: HBoxContainer
var _e_voltar: Button
var _e_confirmar: Button
var _e_parar: Button
var _e_sim: Button
var _andando := false
var _em_previa := false
var _confirmar_fim := false
## Item 3: o ataque dela que saiu do Confirmar da prévia, à espera do evento (o alvo), e a rolagem que chegou, à espera do
## 2.º Confirmar: {frase, formula, danos: [[alvo, valor, tipo, em_mim], ...]}.
var _rolagem_alvo := ""
var _rolagem: Dictionary = {}

## Ordem CAIXA-HUD-JOGADORA: a caixa da ordem de turnos (o que o Mestre escolheu, do servidor).
var ordem_turnos := OrdemTurnos.new()
## A escolha do Mestre: a caixa aparece? (false até o servidor dizer: sala de espera ou servidor de antes desta ordem.)
var caixa_ligada := false
var _caixa: CaixaOrdem
var _retratos: Retratos
var _caixa_pendente := false


func _ready() -> void:
	_carregar_preferencias()
	_montar_tema()
	_montar_layout()
	_montar_config()
	_montar_escolha()
	_montar_gaveta()
	_montar_acoes_estado()
	_montar_ficha()
	_montar_caixa()
	_montar_contador()
	_montar_tela_vermelha()
	get_viewport().size_changed.connect(_ao_redimensionar)
	_ao_redimensionar()

	_botao_config.pressed.connect(_alternar_config)
	_botao_config.draw.connect(_desenhar_engrenagem)
	_b_ataque.pressed.connect(_ao_botao.bind(Arena.Modo.ATAQUE))
	_b_mover.pressed.connect(_ao_botao.bind(Arena.Modo.MOVER))
	_b_consumivel.pressed.connect(_ao_botao_consumivel)
	_b_encerrar.pressed.connect(_pedir_encerrar)

	Rede.ligacao_mudou.connect(_ao_ligacao)
	Rede.recibo_recebido.connect(_ao_recibo)
	Rede.recusa_recebida.connect(_ao_recusa)
	Rede.erro_recebido.connect(_ao_erro)
	Estado.opcoes_mudaram.connect(_atualizar)
	Estado.opcoes_mudaram.connect(_ao_opcoes_novas)
	Estado.snapshot_aplicado.connect(_atualizar)
	Estado.evento_aplicado.connect(_ao_evento)
	Estado.pausa_mudou.connect(_ao_pausa)
	Estado.dano_visto.connect(_ao_dano)
	Estado.ataque_visto.connect(_ao_ataque)
	Estado.frase_batalha.connect(_ao_frase_batalha)
	Estado.fase_mudou.connect(_ao_fase)
	Estado.snapshot_aplicado.connect(_carregar_caixa)
	# O snapshot pode ter chegado antes de a cena abrir (a jogadora entra pelo lobby): a caixa lê-o já, como a arena.
	if Estado.tem_snapshot:
		_carregar_caixa()
		# Ordem CAIXA-JANELA (B1): os eventos que o Estado aplicou entre esse snapshot e este `_ready` não passaram pelo
		# sinal (ainda não estava ligado). Repetem-se aqui, pela mesma ordem, sobre a ordem do snapshot.
		_repetir_eventos_antes_do_hud()
	_atualizar()


func _process(delta: float) -> void:
	_tempo += delta
	_atualizar_tela_vermelha()
	if _aviso_restante > 0.0:
		_aviso_restante -= delta  # item 9: a linha não se apaga por tempo
	_ajustar_placa_aviso()


# ---------------------------------------------------------------- API usada pela arena

func aplicar_preferencias_iniciais() -> void:
	for k in pref:
		preferencia_mudou.emit(k, pref[k])


func ao_modo_mudou(m: int) -> void:
	_modo_atual = m
	if arena != null and not bool(arena.get("previa_aberta")):
		_em_previa = false  # a arena fechou a prévia (o modo mudou, ou o alvo saiu das opções)
	_b_ataque.set_pressed_no_signal(m == Arena.Modo.ATAQUE)
	_b_mover.set_pressed_no_signal(m == Arena.Modo.MOVER)
	_b_consumivel.set_pressed_no_signal(m == Arena.Modo.CONSUMIVEL)
	_faixa.text = _texto_faixa()


## Mostra uma lista de escolhas. `itens` = [[texto, Callable], ...]
func escolher(titulo: String, itens: Array) -> void:
	_titulo_escolha.text = titulo
	for n in _caixa_escolha.get_children():
		if n != _titulo_escolha:
			n.queue_free()
	for par in itens:
		var b := Button.new()
		b.text = str(par[0])
		var cb: Callable = par[1]
		b.pressed.connect(_ao_escolha.bind(cb))
		_caixa_escolha.add_child(b)
	var cancelar := Button.new()
	cancelar.text = "Cancelar"
	cancelar.pressed.connect(_ao_escolha.bind(Callable()))
	_caixa_escolha.add_child(cancelar)
	_painel_escolha.visible = true
	_ancorar.call_deferred(_painel_escolha, Control.PRESET_CENTER)


## Nome para mostrar. Nunca mostra um id opaco: usa `nome`, um id legível, ou `padrao`.
## (A `arma` do ROOM_OPTIONS é o id da técnica, ex.: "chicote-teste" → "Chicote teste".)
func nome_legivel(v, nome, padrao: String) -> String:
	if nome is String and nome != "":
		return nome
	if v is Dictionary and v.get("nome") is String:
		return v["nome"]
	if v is String:
		var re := RegEx.create_from_string("^[a-z]+(-[a-z]+)*$")
		if re.search(v) != null:
			var t: String = v.replace("-", " ")
			return t.substr(0, 1).to_upper() + t.substr(1)
	return padrao


# ---------------------------------------------------------------- montagem

func _montar_tema() -> void:
	var painel := StyleBoxFlat.new()
	painel.bg_color = Apresentacao.COR_PAINEL
	painel.set_corner_radius_all(14)
	painel.set_content_margin_all(18)
	_tema.set_stylebox("panel", "PanelContainer", painel)
	var estilos := {
		"normal": Apresentacao.COR_BOTAO,
		"hover": Apresentacao.COR_BOTAO_POR_CIMA,
		"pressed": Apresentacao.COR_BOTAO_CARREGADO,
		"disabled": Apresentacao.COR_BOTAO_DESLIGADO,
	}
	for nome in estilos:
		var sb := StyleBoxFlat.new()
		sb.bg_color = estilos[nome]
		sb.set_corner_radius_all(12)
		sb.set_content_margin_all(12)
		_tema.set_stylebox(nome, "Button", sb)
	var foco := StyleBoxFlat.new()
	foco.draw_center = false
	foco.set_border_width_all(3)
	foco.border_color = Apresentacao.COR_FOCO
	foco.set_corner_radius_all(12)
	_tema.set_stylebox("focus", "Button", foco)
	_tema.set_color("font_color", "Label", Apresentacao.COR_TEXTO)
	_tema.set_color("font_color", "Button", Apresentacao.COR_TEXTO)
	_tema.set_color("font_pressed_color", "Button", Apresentacao.COR_TEXTO)
	_tema.set_color("font_disabled_color", "Button", Apresentacao.COR_TEXTO_FRACO)
	_raiz.theme = _tema


func _montar_layout() -> void:
	for c in [_raiz, _tela_vermelha, _numeros, _seguro]:
		(c as Control).set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tela_vermelha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_numeros.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_seguro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	$Raiz/Seguro/Camadas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_coluna.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_barra.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_faixa.add_theme_constant_override("outline_size", 8)
	_faixa.add_theme_color_override("font_outline_color", Apresentacao.COR_CONTORNO_TEXTO)
	_aviso.add_theme_constant_override("outline_size", 8)
	_aviso.add_theme_color_override("font_outline_color", Apresentacao.COR_CONTORNO_TEXTO)
	# Plano 2, F3 item 2: a frase do Aviso (agora com a fórmula do dado) assenta numa placa densa — lê-se sobre qualquer
	# fundo (relva, água, sombra; OCR a 500 ms sobre 4 fundos, P3 §B3). A forma mais simples; o desenho exacto é do Mestre.
	var placa := StyleBoxFlat.new()
	placa.bg_color = Apresentacao.COR_VD_FUNDO
	placa.set_corner_radius_all(10)
	_placa_aviso = Panel.new()
	_placa_aviso.name = "PlacaAviso"
	_placa_aviso.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_placa_aviso.add_theme_stylebox_override("panel", placa)
	_placa_aviso.visible = false
	$Raiz/Seguro/Camadas.add_child(_placa_aviso)
	$Raiz/Seguro/Camadas.move_child(_placa_aviso, _aviso.get_index())  # por baixo da frase
	_botao_config.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_coluna.add_theme_constant_override("separation", 10)
	_barra.add_theme_constant_override("separation", 14)


func _montar_config() -> void:
	var caixa := VBoxContainer.new()
	caixa.add_theme_constant_override("separation", 12)
	_painel_config.add_child(caixa)
	var titulo := Label.new()
	titulo.text = "Configurações"
	caixa.add_child(titulo)

	_op_perfil = EscolhaPerfil.seletor()
	_op_perfil.select(maxi(0, PERFIS.find(pref["perfil"])))
	_op_perfil.item_selected.connect(_ao_perfil)
	caixa.add_child(_linha("Gráficos", _op_perfil))

	_op_camera = OptionButton.new()
	for i in NOMES_CAMERAS.size():
		_op_camera.add_item(NOMES_CAMERAS[i], i)
	_op_camera.select(maxi(0, CAMERAS.find(pref["camera"])))
	_op_camera.item_selected.connect(_ao_camera)
	caixa.add_child(_linha("Câmera", _op_camera))

	var repor := Button.new()
	repor.text = "Repor o zoom"
	repor.pressed.connect(_ao_repor_zoom)
	caixa.add_child(repor)

	# Ordem DEFINIÇÕES-INTERRUPTORES: os interruptores de apresentação em duas colunas — com os dois novos, numa coluna
	# só o «Fechar» saía do ecrã a 780×360 (REF_20, testes/medir_painel_config.gd); ao alto há largura de sobra.
	var interruptores := GridContainer.new()
	interruptores.name = "Interruptores"
	interruptores.columns = 2
	interruptores.add_theme_constant_override("h_separation", 18)
	interruptores.add_theme_constant_override("v_separation", 12)
	caixa.add_child(interruptores)

	_chk_vermelha = CheckButton.new()
	_chk_vermelha.text = "Tela vermelha"
	_chk_vermelha.set_pressed_no_signal(bool(pref["tela_vermelha"]))
	_chk_vermelha.toggled.connect(_ao_chk_vermelha)
	interruptores.add_child(_chk_vermelha)

	_chk_pulso = CheckButton.new()
	_chk_pulso.text = "Pulso da tela vermelha"
	_chk_pulso.set_pressed_no_signal(bool(pref["pulso"]))
	_chk_pulso.toggled.connect(_ao_chk_pulso)
	interruptores.add_child(_chk_pulso)

	# Ordem DEFINIÇÕES-INTERRUPTORES: os dois interruptores de apresentação do protótipo (DESENHO-CONTADOR-VD-v2 §8:
	# «ajuda do grid, números de dano»). Ligado = como sempre; Desligado = a ajuda/os números não se desenham aqui.
	_chk_ajuda_grid = CheckButton.new()
	_chk_ajuda_grid.name = "AjudaGrid"
	_chk_ajuda_grid.text = "Ajuda do grid"
	_chk_ajuda_grid.set_pressed_no_signal(bool(pref["ajuda_grid"]))
	_chk_ajuda_grid.toggled.connect(_ao_chk_ajuda_grid)
	interruptores.add_child(_chk_ajuda_grid)

	_chk_numeros = CheckButton.new()
	_chk_numeros.name = "NumerosDano"
	_chk_numeros.text = "Números de dano"
	_chk_numeros.set_pressed_no_signal(bool(pref["numeros_dano"]))
	_chk_numeros.toggled.connect(_ao_chk_numeros)
	interruptores.add_child(_chk_numeros)

	# Plano 2, F3 (desenho §8): um interruptor só, junto aos de apresentação. Nasce Ligado; Desligado esconde a caixa e
	# o painel (a fórmula continua no recibo de cada rolagem).
	_chk_contador = CheckButton.new()
	_chk_contador.name = "ContadorVantagem"
	_chk_contador.text = "Contador de Vantagem"
	_chk_contador.set_pressed_no_signal(bool(pref["contador_vd"]))
	_chk_contador.toggled.connect(_ao_chk_contador)
	interruptores.add_child(_chk_contador)

	var sair := Button.new()
	sair.text = "Sair da mesa"
	sair.pressed.connect(_pedir_sair)
	caixa.add_child(sair)

	var fechar := Button.new()
	fechar.text = "Fechar"
	fechar.pressed.connect(_fechar_config)
	caixa.add_child(fechar)


func _linha(texto: String, controle: Control) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	var l := Label.new()
	l.text = texto
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(l)
	h.add_child(controle)
	return h


func _montar_escolha() -> void:
	_caixa_escolha = VBoxContainer.new()
	_caixa_escolha.add_theme_constant_override("separation", 12)
	_painel_escolha.add_child(_caixa_escolha)
	_titulo_escolha = Label.new()
	_titulo_escolha.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_caixa_escolha.add_child(_titulo_escolha)


func _montar_tela_vermelha() -> void:
	var sh := Shader.new()
	sh.code = SHADER_TELA_VERMELHA
	_mat_vermelha = ShaderMaterial.new()
	_mat_vermelha.shader = sh
	_tela_vermelha.material = _mat_vermelha
	_tela_vermelha.color = Color.WHITE
	_tela_vermelha.visible = false


# ---------------------------------------------------------------- tamanho, letra e safe-area

func _ao_redimensionar() -> void:
	var janela := Vector2(get_window().size)
	_escala = minf(janela.x / LARGURA_BASE, janela.y / ALTURA_BASE)
	if _escala <= 0.0:
		_escala = 1.0
	# canvas_items + expand: 1 unidade = _escala px reais. Garante ≥ 13 px reais.
	_fonte = maxi(FONTE_BASE, ceili(FONTE_MIN_PX_REAIS / _escala))
	_tema.default_font_size = _fonte
	var lado := float(_fonte) * 2.4
	_botao_config.custom_minimum_size = Vector2(lado, lado)
	for b in [_b_ataque, _b_mover, _b_consumivel, _b_encerrar]:
		(b as Button).custom_minimum_size = Vector2(_fonte * 7.5, _fonte * 2.8)
	_painel_config.custom_minimum_size = Vector2(_fonte * 17.0, 0.0)
	_painel_escolha.custom_minimum_size = Vector2(_fonte * 12.0, 0.0)
	for b in [_g_seguranca, _g_correr, _g_apagar, _g_transformar]:
		(b as Button).custom_minimum_size = Vector2(_fonte * 9.0, _fonte * 2.8)
	for b in [_e_voltar, _e_confirmar, _e_parar, _e_sim]:
		(b as Button).custom_minimum_size = Vector2(_fonte * 7.5, _fonte * 2.8)
	_b_ficha.custom_minimum_size = Vector2(_fonte * 6.0, _fonte * 2.4)
	_painel_ficha.custom_minimum_size = Vector2(_fonte * 17.0, 0.0)
	_caixa.ajustar(_fonte)
	_contador.ajustar(_fonte)
	_pedir_desenho_caixa()  # Ordem CAIXA-JANELA: a fila refaz-se com a letra nova (os retratos e os nomes medem-se por ela)
	_aplicar_safe_area()
	_reposicionar.call_deferred()


func _aplicar_safe_area() -> void:
	var esq := 0.0
	var topo := 0.0
	var dir := 0.0
	var baixo := 0.0
	if OS.has_feature("mobile"):
		# Só Android/iOS implementam; noutras plataformas devolve a área útil do ecrã.
		var seguro := DisplayServer.get_display_safe_area()
		var tela := DisplayServer.screen_get_size()
		esq = maxf(0.0, seguro.position.x)
		topo = maxf(0.0, seguro.position.y)
		dir = maxf(0.0, tela.x - seguro.end.x)
		baixo = maxf(0.0, tela.y - seguro.end.y)
	_seguro.add_theme_constant_override("margin_left", int(MARGEM_BASE + esq / _escala))
	_seguro.add_theme_constant_override("margin_top", int(MARGEM_BASE + topo / _escala))
	_seguro.add_theme_constant_override("margin_right", int(MARGEM_BASE + dir / _escala))
	_seguro.add_theme_constant_override("margin_bottom", int(MARGEM_BASE + baixo / _escala))


func _reposicionar() -> void:
	_faixa.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_faixa.offset_left = float(_fonte) * 3.5  # não passa por cima da ⚙
	_faixa.offset_right = -float(_fonte) * 3.5
	_aviso.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_aviso.offset_top = float(_fonte) * 2.4
	_aviso.offset_left = float(_fonte) * 3.5
	_aviso.offset_right = -float(_fonte) * 3.5
	_ancorar(_coluna, Control.PRESET_TOP_LEFT)
	_ancorar(_barra, Control.PRESET_CENTER_BOTTOM)
	_barra.grow_vertical = Control.GROW_DIRECTION_BEGIN
	# A gaveta fica logo acima da barra (a barra nunca muda de tamanho, como a faixa do site).
	_ancorar(_gaveta, Control.PRESET_CENTER_BOTTOM)
	_gaveta.grow_vertical = Control.GROW_DIRECTION_BEGIN
	var subir := _barra.get_combined_minimum_size().y + 14.0
	_gaveta.offset_top -= subir
	_gaveta.offset_bottom -= subir
	_ancorar(_painel_escolha, Control.PRESET_CENTER)
	if _acoes_estado != null:
		_ancorar(_acoes_estado, Control.PRESET_CENTER_BOTTOM)
		_acoes_estado.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_posicionar_faixa_baixo()
	_posicionar_caixa()
	_posicionar_contador()


## A faixa de baixo (bloco B): por agora, nada a pôr no sítio além da barra e das acções do estado.
func _posicionar_faixa_baixo() -> void:
	pass


func _ancorar(c: Control, preset: int) -> void:
	c.reset_size()
	c.set_anchors_and_offsets_preset(preset, Control.PRESET_MODE_MINSIZE)
	c.grow_horizontal = Control.GROW_DIRECTION_BOTH if preset != Control.PRESET_TOP_LEFT else Control.GROW_DIRECTION_END


func _desenhar_engrenagem() -> void:
	var b := _botao_config
	var c := b.size * 0.5
	var r := minf(b.size.x, b.size.y) * 0.26
	var cor := Apresentacao.COR_TEXTO
	for i in 8:
		b.draw_set_transform(c, TAU * float(i) / 8.0, Vector2.ONE)
		b.draw_rect(Rect2(Vector2(-r * 0.22, -r * 1.4), Vector2(r * 0.44, r * 0.6)), cor)
	b.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	b.draw_circle(c, r, cor)
	b.draw_circle(c, r * 0.42, Apresentacao.COR_BOTAO_OPACO)


# ---------------------------------------------------------------- estado da tela

func _atualizar() -> void:
	var na_mesa: bool = Rede.na_mesa()
	var livre: bool = na_mesa and not Estado.pausada and not Rede.ha_intencao_em_voo() and not Rede.aguardando_mestre()
	# Q8 / site: com a arma no chão, o botão de ataque apanha-a (gasta o movimento desta vez).
	_b_ataque.disabled = not livre or (Estado.lista_opcao("ataques").is_empty() and not Estado.tem_acao("apanhar_arma")
		and not Estado.tem_acao("transformar"))
	# Ordem 15: a arder sem chuva, o Mover abre mesmo sem casas (a gaveta tem «Apagar o fogo»).
	_b_mover.disabled = not livre or (Estado.lista_opcao("mover").is_empty() and not Estado.tem_acao("apagar_fogo"))
	_b_consumivel.disabled = not livre or Estado.lista_opcao("consumiveis").is_empty()
	# Encerrar só aparece quando a vez é dela e o servidor o pôs em `acoes`.
	_b_encerrar.visible = Estado.e_minha_vez() and Estado.tem_acao("encerrar")
	_b_encerrar.disabled = not livre
	if not Estado.e_minha_vez():
		_em_previa = false
		_confirmar_fim = false
	var ef := estado_faixa()
	_barra.visible = na_mesa and Estado.fase == "combate" and ef == "base"
	_atualizar_acoes_estado(ef, livre)
	_pedir_desenho_caixa()
	_atualizar_gaveta(livre)
	_atualizar_ficha(livre)
	_atualizar_contador()
	_faixa.text = _texto_faixa()
	_ver_reacao(livre)


func _texto_faixa() -> String:
	if Rede.a_ligar():
		return "A conexão caiu. Voltando à mesa..." if Rede.ja_esteve_na_mesa() else "Conectando à mesa..."
	if not Rede.na_mesa():
		return ""
	if Estado.pausada:
		return FAIXA_MAIS_LONGA
	if Rede.aguardando_mestre():
		return "O Mestre está decidindo..."
	if Estado.fase == "lobby":
		return "Esperando o Mestre começar..."
	if Estado.fase == "fim":
		if Estado.desfecho == "vitoria":
			return "Vitória!"
		return "Fim da batalha"
	if Estado.e_minha_vez():
		var orc: float = Estado.orcamento_m()
		if _modo_atual == Arena.Modo.MOVER and orc >= 0.0:
			return "A sua vez · você pode andar até %s m" % _metros(orc)
		return "A sua vez"
	if Estado.vez_id != "":
		var f = Estado.figuras.get(Estado.vez_id)
		if Estado.e_jogadora(f) and Estado.nome_de(Estado.vez_id) != "":
			return "Vez de %s" % Estado.nome_de(Estado.vez_id)
		return "O Mestre narra"  # E-P11: igual para qualquer modo da criatura
	return ""


func _metros(m: float) -> String:
	return ("%.1f" % m).replace(".", ",")


func _ver_reacao(livre: bool) -> void:
	# TODO(JV1.x A-4): o servidor ainda manda `reacoes: []` sempre; a forma final vem com a janela de reação.
	var reacoes := Estado.lista_opcao("reacoes")
	if reacoes.is_empty() or not livre:
		return
	var r = reacoes[0]
	if not (r is Dictionary) or not (r.get("reacaoId") is String):
		return
	var rid: String = r["reacaoId"]
	if rid == _reacao_mostrada:
		return
	_reacao_mostrada = rid
	escolher("Reagir agora?", [
		["Sim", _emitir_acao.bind({"tipo": "reacao", "reacaoId": rid, "aceitar": true})],
		["Não", _emitir_acao.bind({"tipo": "reacao", "reacaoId": rid, "aceitar": false})],
	])


func _atualizar_tela_vermelha() -> void:
	var intensidade := 0.0
	if bool(pref["tela_vermelha"]):
		var f: float = Estado.vida_fracao_propria()
		if f >= 0.0 and f <= LIMIAR_TELA_VERMELHA:
			# Gradual: começa fraca nos 25% e chega ao máximo na vida zero.
			intensidade = lerpf(0.15, 1.0, (LIMIAR_TELA_VERMELHA - f) / LIMIAR_TELA_VERMELHA)
			if bool(pref["pulso"]):
				var ritmo := lerpf(0.6, 1.6, intensidade)  # pulsa mais depressa quanto pior
				intensidade *= 0.78 + 0.22 * sin(_tempo * TAU * ritmo)
	_mat_vermelha.set_shader_parameter("intensidade", intensidade)
	_tela_vermelha.visible = intensidade > 0.001


# ---------------------------------------------------------------- reações

func _ao_ligacao(_e: int) -> void:
	_atualizar()


func _ao_evento(e: Dictionary) -> void:
	ordem_turnos.registar_evento(e)  # Ordem CAIXA-HUD-JOGADORA: as mesmas regras do servidor, só com o que ela recebe
	if e.get("tipo") == "turno" and _contador != null:
		_contador.fechar()  # §5.1: a vez mudou — o painel fecha
	_atualizar()


func _ao_pausa(_p: bool) -> void:
	_atualizar()


func _ao_fase(_f: String) -> void:
	_atualizar()


func _ao_botao(m: int) -> void:
	_painel_config.visible = false
	if m == Arena.Modo.ATAQUE and Estado.tem_acao("apanhar_arma"):
		# Como no site (jogo.js 2355): a arma caída apanha-se ao tocar no ataque; o ataque fica para depois.
		_emitir_acao({"tipo": "apanhar_arma"})
		return
	if _modo_atual == m or _gaveta_de == m:
		_gaveta_de = Arena.Modo.NENHUM
		modo_pedido.emit(Arena.Modo.NENHUM, {})
	else:
		_gaveta_de = m
		modo_pedido.emit(m, {})
	_atualizar()


func _ao_botao_consumivel() -> void:
	_painel_config.visible = false
	if _modo_atual == Arena.Modo.CONSUMIVEL:
		modo_pedido.emit(Arena.Modo.NENHUM, {})
		return
	ao_modo_mudou(_modo_atual)  # o botão só fica marcado quando o modo entra mesmo
	var itens: Array = []
	var lista := Estado.lista_opcao("consumiveis")
	for i in lista.size():
		var o = lista[i]
		if o is Dictionary:
			var item: Dictionary = o
			itens.append([nome_legivel(item.get("itemId"), item.get("nome"), "Item %d" % (i + 1)),
				_emitir_modo.bind(Arena.Modo.CONSUMIVEL, item)])
	if itens.size() == 1:
		var unico: Callable = itens[0][1]
		unico.call()
	elif not itens.is_empty():
		escolher("Usar o quê?", itens)


func _emitir_modo(m: int, extra: Dictionary) -> void:
	modo_pedido.emit(m, extra)


func _ao_escolha(cb: Callable) -> void:
	_painel_escolha.visible = false
	if cb.is_valid():
		cb.call()


## Item 7 (jogo.js confirmar-fim, M-014): a confirmação do fim vive na faixa — «← Voltar · ✓ Sim, encerrar» —, não numa
## janela por cima do campo. Um toque errado não fecha a vez.
func _pedir_encerrar() -> void:
	_painel_config.visible = false
	if not (Estado.e_minha_vez() and Estado.tem_acao("encerrar")):
		return
	_confirmar_fim = true
	dizer("Encerrar a sua vez? Aperte Sim, encerrar — ou Voltar para continuar a jogar.")
	_atualizar()


func _pedir_sair() -> void:
	_painel_config.visible = false
	escolher("Sair da mesa neste aparelho?", [["Sim, sair", Rede.sair]])


func _emitir_acao(acao: Dictionary) -> void:
	fechar_gaveta()
	acao_pedida.emit(acao)


# ---------------------------------------------------------------- gavetas e ficha (como no site)

func _montar_gaveta() -> void:
	_gaveta = HBoxContainer.new()
	_gaveta.name = "Gaveta"
	_gaveta.add_theme_constant_override("separation", 14)
	_gaveta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	$Raiz/Seguro/Camadas.add_child(_gaveta)
	_g_seguranca = Button.new()
	_g_seguranca.name = "SairComSeguranca"
	_g_seguranca.pressed.connect(_ao_seguranca)
	_g_correr = Button.new()
	_g_correr.name = "Correr"
	_g_correr.pressed.connect(_ao_correr)
	_g_transformar = Button.new()
	_g_transformar.name = "Transformacao"
	_g_transformar.pressed.connect(_ao_transformar)
	_g_apagar = Button.new()
	_g_apagar.name = "ApagarFogo"
	_g_apagar.text = "Apagar o fogo"  # o rótulo do site
	_g_apagar.pressed.connect(_emitir_acao.bind({"tipo": "apagar_fogo"}))
	for b in [_g_seguranca, _g_correr, _g_apagar, _g_transformar]:
		_gaveta.add_child(b)
	_gaveta.visible = false


## Itens 1, 3 e 7: as acções dos estados da faixa (jogo.js renderAcoes), no sítio da barra.
func _montar_acoes_estado() -> void:
	_acoes_estado = HBoxContainer.new()
	_acoes_estado.name = "AcoesEstado"
	_acoes_estado.add_theme_constant_override("separation", 14)
	_acoes_estado.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_acoes_estado.alignment = BoxContainer.ALIGNMENT_CENTER
	$Raiz/Seguro/Camadas.add_child(_acoes_estado)
	_e_voltar = _botao_estado("Voltar", "← Voltar", _ao_e_voltar)
	_e_parar = _botao_estado("Parar", "■ Parar", _ao_e_parar)
	_e_sim = _botao_estado("SimEncerrar", "✓ Sim, encerrar", _ao_e_sim)
	_e_confirmar = _botao_estado("Confirmar", "✓ Confirmar", _ao_e_confirmar)
	_acoes_estado.visible = false


func _botao_estado(nome: String, texto: String, cb: Callable) -> Button:
	var b := Button.new()
	b.name = nome
	b.text = texto
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(cb)
	_acoes_estado.add_child(b)
	return b


## O estado da faixa agora (os nomes do protótipo): "" (fora da batalha), "base", "previa", "rolagem", "movendo",
## "confirmar-fim" ou "fim".
func estado_faixa() -> String:
	if not Rede.na_mesa():
		return ""
	if Estado.fase == "fim":
		return "fim"
	if Estado.fase != "combate":
		return ""
	if not _rolagem.is_empty():
		return "rolagem"
	if _em_previa and (arena == null or bool(arena.get("previa_aberta"))):
		return "previa"
	if _andando and (arena == null or bool(arena.get("andando"))):
		return "movendo"
	if _confirmar_fim:
		return "confirmar-fim"
	return "base"


func _atualizar_acoes_estado(ef: String, livre: bool) -> void:
	if _acoes_estado == null:
		return
	_e_voltar.visible = ef == "previa" or ef == "confirmar-fim"
	_e_confirmar.visible = ef == "previa" or ef == "rolagem"
	_e_confirmar.disabled = ef == "previa" and not livre
	_e_parar.visible = ef == "movendo"
	_e_sim.visible = ef == "confirmar-fim"
	_e_sim.disabled = not livre
	var antes := _acoes_estado.visible
	_acoes_estado.visible = ef in ["previa", "rolagem", "movendo", "confirmar-fim"]
	if _acoes_estado.visible != antes or _acoes_estado.visible:
		_ancorar_acoes_estado.call_deferred()


func _ancorar_acoes_estado() -> void:
	if _acoes_estado == null:
		return
	_ancorar(_acoes_estado, Control.PRESET_CENTER_BOTTOM)
	_acoes_estado.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_posicionar_faixa_baixo()


func _ao_e_voltar() -> void:
	var ef := estado_faixa()
	if ef == "previa":
		_em_previa = false
		if arena != null and arena.has_method("voltar_da_previa"):
			arena.voltar_da_previa()
	elif ef == "confirmar-fim":
		_confirmar_fim = false
		dizer("A sua vez continua.")
	_atualizar()


func _ao_e_confirmar() -> void:
	if not _rolagem.is_empty():
		resolver_rolagem()
		return
	if _em_previa and arena != null and arena.has_method("confirmar_previa"):
		_em_previa = false
		arena.confirmar_previa()
		_atualizar()


func _ao_e_parar() -> void:
	if arena != null and arena.has_method("parar_andar"):
		arena.parar_andar()


func _ao_e_sim() -> void:
	_confirmar_fim = false
	_emitir_acao({"tipo": "encerrar"})
	_atualizar()


## Item 1: a arena começou (true) ou acabou (false) de andar. `parou`: foi o «Parar» a meio.
func ao_andar(ativo: bool, parou: bool) -> void:
	_andando = ativo
	var nome := Estado.nome_de(Estado.minha_figura_id)
	if nome == "":
		nome = "Você"
	if ativo:
		dizer("%s está a andar…" % nome)
	else:
		var resta := maxf(0.0, Estado.orcamento_m())
		dizer(("Parou. " if parou else "") + "Resta-lhe andar %s m nesta vez — toque numa casa acesa ou ande pelas setas do teclado, casa a casa." % _metros(resta)
			if resta > 0.0 else ("Parou. " if parou else "") + "Já não pode andar mais nesta vez.")
	_atualizar()


## Item 3: a arena abriu a prévia (a frase é dela: arma, alvo, obstáculos, Vantagem).
func ao_previa(texto: String) -> void:
	_em_previa = true
	dizer(texto)
	_atualizar()


## Item 21: o Confirmar da prévia recusou o alvo (a frase do protótipo); a faixa volta à escolha do alvo.
func recusar_previa(frase: String) -> void:
	_em_previa = false
	dizer(frase)
	_atualizar()


## Item 3: o ataque saiu contra `alvo`; o evento que chegar dele é a rolagem (espera o 2.º Confirmar).
func aguardar_rolagem(alvo: String) -> void:
	_rolagem_alvo = alvo


func _montar_ficha() -> void:
	_b_ficha = Button.new()
	_b_ficha.name = "BotaoFicha"
	_b_ficha.text = "FICHA ▸"
	_b_ficha.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_b_ficha.pressed.connect(_alternar_ficha)
	_coluna.add_child(_b_ficha)
	_painel_ficha = PanelContainer.new()
	_painel_ficha.name = "PainelFicha"
	_painel_ficha.visible = false
	var caixa := VBoxContainer.new()
	caixa.add_theme_constant_override("separation", 10)
	_painel_ficha.add_child(caixa)
	var titulo := Label.new()
	titulo.name = "TituloReacao"
	titulo.text = "REACÇÃO"
	caixa.add_child(titulo)
	_b_defender = Button.new()
	_b_defender.name = "DeclararDefender"
	_b_defender.text = "Declarar Defender"
	_b_defender.pressed.connect(_ao_defender)
	caixa.add_child(_b_defender)
	_texto_defender = Label.new()
	_texto_defender.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	caixa.add_child(_texto_defender)
	_coluna.add_child(_painel_ficha)


## A arena chama isto quando manda uma intenção: a gaveta fecha, como no site.
func fechar_gaveta() -> void:
	_gaveta_de = Arena.Modo.NENHUM
	if _contador != null:
		_contador.fechar()  # §5.1: ela agiu — o painel fecha
	if _gaveta != null:
		_atualizar_gaveta(false)


## A arena gastou a intenção «Sair c/ segurança» na partida.
func consumir_seguranca() -> void:
	sair_com_seguranca = false


func _atualizar_gaveta(livre: bool) -> void:
	var minha := Estado.e_minha_vez()
	if not minha:
		sair_com_seguranca = false
		_a_correr = false
	var no_mover := _gaveta_de == Arena.Modo.MOVER or _modo_atual == Arena.Modo.MOVER
	var no_ataque := _gaveta_de == Arena.Modo.ATAQUE or _modo_atual == Arena.Modo.ATAQUE
	# Sair c/ segurança: só quando o servidor o oferece (há inimigo ao lado) ou já está declarado.
	_g_seguranca.visible = no_mover and (Estado.tem_acao("desvincular") or sair_com_seguranca)
	_g_seguranca.text = "↩ Sair c/ segurança ✓" if sair_com_seguranca else "↩ Sair c/ segurança"
	_g_seguranca.disabled = not livre
	_g_correr.visible = no_mover and (Estado.tem_acao("correr") or _a_correr)
	_g_correr.text = "» A correr ✓" if _a_correr else "» Correr"
	_g_correr.disabled = not livre or _a_correr or not Estado.tem_acao("correr")
	# Ordem 15 (site rfPodeApagarFogo): só quando o servidor o oferece (a arder, fora do fogo, sem chuva).
	_g_apagar.visible = no_mover and Estado.tem_acao("apagar_fogo")
	_g_apagar.disabled = not livre
	var custo := _custo_transformacao()
	_g_transformar.visible = no_ataque and Estado.tem_acao("transformar")
	_g_transformar.text = "✦ Transformação · %d PA" % custo if custo >= 0 else "✦ Transformação"
	_g_transformar.disabled = not livre
	_gaveta.visible = minha and (_g_seguranca.visible or _g_correr.visible or _g_apagar.visible or _g_transformar.visible)


func _atualizar_ficha(livre: bool) -> void:
	_b_ficha.visible = Rede.na_mesa() and Estado.fase == "combate"
	if not _b_ficha.visible:
		_painel_ficha.visible = false
	var pode := Estado.tem_acao("defender")
	_b_defender.visible = pode
	_b_defender.disabled = not livre or not Estado.e_minha_vez()
	# As frases do site (seccaoReacaoDefender), sem números: o valor da Defesa é do Mestre (config da sala).
	_texto_defender.text = ("Declara-se na vez dela, ANTES de a atacarem. Vale para o próximo ataque que a atinja e gasta-se com ele."
		if pode else "DEFENDER — não está disponível agora (já declarada ou já usada nesta ronda). A Reacção renova na próxima vez dela.")


func _custo_transformacao() -> int:
	var ficha = Estado.propria.get("ficha")
	if ficha is Dictionary and ficha.get("transformacao") is Dictionary:
		var c = ficha["transformacao"].get("custo")
		if c is float or c is int:
			return int(c)
	return -1


func _ao_seguranca() -> void:
	# Como no site: é uma declaração do modo Mover; liga e desliga sem gastar nada até ela partir.
	sair_com_seguranca = not sair_com_seguranca
	_mostrar_aviso("Ao sair de junto de um inimigo, você se afasta com segurança — isso protege você de todos os inimigos ao lado (gasta a acção principal ao sair)."
		if sair_com_seguranca else "Sair com segurança desligado — ao se afastar de um inimigo, você fica exposta ao golpe de oportunidade dele.")
	_atualizar()


func _ao_correr() -> void:
	if not Estado.tem_acao("correr"):
		return
	_correr_pedido = true
	acao_pedida.emit({"tipo": "correr"})


func _ao_transformar() -> void:
	var custo := _custo_transformacao()
	var livre = Estado.propria.get("paLivre")
	var texto := "Transformação"
	if custo >= 0 and (livre is float or livre is int):
		texto = "Transformação · custa %d PA dos %d livres — você ficaria com %d de alma livre." % [custo, int(livre), int(livre) - custo]
	escolher(texto, [["Confirmar", _emitir_acao.bind({"tipo": "transformar"})]])


func _ao_defender() -> void:
	_painel_ficha.visible = false
	_emitir_acao({"tipo": "defender"})


func _alternar_ficha() -> void:
	_painel_config.visible = false
	_painel_ficha.visible = not _painel_ficha.visible
	_ancorar.call_deferred(_coluna, Control.PRESET_TOP_LEFT)
	_atualizar()


func _ao_opcoes_novas() -> void:
	if _avisar_corrida and Estado.e_minha_vez():
		_avisar_corrida = false
		# A frase do site (jogo.js, acao 'correr'), em «tu»; e continua no modo Mover, como no site.
		_mostrar_aviso("Você corre — pode andar até %s m nesta vez (gastou a acção principal)." % _metros(maxf(0.0, Estado.orcamento_m())))
		modo_pedido.emit(Arena.Modo.MOVER, {})


func _alternar_config() -> void:
	_painel_config.visible = not _painel_config.visible
	_ancorar.call_deferred(_coluna, Control.PRESET_TOP_LEFT)


func _fechar_config() -> void:
	_painel_config.visible = false


func _ao_perfil(i: int) -> void:
	_mudar_pref("perfil", PERFIS[i])


func _ao_camera(i: int) -> void:
	_mudar_pref("camera", CAMERAS[i])


func _ao_repor_zoom() -> void:
	preferencia_mudou.emit("zoom_padrao", true)


func _ao_chk_vermelha(v: bool) -> void:
	_mudar_pref("tela_vermelha", v)


func _ao_chk_pulso(v: bool) -> void:
	_mudar_pref("pulso", v)


func _ao_chk_contador(v: bool) -> void:
	_mudar_pref("contador_vd", v)
	_atualizar_contador()


## Desligado também limpa os números que ainda sobem (o interruptor vale já, não só no golpe seguinte).
func _ao_chk_numeros(v: bool) -> void:
	_mudar_pref("numeros_dano", v)
	if not v:
		for c in _numeros.get_children():
			c.queue_free()


## A arena ouve a mudança (preferencia_mudou «ajuda_grid») e refaz os destaques, o cursor e os marcadores de alvo.
func _ao_chk_ajuda_grid(v: bool) -> void:
	_mudar_pref("ajuda_grid", v)


func _mudar_pref(chave: String, valor) -> void:
	pref[chave] = valor
	_guardar_preferencias()
	preferencia_mudou.emit(chave, valor)


func _ao_dano(alvo_id: String, valor, tipo_dano: String, em_mim: bool) -> void:
	if not _rolagem.is_empty() and not em_mim:
		(_rolagem["danos"] as Array).append([alvo_id, valor, tipo_dano, em_mim])  # item 3: saem no 2.º Confirmar
		return
	if not bool(pref.get("numeros_dano", true)):
		return  # Ordem DEFINIÇÕES-INTERRUPTORES: Desligado = nenhum número flutuante neste aparelho
	var p = null
	if arena != null:
		p = arena.posicao_tela(alvo_id)
	if p == null:
		p = _numeros.size * Vector2(0.5, 0.4)
	# Plano 2, F3 item 1: o número nasce acima do nome da figura (antes nascia em cima dele e o nome lia-se através).
	p = Vector2(p) - Vector2(0.0, float(_fonte) * 2.4)
	var rotulo := Label.new()
	rotulo.text = _texto_numero(valor)
	rotulo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ls := LabelSettings.new()
	ls.font_size = tamanho_numero_dano(_fonte, _escala)  # V1.2: 28–36 px reais
	ls.font = _fonte_dano()  # F3-LEGIBILIDADE: a mesma letra, com o traço engrossado
	ls.font_color = _cor_dano(tipo_dano)
	ls.outline_size = maxi(6, int(_fonte * 0.6))  # F3-LEGIBILIDADE: o contorno era maxi(4, _fonte × 0,35)
	ls.outline_color = Apresentacao.COR_CONTORNO_DANO_EM_MIM if em_mim else Apresentacao.COR_CONTORNO_DANO
	rotulo.label_settings = ls
	_numeros.add_child(rotulo)
	rotulo.reset_size()
	var desvio := Vector2(randf_range(-0.8, 0.8) * _fonte, float(_numeros.get_child_count() % 3) * -_fonte)
	# F3 item 1: as partes do MESMO golpe (o Estado emite-as no mesmo quadro) alinham-se lado a lado.
	var quadro := Engine.get_process_frames()
	if quadro == _dano_quadro and alvo_id == _dano_alvo:
		desvio = Vector2(_dano_x, 0.0)
	else:
		_dano_quadro = quadro
		_dano_alvo = alvo_id
		_dano_x = 0.0
		desvio = Vector2.ZERO
	_dano_x += rotulo.size.x + float(_fonte) * 0.2  # F3-LEGIBILIDADE: a folga era _fonte × 0,6 (as partes liam-se separadas)
	rotulo.position = Vector2(p) - rotulo.size * 0.5 + desvio
	var tw := rotulo.create_tween()
	tw.set_parallel(true)
	tw.tween_property(rotulo, "position:y", rotulo.position.y - _fonte * 4.0, 1.3) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(rotulo, "modulate:a", 0.0, 0.6).set_delay(0.8)
	tw.chain().tween_callback(rotulo.queue_free)


## F3-LEGIBILIDADE: a letra do número de dano — a do tema (a de sempre), com o traço engrossado (Apresentacao.NEGRITO_DANO).
## Uma só por HUD (todos os números partilham-na).
func _fonte_dano() -> Font:
	if _fonte_numero == null:
		_fonte_numero = FontVariation.new()
		_fonte_numero.base_font = _numeros.get_theme_default_font()
		_fonte_numero.variation_embolden = Apresentacao.NEGRITO_DANO
	return _fonte_numero


## V1.2 (Plano 2, F5 §4): o tamanho da letra do número de dano (em unidades do HUD; 1 unidade = `escala` px reais)
## para ele medir de 28 a 36 px REAIS: o desejado (1,9 × a letra) preso ao ALVO (31–34 px, o meio da gama), arredondado
## para dentro dele. VC7 item 2: medido na janela, o desenho perde 1–2 px face à conta (ver apresentacao.gd); com as
## bordas (28/36) como alvo, a 1280×720 o «7» lia-se como 26 px.
static func tamanho_numero_dano(fonte: int, escala: float) -> int:
	var e := escala if escala > 0.0 else 1.0
	var real := clampf(float(fonte) * 1.9 * e, Apresentacao.NUMERO_DANO_ALVO_MIN_PX, Apresentacao.NUMERO_DANO_ALVO_MAX_PX)
	var minimo := ceili(Apresentacao.NUMERO_DANO_ALVO_MIN_PX / e)
	var maximo := maxi(minimo, floori(Apresentacao.NUMERO_DANO_ALVO_MAX_PX / e))
	return clampi(roundi(real / e), minimo, maximo)


## O ataque DELA: o servidor manda o resultado e (v0.2.1) o total; ela vê como no jogo do site.
## Plano 2, F3 item 2: com a `formula` do motor, a frase traz a expressão, as faces, os modificadores e o total
## (hud/formula_dado.gd; nenhuma conta aqui). Sem ela (servidor antigo), fica «Total N.» como antes.
func _ao_ataque(dados: Dictionary) -> void:
	if Estado.minha_figura_id == "" or dados.get("atacanteId") != Estado.minha_figura_id:
		return
	var frase: String = FRASES_ATAQUE.get(str(dados.get("resultado")), "")
	if frase == "":
		return
	var formula := FormulaDado.texto(dados.get("formula"))
	var completa := "%s %s" % [frase, formula] if formula != "" else frase
	if formula == "":
		var total = dados.get("total")
		if total is int or total is float:
			completa += " Total %s." % _texto_numero(total)
	# Item 3: o ataque que ela confirmou na prévia chega como ROLAGEM — os dados à vista, o resultado ainda não; o
	# Confirmar seguinte resolve-o no ecrã dela (o servidor já o resolveu; o que espera é só a apresentação).
	if _rolagem_alvo != "" and str(dados.get("alvoId", "")) == _rolagem_alvo and not bool(dados.get("ataqueDeOportunidade", false)):
		_rolagem_alvo = ""
		_rolagem = {"frase": completa, "danos": []}
		var dados_txt := formula if formula != "" else ("Total %s." % _texto_numero(dados.get("total")) if dados.get("total") != null else "")
		_mostrar_aviso("A rolagem saiu: %s — aperte Confirmar para resolver o golpe." % dados_txt.trim_suffix(".") if dados_txt != "" 			else "A rolagem saiu — aperte Confirmar para resolver o golpe.")
		_atualizar()
		return
	_mostrar_aviso(completa, SEGUNDOS_FORMULA)


## Item 3: o 2.º Confirmar — o golpe resolve-se no ecrã dela: a frase do resultado (com a fórmula inteira) e os números.
func resolver_rolagem() -> void:
	if _rolagem.is_empty():
		return
	var r := _rolagem
	_rolagem = {}
	_mostrar_aviso(str(r.get("frase", "")), SEGUNDOS_FORMULA)
	for d in r.get("danos", []):
		_ao_dano(d[0], d[1], d[2], d[3])
	_atualizar()


## Desgraça, relógio de morte e fim: a frase do site, um pouco mais tempo no ecrã.
func _ao_frase_batalha(texto: String) -> void:
	_mostrar_aviso(texto, SEGUNDOS_FRASE_BATALHA)


func _texto_numero(v) -> String:
	if v is float and v == floorf(v):
		return str(int(v))
	if v is int or v is float or v is String:
		return str(v)
	return ""


func _cor_dano(tipo: String) -> Color:
	var t := tipo.to_lower()
	for de_para in [["á", "a"], ["â", "a"], ["ã", "a"], ["é", "e"], ["ê", "e"], ["í", "i"],
			["ó", "o"], ["ô", "o"], ["õ", "o"], ["ú", "u"], ["ç", "c"]]:
		t = t.replace(de_para[0], de_para[1])
	return CORES_DANO.get(t, Apresentacao.COR_DANO_SEM_TIPO)


func _ao_recibo(_intent_id: String, estado: String, msg: Dictionary) -> void:
	if _correr_pedido:
		_correr_pedido = false
		if estado == "APLICADA":
			# Como no site: corre e continua no modo Mover, com o novo orçamento.
			_a_correr = true
			_gaveta_de = Arena.Modo.MOVER
			_avisar_corrida = true  # a frase sai quando chegarem as opções novas (com o novo orçamento)
	# RECUSADA por RECEIPT_QUERY ou por "voltar" do Mestre vem sem `texto` (sala.js tratarConsulta).
	if msg.get("revertidaEm") != null:
		_mostrar_aviso("A jogada foi desfeita pelo Mestre.")
	elif estado == "RECUSADA":
		_mostrar_aviso("A ação não foi feita. Escolha outra vez.")
	_atualizar()


func _ao_recusa(_intent_id: String, _motivo: String, texto: String) -> void:
	# Ordem 33 (V34): a recusa do Correr chega aqui (ROOM_REJECT), não ao `_ao_recibo`. Sem isto o pedido ficava
	# pendurado e o recibo da acção seguinte marcava «A correr ✓» e dizia «Você corre…». Só há uma intenção em voo
	# de cada vez (o botão só liga sem nenhuma), por isso a recusa que chega é a dele.
	_correr_pedido = false
	_rolagem_alvo = ""  # item 3: o ataque não saiu — não há rolagem a esperar
	# O servidor manda uma frase simples, sem números do Mestre (sala.js TEXTOS_RECUSA).
	_mostrar_aviso(texto if texto != "" else "Não deu certo. Escolha outra vez.")
	_atualizar()


func _ao_erro(codigo: String, _texto: String) -> void:
	if codigo == "versao":
		_mostrar_aviso("Há uma versão nova do jogo. Atualize a página.", 3600.0)
	# Outros erros não aparecem: nada técnico na tela da jogadora.


## Ordem 60: o Aviso do HUD, para a arena (a recusa do pé: arena.gd `_sincronizar_figuras`).
func mostrar_aviso(texto: String, segundos: float = 3.5) -> void:
	_mostrar_aviso(texto, segundos)


## Item 9 (jogo.js `say`, #mensagem): a linha de mensagem é PERMANENTE — a frase fica até à frase seguinte do jogo. O
## tempo que se pede (`segundos`) já não a apaga; fica em `_aviso_restante` só como registo da intenção de quem a disse.
func _mostrar_aviso(texto: String, segundos: float = 3.5) -> void:
	_aviso.text = texto
	_aviso.visible = true
	_aviso_restante = maxf(segundos, 3600.0)


## A frase do jogo na linha de mensagem (a arena usa-a para as frases do Mover e do Ataque).
func dizer(texto: String) -> void:
	_mostrar_aviso(texto)


# ---------------------------------------------------------------- preferências

func _carregar_preferencias() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(ARQ_PREF) != OK:
		if OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios"):
			pref["perfil"] = "baixo"
		return
	for k in pref.keys():
		pref[k] = cfg.get_value("pref", k, pref[k])


func _guardar_preferencias() -> void:
	var cfg := ConfigFile.new()
	for k in pref:
		cfg.set_value("pref", k, pref[k])
	cfg.save(ARQ_PREF)


# ---------------------------------------------------------------- Ordem CAIXA-HUD-JOGADORA: a caixa da ordem de turnos

func _montar_caixa() -> void:
	_retratos = Retratos.new()
	_retratos.name = "Retratos"
	add_child(_retratos)
	_caixa = CaixaOrdem.new()
	_caixa.com_botao = false  # a escolha é do Mestre: a jogadora só vê
	_caixa.visible = false
	$Raiz/Seguro/Camadas.add_child(_caixa)
	_caixa.vista_mudou.connect(func(_e: bool): _posicionar_caixa())  # Ordem CAIXA-EXPANDE: cresce encostada à direita
	_retratos.mudou.connect(func(_id: String): _pedir_desenho_caixa())


## O snapshot trouxe a caixa (ou não): a escolha do Mestre e a ordem dinâmica da Party passam a ser as do servidor.
## Sem o campo (sala de espera, servidor de antes desta ordem), a caixa não aparece — o ecrã fica como antes.
func _carregar_caixa() -> void:
	var c: Dictionary = Estado.caixa
	if c.get("ligada") is bool:
		caixa_ligada = c["ligada"]
		ordem_turnos.definir_modo(str(c.get("ordemPor", "")))
		if not ordem_turnos.carregar_do_servidor(c.get("ordemDinamica")):
			ordem_turnos.limpar_dinamica()
	else:
		caixa_ligada = false
		ordem_turnos.limpar_dinamica()
	_pedir_desenho_caixa()


## Ordem CAIXA-JANELA: a janela lobby→arena. O snapshot do lobby já está no Estado e a caixa leu-o; os eventos de
## depois dele (a batalha andou enquanto a arena abria) repetem-se no modelo da ordem, como se o sinal já estivesse ligado.
func _repetir_eventos_antes_do_hud() -> void:
	for e in Estado.eventos_desde_snapshot:
		if e is Dictionary:
			ordem_turnos.registar_evento(e)
	_pedir_desenho_caixa()


## A arena sincroniza as figuras no mesmo sinal: o desenho espera pelo fim do quadro (os retratos são cópias delas).
func _pedir_desenho_caixa() -> void:
	if _caixa_pendente:
		return
	_caixa_pendente = true
	_desenhar_caixa.call_deferred()


func _desenhar_caixa() -> void:
	_caixa_pendente = false
	if _caixa == null:
		return
	var mostrar := caixa_ligada and Rede.na_mesa() and Estado.fase == "combate"  # em pausa a fase continua «combate»
	if mostrar != _caixa.visible:
		_caixa.visible = mostrar
		_posicionar_caixa()
	if not mostrar:
		return
	var nomes := {}
	for id in Estado.figuras:
		nomes[id] = Estado.nome_de(str(id))
	var ordem := ordem_turnos.ordem_visivel(Estado.iniciativa, Estado.figuras)
	var retratos := {}
	for id in ordem:
		var f: Dictionary = Estado.figuras[id]
		var modelo: Node3D = arena.modelo_da_figura(id) if arena != null and arena.has_method("modelo_da_figura") else null
		_retratos.pedir(id, "%s|%s" % [f.get("visivel"), id == Estado.minha_figura_id], modelo)
		if _retratos.tem(id):
			retratos[id] = _retratos.textura(id)
	_retratos.esquecer_ausentes(Estado.figuras)
	_caixa.mostrar(ordem, ordem_turnos.na_vez(Estado.vez_id), nomes, retratos, ordem_turnos.modo)
	_posicionar_caixa()


## A caixa fica no canto de cima, à direita (à esquerda estão a ⚙ e a ficha; em baixo, a barra). A faixa e o aviso de
## cima encolhem para continuarem sem passar por baixo da caixa.
## Ordem CAIXA-JANELA (B3): (1) a caixa não come a largura que a faixa precisa ao lado da ⚙ — a fila parte em linhas.
## Ordem CAIXA-EXPANDE (F4, a recentragem): (2) a faixa fica O MAIS PERTO DO CENTRO DO ECRÃ que o espaço livre entre a ⚙
## e a caixa deixa (faixa_recentrada), sem encolher a caixa — centrada se cabe, senão encostada ao lado mais perto do
## centro (já não «centrada entre a ⚙ e a caixa»). A faixa arruma-se pela caixa COMPACTA: com a vista expandida aberta
## (o rato por cima, ou um toque) a caixa cresce para a esquerda e para baixo, por cima, e nada mais se mexe; a
## expandida não desce abaixo do topo da barra (se a ordem não couber, a lista rola por dentro).
func _posicionar_caixa() -> void:
	if _caixa == null:
		return
	var esq := float(_fonte) * 3.5  # não passa por cima da ⚙
	var dir := esq
	var area: Vector2 = ($Raiz/Seguro/Camadas as Control).size
	if _caixa.visible:
		var folga := float(_fonte) * 0.5
		var precisa_caixa := largura_faixa_precisa()
		_caixa.limitar_largura(maxf(1.0, area.x - esq - precisa_caixa - folga))
		var baixo := area.y
		if _barra.visible:
			baixo = _barra.position.y
		_caixa.limitar_altura(maxf(1.0, baixo - folga))
		_caixa.size = _caixa.get_combined_minimum_size()
		_caixa.position = Vector2(maxf(0.0, area.x - _caixa.size.x), 0.0)
		dir = maxf(esq, _caixa.tamanho_compacto().x + folga)
	var m := faixa_recentrada(area.x, esq, dir, largura_faixa_precisa())
	for c in [_faixa, _aviso]:
		(c as Control).offset_left = m.x
		(c as Control).offset_right = -m.y


## Ordem CAIXA-EXPANDE (F4): as margens (esquerda, direita) da faixa numa largura `largura`, com o espaço livre entre
## `esq` (a ⚙) e `largura − dir` (a caixa): a faixa o mais perto do centro que esse espaço deixa, sem encolher a caixa.
## Se a faixa larga centrada no ecrã cabe (com a largura `precisa` ou mais), as margens são iguais (desvio 0). Se não,
## a faixa tem a largura `precisa` e fica o mais perto do centro possível dentro do espaço livre (encostada ao lado
## da caixa ou da ⚙ que estiver mais perto do centro). Se nem `precisa` cabe, ocupa o espaço livre todo.
static func faixa_recentrada(largura: float, esq: float, dir: float, precisa: float) -> Vector2:
	var centro := largura * 0.5
	var a := esq
	var b := largura - dir
	var meia := minf(centro - a, b - centro)
	if meia >= 0.0 and 2.0 * meia >= precisa:
		return Vector2(centro - meia, largura - (centro + meia))
	var w := clampf(precisa, 0.0, maxf(0.0, b - a))
	var x := clampf(centro - w * 0.5, a, b - w)
	return Vector2(x, largura - (x + w))


## Ordem CAIXA-JANELA (B3): a largura que a faixa precisa para a frase mais comprida que mostra (a da pausa, ou a de
## agora se for maior), numa linha, com a letra de agora.
func largura_faixa_precisa() -> float:
	var fonte: Font = _faixa.get_theme_font("font")
	var tam := _faixa.get_theme_font_size("font_size")
	var w := 0.0
	for t in [FAIXA_MAIS_LONGA, _faixa.text]:
		w = maxf(w, fonte.get_string_size(str(t), HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x)
	return ceilf(w) + 2.0 * float(_faixa.get_theme_constant("outline_size"))


## Para os testes e as provas: o que a caixa mostra agora.
func caixa_mostrada() -> Dictionary:
	return {
		"visivel": _caixa != null and _caixa.visible,
		"ids": _caixa.ids_mostrados.duplicate() if _caixa != null else [],
		"vez": _caixa.vez_mostrada if _caixa != null else "",
		"modo": ordem_turnos.modo,
		"rect": _caixa.get_global_rect() if _caixa != null else Rect2(),
		# Ordem CAIXA-EXPANDE: as caixinhas pequenas (os próximos), a vista aberta e a ordem completa dela.
		"fila": _caixa.ids_fila.duplicate() if _caixa != null else [],
		"expandida": _caixa != null and _caixa.expandida(),
		"ordem_expandida": _caixa.ids_expandida.duplicate() if _caixa != null else [],
	}


# ---------------------------------------------------------------- Plano 2, F3: o contador de Vantagem/Desvantagem

## DESENHO-CONTADOR-VD-v2 §2: a caixa mora no canto de baixo à esquerda, o canto DELA (a plaquinha da Vida e da Alma vai
## para ali quando a D-AUD-09 fechar; a colocação exacta é do Mestre). É irmã da ficha, nunca dentro dela.
func _montar_contador() -> void:
	_contador = ContadorVD.new()
	_contador.visible = false
	var camadas := $Raiz/Seguro/Camadas
	camadas.add_child(_contador)
	# Camadas (§2, EM-VD-13): a caixa por baixo da coluna da ⚙/ficha e da barra; o painel dela vai por cima (z_index).
	camadas.move_child(_contador, _coluna.get_index())
	_contador.minimum_size_changed.connect(func(): _posicionar_contador.call_deferred())


## A caixa nasce e morre com a batalha dela (§2); o interruptor da ⚙ esconde-a e ao painel (§8). O que mostra: a caixa
## em declaração (alvo marcado) se a houver, senão a de repouso da `propria` — sempre a que o servidor mandou.
func _atualizar_contador() -> void:
	if _contador == null:
		return
	var mostrar := bool(pref["contador_vd"]) and Rede.na_mesa() and Estado.fase == "combate" \
		and Estado.minha_figura_id != "" and not Estado.propria.is_empty()
	if not Estado.e_minha_vez():
		_vd_declarado = {}
		_vd_alvo = ""
	if mostrar != _contador.visible:
		_contador.visible = mostrar
		_posicionar_contador.call_deferred()
	if not mostrar:
		return
	if not _vd_declarado.is_empty():
		_contador.mostrar(_vd_declarado, "declaracao")
	else:
		var vd = Estado.propria.get("vd")
		_contador.mostrar(vd if vd is Dictionary else {}, "repouso")
	_posicionar_contador.call_deferred()  # a barra pode ter aparecido/desaparecido


## A arena marca um alvo (o rato/cursor por cima de um alvo do Ataque, ou a escolha «Com o quê?» aberta): a caixa passa a
## DECLARAÇÃO com a `vd` dessa opção (do servidor). `{}` volta ao repouso. Nunca há caixa de outra figura (§3).
func declarar_vd(alvo_id: String, vd: Dictionary) -> void:
	if alvo_id == _vd_alvo and vd == _vd_declarado:
		return
	_vd_alvo = alvo_id
	_vd_declarado = vd.duplicate(true) if alvo_id != "" else {}
	_atualizar_contador()


func _posicionar_contador() -> void:
	if _contador == null or not _contador.visible:
		return
	var area: Vector2 = ($Raiz/Seguro/Camadas as Control).size
	_contador.reset_size()
	var tam := _contador.get_combined_minimum_size()
	_contador.size = tam
	var pos := Vector2(0.0, area.y - tam.y)
	# Se a barra (ou a gaveta) chega ao canto em ecrãs estreitos, a caixa sobe para cima dela (nunca por baixo).
	var r := Rect2(pos, tam)
	for c in [_barra, _gaveta]:
		var ctl := c as Control
		if ctl != null and ctl.visible and r.intersects(Rect2(ctl.position, ctl.size)):
			pos.y = minf(pos.y, ctl.position.y - tam.y - float(_fonte) * 0.5)
	_contador.position = pos


## Para os testes e as provas: o que a caixa mostra agora.
func contador_mostrado() -> Dictionary:
	if _contador == null:
		return {}
	return {
		"visivel": _contador.visible,
		"estado": _contador.estado_mostrado(),
		"numero": _contador.numero_mostrado(),
		"modo": _contador.modo,
		"cor": _contador.cor_do_estado(),
		"painel": _contador.painel_aberto(),
		"linhas_painel": _contador.linhas_painel(),
		"rect": _contador.get_global_rect(),
		"rect_painel": _contador.rect_painel(),
	}


## Para os testes e as provas: a caixa em si (abrir o painel como o rato faria).
func contador() -> ContadorVD:
	return _contador


## Plano 2, F3 item 2: a placa da frase do Aviso só do tamanho do texto (não uma faixa de lado a lado).
func _ajustar_placa_aviso() -> void:
	if _placa_aviso == null:
		return
	_placa_aviso.visible = _aviso.visible and _aviso.text != ""
	if not _placa_aviso.visible:
		return
	var fonte: Font = _aviso.get_theme_font("font")
	var tam := _aviso.get_theme_font_size("font_size")
	var w := minf(fonte.get_string_size(_aviso.text, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x, _aviso.size.x) + float(_fonte) * 1.2
	var h := _aviso.get_combined_minimum_size().y + float(_fonte) * 0.3
	_placa_aviso.size = Vector2(w, h)
	_placa_aviso.position = Vector2(_aviso.position.x + (_aviso.size.x - w) * 0.5, _aviso.position.y - float(_fonte) * 0.15)
