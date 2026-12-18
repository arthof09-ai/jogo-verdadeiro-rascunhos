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
## HUD-MESA-PROTÓTIPO (item 16): a jogadora tem as câmaras do protótipo — Fixa e 360° (a livre é só do Mestre; o
## Panorama saiu da ⚙ dela). Uma preferência antiga «panorama» abre na Fixa.
const CAMERAS := ["fixa", "360"]
const NOMES_CAMERAS := ["▦ Fixa", "⟳ 360°"]
## Item 10: a tabela de Controles (jogo.js cfgTabelaTeclas), só com as teclas que este jogo tem (sem Inventário).
const TECLAS := [
	["A", "Atacar", "Atacar: escolha o alvo no mapa."],
	["M", "Mover", "Mover: depois ande com as setas, casa a casa."],
	["C", "Consumível", "Consumível: escolha o item para usar."],
	["Espaço", "Encerrar vez", "Encerra a sua vez e passa ao próximo. Só na sua vez."],
	["F", "Ficha", "Ficha: abre a ficha da sua personagem."],
	["O", "Configurações", "Configurações: abre e fecha este painel."],
	["V", "Câmera", "Vista: troca a câmera — Fixa, 360°."],
	["+ / −", "Zoom", "Zoom: aproxima e afasta a câmera."],
	["↑ ↓ ← →", "Andar", "Setas: andam casa a casa, só dentro do Mover, na sua vez, com nada aberto por cima."],
	["Q / E", "Olhar à volta", "Olhar: Q roda a câmera para a esquerda, E para a direita. Pode olhar a qualquer momento, mesmo fora da sua vez. Olhar não vira a personagem."],
	["Esc", "Fechar/cancelar", "Fecha o que está aberto e cancela o modo activo."],
]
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
	"numeros_dano": true, "ajuda_grid": true,
	# HUD-MESA-PROTÓTIPO (bloco C): Dinâmica (nasce Ligada, como no protótipo), Mostrar FPS, a caixa da ordem neste
	# ecrã, e o som.
	"dinamica": true, "mostrar_fps": false, "caixa_ordem": true,
	"vol_geral": 1.0, "vol_musica": 0.8, "vol_efeitos": 0.9, "mudo": false}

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
## F4: onde o consumível está guardado (ficha `local`).
const LOCAL_CONSUMIVEL := {"mochila": "mochila", "anel-dimensao": "anel de dimensão"}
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
var _chk_dinamica: CheckButton
var _chk_fps: CheckButton
var _chk_caixa: CheckButton
var _chk_mudo: CheckButton
var _sl_geral: HSlider
var _sl_musica: HSlider
var _sl_efeitos: HSlider
var _abas_config: TabContainer
var _zoom_valor: Label
var _b_zoom_menos: Button
var _b_zoom_mais: Button
var _escala_valor: Label
var _rotulo_fps: Label
var _b_cheia: Button
## Item 13: o perfil que o «Automática» está a aplicar agora, e a medida de FPS que o faz descer.
var _auto_perfil := ""
var _auto_tempo := 0.0
var _auto_quadros := 0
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
var _e_recomecar: Button
## Item 3: o ataque dela que saiu do Confirmar da prévia, à espera do evento (o alvo), e a rolagem que chegou, à espera do
## 2.º Confirmar: {frase, formula, danos: [[alvo, valor, tipo, em_mim], ...]}.
var _rolagem_alvo := ""
var _rolagem: Dictionary = {}
## Bloco B (itens 8, 9 e 23): a faixa de baixo do protótipo (#faixa) — o fundo de lado a lado, o indicador da vez à
## esquerda («VEZ DE · nome a dourado · R n»; «FIM» no fim), a linha de mensagem ao meio (o `_aviso`) e as acções à
## direita (a barra, ou as acções do estado). O chip da ficha (#fichachip) por cima da faixa, no canto de baixo à
## esquerda: o nome dela, «FICHA ▸» e as barras de VIDA e de ALMA — SÓ os valores dela (Estado.propria).
var _faixa_fundo: Panel
var _vez: HBoxContainer
var _vez_rotulo: Label
var _vez_nome: Label
var _vez_rodada: Label
var _chip_nome: Label
var _chip_alma: Label
var _chip_vida: Label
var _chip_vida_barra: Control
var _chip_caixa: VBoxContainer
var _chip_alma_barra: Control
var _status_dito := ""
var _modo_dito: int = 0
var _frase_batalha_ms := -100000
## Item 22: os totais do dano (a soma das parcelas DELE golpe), numa camada própria por cima das parcelas.
var _totais: Control
var _dano_soma := 0.0
var _dano_partes := 0
var _dano_total_pendente := false
var _dano_total_alvo := ""
var _dano_total_pos := Vector2.ZERO
var _dano_total_em_mim := false
var _dano_primeira_largura := 0.0
var _dano_degrau := 0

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
	_montar_faixa_baixo()
	_montar_ficha()
	_montar_caixa()
	_montar_contador()
	_montar_tela_vermelha()
	get_viewport().size_changed.connect(_ao_redimensionar)
	_ao_redimensionar()

	_botao_config.pressed.connect(_alternar_config)
	_botao_config.draw.connect(_desenhar_engrenagem)
	_montar_tela_cheia()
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
	if _painel_config.visible:
		_atualizar_leituras_config()
	_medir_automatica(delta)
	_atualizar_tela_vermelha()
	if _aviso_restante > 0.0:
		_aviso_restante -= delta  # item 9: a linha não se apaga por tempo
	_ajustar_placa_aviso()


# ---------------------------------------------------------------- API usada pela arena

func aplicar_preferencias_iniciais() -> void:
	for k in pref:
		preferencia_mudou.emit(k, _perfil_a_aplicar() if k == "perfil" else pref[k])


func ao_modo_mudou(m: int) -> void:
	_modo_atual = m
	if arena != null and not bool(arena.get("previa_aberta")):
		_em_previa = false  # a arena fechou a prévia (o modo mudou, ou o alvo saiu das opções)
	_b_ataque.set_pressed_no_signal(m == Arena.Modo.ATAQUE)
	_b_mover.set_pressed_no_signal(m == Arena.Modo.MOVER)
	_b_consumivel.set_pressed_no_signal(m == Arena.Modo.CONSUMIVEL)
	_faixa.text = _texto_faixa()
	# Item 9: as frases do protótipo ao entrar no modo (jogo.js :4449 e a escolha do alvo).
	if m != _modo_dito:
		_modo_dito = m
		var andar_agora: bool = arena != null and bool(arena.get("andando"))
		if m == Arena.Modo.MOVER and not andar_agora:
			dizer("A mover %s · restam %s m — toque numa casa acesa ou ande pelas setas do teclado, casa a casa." % [
				Estado.nome_de(Estado.minha_figura_id) if Estado.nome_de(Estado.minha_figura_id) != "" else "você",
				_metros(maxf(0.0, Estado.orcamento_m()))])
		elif m == Arena.Modo.ATAQUE and not _em_previa:
			dizer("Escolha o alvo: toque no inimigo que você quer atacar.")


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
	# Bloco B: a faixa de cima já não se desenha — o estado e as frases vivem na faixa de baixo, como no protótipo. O nó
	# fica (a caixa da ordem continua a arrumar-se pela largura que ele guardava).
	_faixa.visible = false
	_aviso.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_aviso.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_aviso.max_lines_visible = 3
	_aviso.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_aviso.clip_text = true
	_aviso.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_aviso.remove_theme_constant_override("outline_size")
	_aviso.add_theme_color_override("font_color", Apresentacao.COR_PERGAMINHO_FRACO)
	_botao_config.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	# Os painéis que se abrem (⚙, ficha, escolha) ficam por cima do chip, da caixa V/D e da faixa.
	for painel in [_painel_config, _painel_escolha]:
		(painel as Control).z_index = 5
	_coluna.add_theme_constant_override("separation", 10)
	_barra.add_theme_constant_override("separation", 14)


## HUD-MESA-PROTÓTIPO, bloco C (itens 4, 5, 10, 12 e 13): a ⚙ do protótipo (jogo.js «CONFIGURAÇÕES EM ABAS», :13422) —
## uma fileira de abas só com os nomes (Jogo · Gráficos · Som · Controles), a explicação no topo de cada aba, o conteúdo a
## rolar por dentro, «Mostrar FPS» no fundo e «Fechar». As preferências são deste aparelho (user://preferencias.cfg);
## nada vai ao servidor.
func _montar_config() -> void:
	var caixa := VBoxContainer.new()
	caixa.add_theme_constant_override("separation", 10)
	_painel_config.add_child(caixa)
	var titulo := Label.new()
	titulo.text = "Configurações"
	titulo.add_theme_color_override("font_color", Apresentacao.COR_OURO_CLARO)
	caixa.add_child(titulo)
	_abas_config = TabContainer.new()
	_abas_config.name = "Abas"
	_abas_config.clip_tabs = false
	caixa.add_child(_abas_config)

	# ---- Jogo: a vista da batalha (câmara, Dinâmica, zoom, ajuda do grid, escala) e sair da mesa.
	var jogo := _aba_config("Jogo", "Câmera, zoom e ajuda do grid")
	_op_camera = OptionButton.new()
	_op_camera.name = "Camera"
	for i in NOMES_CAMERAS.size():
		_op_camera.add_item(NOMES_CAMERAS[i], i)
	_op_camera.select(maxi(0, CAMERAS.find(pref["camera"])))
	_op_camera.item_selected.connect(_ao_camera)
	jogo.add_child(_linha("Câmera", _op_camera))
	_chk_dinamica = CheckButton.new()
	_chk_dinamica.name = "Dinamica"
	_chk_dinamica.text = "Dinâmica — vira sozinha ao mover e ao atacar (só na 360°)"
	_chk_dinamica.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_chk_dinamica.set_pressed_no_signal(bool(pref["dinamica"]))
	_chk_dinamica.disabled = str(pref["camera"]) != "360"  # só na 360° (jogo.js sincronizarCamera)
	_chk_dinamica.toggled.connect(func(v: bool): _mudar_pref("dinamica", v); dizer("Dinâmica ligada — na câmera 360°, a vista vira sozinha para o melhor ângulo quando uma figura anda ou ataca. Se você arrastar, a vista volta a ser sua na hora." if v else "Dinâmica desligada — a câmera 360° só gira quando você arrasta."))
	jogo.add_child(_chk_dinamica)
	var zoom := HBoxContainer.new()
	zoom.name = "Zoom"
	zoom.add_theme_constant_override("separation", 10)
	var lz := Label.new()
	lz.text = "Zoom"
	lz.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_b_zoom_menos = Button.new()
	_b_zoom_menos.name = "ZoomMenos"
	_b_zoom_menos.text = "−"
	_b_zoom_menos.pressed.connect(_ao_zoom.bind(-1))
	_zoom_valor = Label.new()
	_zoom_valor.name = "ZoomValor"
	_zoom_valor.text = "1,5×"
	_zoom_valor.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_b_zoom_mais = Button.new()
	_b_zoom_mais.name = "ZoomMais"
	_b_zoom_mais.text = "+"
	_b_zoom_mais.pressed.connect(_ao_zoom.bind(1))
	for n in [lz, _b_zoom_menos, _zoom_valor, _b_zoom_mais]:
		zoom.add_child(n)
	jogo.add_child(zoom)
	# Ordem DEFINIÇÕES-INTERRUPTORES: «Ajuda do grid» (casas acesas ao mover) — na aba Jogo, como no protótipo.
	_chk_ajuda_grid = CheckButton.new()
	_chk_ajuda_grid.name = "AjudaGrid"
	_chk_ajuda_grid.text = "Ajuda do grid"
	_chk_ajuda_grid.set_pressed_no_signal(bool(pref["ajuda_grid"]))
	_chk_ajuda_grid.toggled.connect(_ao_chk_ajuda_grid)
	jogo.add_child(_chk_ajuda_grid)
	# Item 20 (a parte da jogadora): a escala que vale, só de leitura (a escolha é do Mestre).
	_escala_valor = Label.new()
	_escala_valor.name = "Escala"
	jogo.add_child(_linha("Escala — quanto vale cada casa", _escala_valor))
	var sair := Button.new()
	sair.text = "Sair da mesa"
	sair.pressed.connect(_pedir_sair)
	jogo.add_child(sair)

	# ---- Gráficos: a qualidade e os interruptores de apresentação deste ecrã.
	var graficos := _aba_config("Gráficos", "Qualidade, números e tela vermelha")
	_op_perfil = EscolhaPerfil.seletor()
	_op_perfil.name = "Qualidade"
	_op_perfil.select(maxi(0, PERFIS.find(pref["perfil"])))
	_op_perfil.item_selected.connect(_ao_perfil)
	graficos.add_child(_linha("Qualidade", _op_perfil))
	var interruptores := GridContainer.new()
	interruptores.name = "Interruptores"
	interruptores.columns = 2
	interruptores.add_theme_constant_override("h_separation", 18)
	interruptores.add_theme_constant_override("v_separation", 12)
	graficos.add_child(interruptores)
	_chk_numeros = CheckButton.new()
	_chk_numeros.name = "NumerosDano"
	_chk_numeros.text = "Números de dano"
	_chk_numeros.set_pressed_no_signal(bool(pref["numeros_dano"]))
	_chk_numeros.toggled.connect(_ao_chk_numeros)
	interruptores.add_child(_chk_numeros)
	_chk_fps = CheckButton.new()
	_chk_fps.name = "MostrarFps"
	_chk_fps.text = "Mostrar FPS"
	_chk_fps.set_pressed_no_signal(bool(pref["mostrar_fps"]))
	_chk_fps.toggled.connect(func(v: bool): _mudar_pref("mostrar_fps", v); _rotulo_fps.visible = v; dizer("Mostrar FPS ligado — os quadros por segundo aparecem no fundo das configurações." if v else "Mostrar FPS desligado — os quadros por segundo não aparecem."))
	interruptores.add_child(_chk_fps)
	_chk_caixa = CheckButton.new()
	_chk_caixa.name = "CaixaOrdem"
	_chk_caixa.text = "Caixa da ordem de turnos"
	_chk_caixa.set_pressed_no_signal(bool(pref["caixa_ordem"]))
	_chk_caixa.toggled.connect(func(v: bool): _mudar_pref("caixa_ordem", v); _pedir_desenho_caixa(); dizer("Caixa da ordem ligada — a ordem de quem age aparece no canto da tela." if v else "Caixa da ordem desligada — a ordem de quem age não aparece."))
	interruptores.add_child(_chk_caixa)
	_chk_vermelha = CheckButton.new()
	_chk_vermelha.name = "TelaVermelha"
	_chk_vermelha.text = "Tela vermelha"
	_chk_vermelha.set_pressed_no_signal(bool(pref["tela_vermelha"]))
	_chk_vermelha.toggled.connect(_ao_chk_vermelha)
	interruptores.add_child(_chk_vermelha)
	_chk_pulso = CheckButton.new()
	_chk_pulso.name = "Pulso"
	_chk_pulso.text = "Pulso da tela vermelha"
	_chk_pulso.set_pressed_no_signal(bool(pref["pulso"]))
	_chk_pulso.toggled.connect(_ao_chk_pulso)
	interruptores.add_child(_chk_pulso)
	# Plano 2, F3 (desenho §8): o interruptor do contador, junto aos de apresentação.
	_chk_contador = CheckButton.new()
	_chk_contador.name = "ContadorVantagem"
	_chk_contador.text = "Contador de Vantagem"
	_chk_contador.set_pressed_no_signal(bool(pref["contador_vd"]))
	_chk_contador.toggled.connect(_ao_chk_contador)
	interruptores.add_child(_chk_contador)

	# ---- Som: volume geral, música, efeitos e mudo (barramentos do AudioServer; ficam guardados neste aparelho).
	var som := _aba_config("Som", "Volumes, música, efeitos e mudo")
	_sl_geral = _deslizador(som, "VolumeGeral", "Volume geral", "vol_geral")
	_sl_musica = _deslizador(som, "Musica", "Música", "vol_musica")
	_sl_efeitos = _deslizador(som, "Efeitos", "Efeitos", "vol_efeitos")
	_chk_mudo = CheckButton.new()
	_chk_mudo.name = "Mudo"
	_chk_mudo.text = "Mudo"
	_chk_mudo.set_pressed_no_signal(bool(pref["mudo"]))
	_chk_mudo.toggled.connect(func(v: bool): _mudar_pref("mudo", v); _aplicar_som())
	som.add_child(_chk_mudo)
	var nota := Label.new()
	nota.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	nota.text = "Os volumes valem só neste aparelho e ficam guardados para todos os sons do jogo."
	nota.add_theme_color_override("font_color", Apresentacao.COR_PERGAMINHO_FRACO)
	som.add_child(nota)

	# ---- Controles: a tabela fixa das teclas (jogo.js cfgTabelaTeclas), só com as que este jogo tem.
	var controles := _aba_config("Controles", "As teclas para jogar no computador")
	var nota_c := Label.new()
	nota_c.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	nota_c.text = "Esquema fixo do computador — igual para todos. As teclas não se mudam aqui."
	controles.add_child(nota_c)
	var tabela := GridContainer.new()
	tabela.name = "Teclas"
	tabela.columns = 3
	tabela.add_theme_constant_override("h_separation", 14)
	tabela.add_theme_constant_override("v_separation", 8)
	for linha in TECLAS:
		var chip := Label.new()
		chip.text = linha[0]
		chip.add_theme_color_override("font_color", Apresentacao.COR_OURO_CLARO)
		var acao := Label.new()
		acao.text = linha[1]
		var tut := Label.new()
		tut.text = linha[2]
		tut.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		tut.custom_minimum_size = Vector2(float(_fonte) * 14.0, 0.0)
		tut.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tut.add_theme_color_override("font_color", Apresentacao.COR_PERGAMINHO_FRACO)
		for n in [chip, acao, tut]:
			tabela.add_child(n)
	controles.add_child(tabela)

	# O FPS no fundo das configurações (jogo.js #stats), só com «Mostrar FPS» ligado.
	_rotulo_fps = Label.new()
	_rotulo_fps.name = "Fps"
	_rotulo_fps.text = "— FPS"
	_rotulo_fps.visible = bool(pref["mostrar_fps"])
	_rotulo_fps.add_theme_color_override("font_color", Apresentacao.COR_PERGAMINHO_FRACO)
	caixa.add_child(_rotulo_fps)
	var fechar := Button.new()
	fechar.text = "Fechar"
	fechar.pressed.connect(_fechar_config)
	caixa.add_child(fechar)
	_aplicar_som()


## Uma aba da ⚙: rola por dentro; a explicação dela no topo (REF_88: a fileira só com os nomes).
func _aba_config(nome: String, explicacao: String) -> VBoxContainer:
	var rolar := ScrollContainer.new()
	rolar.name = nome
	rolar.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_abas_config.add_child(rolar)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 12)
	rolar.add_child(v)
	var p := Label.new()
	p.text = explicacao
	p.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	p.add_theme_color_override("font_color", Apresentacao.COR_PERGAMINHO_FRACO)
	v.add_child(p)
	return v


func _deslizador(pai: Control, nome: String, texto: String, chave: String) -> HSlider:
	var s := HSlider.new()
	s.name = nome
	s.min_value = 0.0
	s.max_value = 1.0
	s.step = 0.05
	s.custom_minimum_size = Vector2(float(_fonte) * 8.0, float(_fonte) * 1.4)
	s.set_value_no_signal(float(pref[chave]))
	s.value_changed.connect(func(v: float): _mudar_pref(chave, v); _aplicar_som())
	pai.add_child(_linha(texto, s))
	return s


## Para os testes e as fotos: abre uma aba da ⚙ pelo nome («jogo», «graficos», «som», «controles»).
func abrir_aba_config(nome: String) -> void:
	var alvo := str({"jogo": "Jogo", "graficos": "Gráficos", "som": "Som", "controles": "Controles"}.get(nome, nome))
	for i in _abas_config.get_tab_count():
		if _abas_config.get_tab_control(i).name == alvo:
			_abas_config.current_tab = i
	if not _painel_config.visible:
		_alternar_config()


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
	_painel_config.custom_minimum_size = Vector2(minf(_fonte * 26.0, maxf(_fonte * 17.0, janela.x / _escala * 0.62)), 0.0)
	if _b_cheia != null:
		_b_cheia.custom_minimum_size = Vector2(lado, lado)
	if _abas_config != null:
		# As abas rolam por dentro: a altura delas é o que sobra no ecrã depois da ⚙, da tela cheia, do título, da fileira
		# das abas, do FPS e do «Fechar» (o «Fechar» fica sempre à vista: medir_painel_config.gd).
		var altura := janela.y / _escala - MARGEM_BASE * 2.0 - lado * 2.0 - float(_fonte) * 11.0
		for i in _abas_config.get_tab_count():
			(_abas_config.get_tab_control(i) as Control).custom_minimum_size = Vector2(0.0, clampf(altura, float(_fonte) * 4.0, float(_fonte) * 20.0))
	_painel_escolha.custom_minimum_size = Vector2(_fonte * 12.0, 0.0)
	for b in [_g_seguranca, _g_correr, _g_apagar, _g_transformar]:
		(b as Button).custom_minimum_size = Vector2(_fonte * 9.0, _fonte * 2.8)
	for b in [_e_voltar, _e_confirmar, _e_parar, _e_sim, _e_recomecar]:
		(b as Button).custom_minimum_size = Vector2(_fonte * 7.5, _fonte * 2.8)
	_vez_nome.add_theme_font_size_override("font_size", roundi(_fonte * 1.3))
	# Item 9: a mensagem quebra em até 3 linhas dentro da faixa (#mensagem); a letra nunca fica abaixo dos 13 px reais.
	_aviso.add_theme_font_size_override("font_size", maxi(ceili(FONTE_MIN_PX_REAIS / _escala), roundi(_fonte * 0.8)))
	_aviso.add_theme_constant_override("line_spacing", -2)
	for barra in [_chip_vida_barra, _chip_alma_barra]:
		(barra as Control).custom_minimum_size = Vector2(0.0, maxf(6.0, _fonte * 0.4))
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
	_aviso.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_ancorar(_coluna, Control.PRESET_TOP_LEFT)
	_ancorar(_barra, Control.PRESET_BOTTOM_RIGHT)
	_barra.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_barra.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	# A gaveta fica logo acima da barra, encostada à direita como ela (a barra nunca muda de tamanho).
	_ancorar(_gaveta, Control.PRESET_BOTTOM_RIGHT)
	_gaveta.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_gaveta.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	var subir := _barra.get_combined_minimum_size().y + float(_fonte) * 0.9
	_gaveta.offset_top -= subir
	_gaveta.offset_bottom -= subir
	_ancorar(_painel_escolha, Control.PRESET_CENTER)
	if _acoes_estado != null:
		_ancorar(_acoes_estado, Control.PRESET_BOTTOM_RIGHT)
		_acoes_estado.grow_vertical = Control.GROW_DIRECTION_BEGIN
		_acoes_estado.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_posicionar_faixa_baixo()
	_posicionar_caixa()
	_posicionar_contador()


## Bloco B: põe no sítio a faixa de baixo — o fundo de lado a lado, o indicador da vez à esquerda, a linha de mensagem
## entre ele e as acções (à direita), e o chip da ficha e a caixa V/D por cima da faixa, no canto de baixo à esquerda.
func _posicionar_faixa_baixo() -> void:
	if _faixa_fundo == null or _vez == null:
		return
	var camadas := $Raiz/Seguro/Camadas as Control
	var area: Vector2 = camadas.size
	var em_batalha := Rede.na_mesa() and (Estado.fase == "combate" or Estado.fase == "fim")
	_faixa_fundo.visible = em_batalha
	_vez.visible = em_batalha
	var h := _b_ataque.custom_minimum_size.y
	var topo := area.y - h
	var pad := float(_fonte) * 0.35
	# O fundo vai de borda a borda do ecrã (a margem segura fica por dentro).
	var g := camadas.get_global_rect()
	var raiz_rect := _raiz.get_global_rect()
	_faixa_fundo.position = Vector2(0.0, g.position.y + topo - pad - raiz_rect.position.y)
	_faixa_fundo.size = Vector2(raiz_rect.size.x, raiz_rect.end.y - (g.position.y + topo - pad))
	_vez.reset_size()
	var vt := _vez.get_combined_minimum_size()
	_vez.size = vt
	_vez.position = Vector2(0.0, topo + (h - vt.y) * 0.5)
	var direita := area.x
	for c in [_barra, _acoes_estado]:
		var ctl := c as Control
		if ctl != null and ctl.visible:
			direita = minf(direita, area.x - ctl.get_combined_minimum_size().x)
	var esq := (vt.x + float(_fonte) * 0.8) if _vez.visible else 0.0
	_aviso.position = Vector2(esq, topo - pad)
	_aviso.size = Vector2(maxf(1.0, direita - esq - float(_fonte) * 0.8), h + pad * 2.0)
	# O chip e a caixa V/D por cima da faixa, no canto dela (o chip encostado à faixa; a caixa V/D por cima do chip).
	if _b_ficha != null and _b_ficha.visible and _chip_caixa != null:
		# O Button não mede os filhos: o chip toma o tamanho do conteúdo (mais as margens do estilo) e o conteúdo enche-o.
		var dentro := _chip_caixa.get_combined_minimum_size()
		var tc := Vector2(maxf(float(_fonte) * 12.0, dentro.x + 24.0), dentro.y + 19.0)
		_b_ficha.custom_minimum_size = tc
		_b_ficha.size = tc
		_b_ficha.position = Vector2(0.0, topo - pad * 2.0 - tc.y)
		_chip_caixa.position = Vector2(12.0, 9.0)
		_chip_caixa.size = tc - Vector2(24.0, 19.0)
	_posicionar_contador()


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


## Item 12 (index.html #cantos: «canto superior esquerdo = engrenagem; abaixo dela, tela cheia»): o botão de tela cheia
## logo por baixo da ⚙. Desenhado à mão (os quatro cantos do ⛶), como a engrenagem: não depende da letra ter o símbolo.
func _montar_tela_cheia() -> void:
	_b_cheia = Button.new()
	_b_cheia.name = "BotaoTelaCheia"
	_b_cheia.tooltip_text = "Tela cheia"
	_b_cheia.focus_mode = Control.FOCUS_NONE
	_b_cheia.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_b_cheia.pressed.connect(alternar_tela_cheia)
	_b_cheia.draw.connect(_desenhar_tela_cheia)
	_coluna.add_child(_b_cheia)
	_coluna.move_child(_b_cheia, _botao_config.get_index() + 1)


func _desenhar_tela_cheia() -> void:
	var b := _b_cheia
	var c := b.size * 0.5
	var r := minf(b.size.x, b.size.y) * 0.24
	var t := maxf(2.0, r * 0.22)
	var cor := Apresentacao.COR_TEXTO
	for sx in [-1.0, 1.0]:
		for sy in [-1.0, 1.0]:
			var canto := c + Vector2(sx, sy) * r
			b.draw_line(canto, canto - Vector2(sx * r * 0.7, 0.0), cor, t)
			b.draw_line(canto, canto - Vector2(0.0, sy * r * 0.7), cor, t)


## Tela cheia liga e desliga (na web, o navegador pode recusar: a frase diz isso, como no protótipo).
func alternar_tela_cheia() -> void:
	var cheia := DisplayServer.window_get_mode() in [DisplayServer.WINDOW_MODE_FULLSCREEN, DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN]
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if cheia else DisplayServer.WINDOW_MODE_FULLSCREEN)
	if not cheia and OS.has_feature("web") and DisplayServer.window_get_mode() != DisplayServer.WINDOW_MODE_FULLSCREEN:
		dizer("O navegador não permitiu a tela cheia.")


## Item 10: o zoom com leitura do valor (jogo.js zoom-menos/zoom-mais: passo 0,25; a frase «Zoom a 1,5×»).
func _ao_zoom(d: int) -> void:
	if arena == null or not ("camera" in arena):
		return
	var cam = arena.camera
	cam.definir_zoom(float(cam.zoom) + float(d) * Apresentacao.ZOOM_PASSO)
	_atualizar_leituras_config()
	dizer("Zoom a %s×." % _metros(float(cam.zoom)))


func zoom_lido() -> String:
	return _zoom_valor.text if _zoom_valor != null else ""


## As leituras vivas da ⚙: o zoom, os limites dele, a escala que vale e o FPS.
func _atualizar_leituras_config() -> void:
	if _zoom_valor != null and arena != null and "camera" in arena:
		var cam = arena.camera
		_zoom_valor.text = "%s×" % _metros(float(cam.zoom))
		_b_zoom_menos.disabled = float(cam.zoom) <= float(cam.zoom_min) + 0.001
		_b_zoom_mais.disabled = float(cam.zoom) >= float(cam.zoom_max) - 0.001
	if _escala_valor != null:
		_escala_valor.text = "%s m" % _metros(escala_vigente())
	if _rotulo_fps != null and _rotulo_fps.visible:
		_rotulo_fps.text = "%d FPS" % roundi(Engine.get_frames_per_second())


## Item 20 (a jogadora lê): a escala que vale agora — a do mapa do servidor (casaM), ou a pré-definida da tabela.
func escala_vigente() -> float:
	var c = Estado.mapa.get("casaM")
	return float(c) if (c is float or c is int) and float(c) > 0.0 else Apresentacao.CASA_M


## O som: o geral no barramento Master; música e efeitos em barramentos próprios (criam-se se faltarem). Mudo cala tudo.
func _aplicar_som() -> void:
	var pares := [["Master", "vol_geral"], ["Musica", "vol_musica"], ["Efeitos", "vol_efeitos"]]
	for par in pares:
		var i := AudioServer.get_bus_index(par[0])
		if i < 0:
			AudioServer.add_bus()
			i = AudioServer.bus_count - 1
			AudioServer.set_bus_name(i, par[0])
			AudioServer.set_bus_send(i, "Master")
		var v := clampf(float(pref.get(par[1], 1.0)), 0.0, 1.0)
		AudioServer.set_bus_volume_db(i, linear_to_db(maxf(v, 0.0001)))
		AudioServer.set_bus_mute(i, v <= 0.0)
	AudioServer.set_bus_mute(0, bool(pref.get("mudo", false)) or float(pref.get("vol_geral", 1.0)) <= 0.0)


## Item 10: as teclas da tabela de Controles (as setas e o Esc do Mover são da arena).
func _unhandled_key_input(event: InputEvent) -> void:
	var k := event as InputEventKey
	if k == null or not k.pressed or k.echo:
		return
	if _painel_escolha.visible and k.keycode != KEY_ESCAPE:
		return
	var feito := true
	match k.keycode:
		KEY_A:
			if not _b_ataque.disabled and estado_faixa() == "base":
				_ao_botao(Arena.Modo.ATAQUE)
		KEY_M:
			if not _b_mover.disabled and estado_faixa() == "base":
				_ao_botao(Arena.Modo.MOVER)
		KEY_C:
			if not _b_consumivel.disabled and estado_faixa() == "base":
				_ao_botao_consumivel()
		KEY_SPACE:
			if _b_encerrar.visible and not _b_encerrar.disabled:
				if estado_faixa() == "confirmar-fim":
					_ao_e_sim()
				else:
					_pedir_encerrar()
		KEY_F:
			if _b_ficha.visible:
				_alternar_ficha()
		KEY_O:
			_alternar_config()
		KEY_V:
			var i := (CAMERAS.find(str(pref["camera"])) + 1) % CAMERAS.size()
			_op_camera.select(i)
			_ao_camera(i)
		KEY_PLUS, KEY_EQUAL, KEY_KP_ADD:
			_ao_zoom(1)
		KEY_MINUS, KEY_KP_SUBTRACT:
			_ao_zoom(-1)
		KEY_Q, KEY_E:
			if arena != null and "camera" in arena and arena.camera.has_method("olhar"):
				arena.camera.olhar(-1 if k.keycode == KEY_Q else 1)
		KEY_ESCAPE:
			if _painel_escolha.visible:
				_ao_escolha(Callable())
			elif _painel_config.visible:
				_fechar_config()
			elif estado_faixa() in ["previa", "confirmar-fim"]:
				_ao_e_voltar()
			else:
				feito = false
		_:
			feito = false
	if feito:
		get_viewport().set_input_as_handled()


# ---------------------------------------------------------------- estado da tela

func _atualizar() -> void:
	var na_mesa: bool = Rede.na_mesa()
	var livre: bool = na_mesa and not Estado.pausada and not Rede.ha_intencao_em_voo() and not Rede.aguardando_mestre()
	# Q8 / site: com a arma no chão, o botão de ataque apanha-a (gasta o movimento desta vez).
	_b_ataque.disabled = not livre or (Estado.lista_opcao("ataques").is_empty() and not Estado.tem_acao("apanhar_arma")
		and not Estado.tem_acao("transformar"))
	# Ordem 15: a arder sem chuva, o Mover abre mesmo sem casas (a gaveta tem «Apagar o fogo»).
	_b_mover.disabled = not livre or (Estado.lista_opcao("mover").is_empty() and not Estado.tem_acao("apagar_fogo"))
	# F4: o Consumível abre na vez dela mesmo sem itens (a lista diz então que ela não tem consumíveis).
	_b_consumivel.disabled = not livre or not Estado.e_minha_vez()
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
	_atualizar_indicador()
	_dizer_estado()
	_posicionar_faixa_baixo.call_deferred()
	_ver_reacao(livre)


## Item 8: «VEZ DE · nome a dourado · R n» (no fim: «FIM · o nome dela · R n»), sempre à vista na faixa.
func _atualizar_indicador() -> void:
	if _vez == null:
		return
	var iv := indicador_vez()
	_vez_rotulo.text = iv[0]
	_vez_nome.text = iv[1]
	_vez_rodada.text = iv[2]


## Item 9: a frase de estado do jogo (a vez, a pausa, a ligação, o fim) entra na linha de mensagem quando MUDA — como o
## `say` do protótipo na viragem da vez. Entre mudanças, a linha fica com a última frase dita (a do golpe, a do Mover…).
func _dizer_estado() -> void:
	var st := _texto_status()
	if st == _status_dito:
		return
	_status_dito = st
	# A frase do fim que o Estado acabou de dizer (a do site, mais completa) não é tapada pela de estado.
	if st != "" and not (Estado.fase == "fim" and Time.get_ticks_msec() - _frase_batalha_ms < 1500):
		dizer(st)


## A frase de estado (a de `_texto_faixa`, sem o orçamento do Mover — esse vai nas frases do andar).
func _texto_status() -> String:
	if Rede.na_mesa() and not Estado.pausada and not Rede.aguardando_mestre() and Estado.fase == "combate" and Estado.e_minha_vez():
		return "É a sua vez — escolha: Atacar, Mover, Consumível ou Encerrar."
	if Estado.fase == "fim":
		var frase := "Vitória!" if Estado.desfecho == "vitoria" else "Fim da batalha."
		return frase
	return _texto_faixa()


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


## F4 (palavra do Mestre, 2026-12-14, item 4): não há lista fixa do jogo — o Consumível abre a lista dos itens que a
## personagem DELA tem na ficha (mochila e anel de dimensão), como o servidor os oferece na vez dela (ROOM_OPTIONS).
## Escolher um item manda o uso (o servidor consome 1 unidade e gasta a acção do turno). A lista abre sempre, mesmo
## com um só item (usar um item não é reversível: nunca sai sem ela o escolher).
func _ao_botao_consumivel() -> void:
	_painel_config.visible = false
	if _modo_atual == Arena.Modo.CONSUMIVEL:
		modo_pedido.emit(Arena.Modo.NENHUM, {})
		return
	ao_modo_mudou(_modo_atual)  # o botão só fica marcado quando o modo entra mesmo
	var nome := Estado.nome_de(Estado.minha_figura_id)
	if nome == "":
		nome = "Você"
	var itens: Array = []
	var lista := Estado.lista_opcao("consumiveis")
	for i in lista.size():
		var o = lista[i]
		if o is Dictionary:
			var item: Dictionary = o
			itens.append([texto_consumivel(item, "Item %d" % (i + 1)), _emitir_modo.bind(Arena.Modo.CONSUMIVEL, item)])
	if not itens.is_empty():
		escolher("Consumíveis de %s — usar o quê?" % nome, itens)
		return
	if Estado.consumiveis_meus().is_empty():
		dizer("%s não tem consumíveis na ficha." % nome)
	else:
		dizer("%s já gastou a acção desta vez — os consumíveis ficam para a próxima." % nome)


## F4: «Poção de cura ×2 · mochila» — o nome da ficha, quantos restam e onde está guardado.
static func texto_consumivel(item: Dictionary, padrao: String) -> String:
	var nome: String = item.get("nome") if item.get("nome") is String and item.get("nome") != "" else padrao
	var partes: Array[String] = [nome]
	var q = item.get("quantidade")
	if q is int or q is float:
		partes[0] = "%s ×%d" % [nome, int(q)]
	var local := str(item.get("local", ""))
	if LOCAL_CONSUMIVEL.has(local):
		partes.append(LOCAL_CONSUMIVEL[local])
	return " · ".join(PackedStringArray(partes))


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
	_e_recomecar = _botao_estado("Recomecar", "↻ Recomeçar", _ao_e_recomecar)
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
	# Volta 2 (FALHA 2): o estado FIM mostra o «↻ Recomeçar» que a frase do fim manda apertar (a jogadora com figura).
	_e_recomecar.visible = ef == "fim" and Estado.minha_figura_id != ""
	_e_recomecar.disabled = not (Rede.na_mesa() and not Rede.ha_intencao_em_voo())
	var antes := _acoes_estado.visible
	_acoes_estado.visible = ef in ["previa", "rolagem", "movendo", "confirmar-fim"] or _e_recomecar.visible
	if _acoes_estado.visible != antes or _acoes_estado.visible:
		_ancorar_acoes_estado.call_deferred()


func _ancorar_acoes_estado() -> void:
	if _acoes_estado == null:
		return
	_ancorar(_acoes_estado, Control.PRESET_BOTTOM_RIGHT)
	_acoes_estado.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_acoes_estado.grow_horizontal = Control.GROW_DIRECTION_BEGIN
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


## Volta 2 (FALHA 2): «↻ Recomeçar» no fim — a mesma batalha do zero (jogo.js). O servidor só o aceita da jogadora
## depois do fim (sala.js tratarIntencao, `recomecar`); o snapshot novo traz a batalha de volta e a faixa volta à base.
func _ao_e_recomecar() -> void:
	if estado_faixa() != "fim":
		return
	dizer("A recomeçar a batalha…")
	_emitir_acao({"tipo": "recomecar"})
	_atualizar()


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


func _montar_faixa_baixo() -> void:
	_faixa_fundo = Panel.new()
	_faixa_fundo.name = "FaixaBaixo"
	_faixa_fundo.mouse_filter = Control.MOUSE_FILTER_STOP  # como o #faixa: o toque na faixa não cai no campo
	var sb := StyleBoxFlat.new()
	sb.bg_color = Apresentacao.COR_FAIXA_FUNDO
	sb.border_color = Apresentacao.COR_FAIXA_LINHA
	sb.border_width_top = 2
	_faixa_fundo.add_theme_stylebox_override("panel", sb)
	_faixa_fundo.visible = false
	_raiz.add_child(_faixa_fundo)
	_raiz.move_child(_faixa_fundo, _seguro.get_index())  # por baixo dos botões e das letras
	_vez = HBoxContainer.new()
	_vez.name = "IndicadorVez"
	_vez.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_vez.add_theme_constant_override("separation", 10)
	_vez_rotulo = Label.new()
	_vez_rotulo.name = "Rotulo"
	_vez_rotulo.text = "VEZ DE"
	_vez_rotulo.add_theme_color_override("font_color", Apresentacao.COR_PERGAMINHO_FRACO)
	_vez_nome = Label.new()
	_vez_nome.name = "Nome"
	_vez_nome.add_theme_color_override("font_color", Apresentacao.COR_OURO_CLARO)
	_vez_rodada = Label.new()
	_vez_rodada.name = "Rodada"
	_vez_rodada.add_theme_color_override("font_color", Apresentacao.COR_RODADA_TEXTO)
	var rd := StyleBoxFlat.new()
	rd.bg_color = Apresentacao.COR_OURO_PROTOTIPO
	rd.set_corner_radius_all(5)
	rd.content_margin_left = 8
	rd.content_margin_right = 8
	rd.content_margin_top = 2
	rd.content_margin_bottom = 2
	_vez_rodada.add_theme_stylebox_override("normal", rd)
	for l in [_vez_rotulo, _vez_nome, _vez_rodada]:
		(l as Label).vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		(l as Label).size_flags_vertical = Control.SIZE_SHRINK_CENTER
		_vez.add_child(l)
	_vez.visible = false
	$Raiz/Seguro/Camadas.add_child(_vez)
	_totais = Control.new()
	_totais.name = "Totais"
	_totais.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_raiz.add_child(_totais)
	_raiz.move_child(_totais, _numeros.get_index() + 1)
	_totais.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


## Item 22: o texto do rótulo do tipo de uma parcela (jogo.js mostrarDano: `p.tipo || 'dano'`, em maiúsculas pelo CSS).
static func rotulo_tipo_dano(tipo: String) -> String:
	return (tipo if tipo != "" else "dano").to_upper()


## Item 8: o que o indicador da vez diz agora — [rótulo, nome, rodada] (jogo.js atualizarVez).
func indicador_vez() -> Array:
	var fim := Estado.fase == "fim"
	var nome := ""
	if fim:
		nome = Estado.nome_de(Estado.minha_figura_id)  # no fim, o nome é o DELA (correcção O-1 do protótipo)
	elif Estado.vez_id != "":
		nome = Estado.nome_de(Estado.vez_id)
	return ["FIM" if fim else "VEZ DE", nome if nome != "" else "—", "R%d" % maxi(1, int(Estado.rodada))]


func _montar_ficha() -> void:
	# Item 23 (#fichachip): o chip da ficha DELA — nome a dourado, «FICHA ▸», e as barras de VIDA e de ALMA com os
	# valores que o servidor projecta só para ela (Estado.propria). Nunca os de outra figura (lei de privacidade).
	_b_ficha = Button.new()
	_b_ficha.name = "BotaoFicha"
	_b_ficha.text = ""
	_b_ficha.focus_mode = Control.FOCUS_NONE
	_b_ficha.pressed.connect(_alternar_ficha)
	var sbc := StyleBoxFlat.new()
	sbc.bg_color = Apresentacao.COR_FAIXA_FUNDO
	sbc.border_color = Apresentacao.COR_FAIXA_LINHA
	sbc.set_border_width_all(1)
	sbc.set_corner_radius_all(11)
	sbc.content_margin_left = 12
	sbc.content_margin_right = 12
	sbc.content_margin_top = 9
	sbc.content_margin_bottom = 10
	for estado_b in ["normal", "hover", "pressed", "focus"]:
		_b_ficha.add_theme_stylebox_override(estado_b, sbc)
	var caixa_chip := VBoxContainer.new()
	caixa_chip.name = "Chip"
	caixa_chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caixa_chip.add_theme_constant_override("separation", 4)
	var cab := HBoxContainer.new()
	cab.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_chip_nome = Label.new()
	_chip_nome.name = "NomeChip"
	_chip_nome.add_theme_color_override("font_color", Apresentacao.COR_OURO_CLARO)
	_chip_nome.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var abrir := Label.new()
	abrir.text = "FICHA ▸"
	abrir.add_theme_color_override("font_color", Apresentacao.COR_PERGAMINHO_FRACO)
	cab.add_child(_chip_nome)
	cab.add_child(abrir)
	var rotulos := HBoxContainer.new()
	rotulos.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rotulos.add_theme_constant_override("separation", 14)  # volta 2: «VIDA 31/40» não se cola à «ALMA · PA»
	var lv := Label.new()
	lv.name = "VidaChip"
	lv.text = "VIDA"
	lv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_chip_vida = lv
	_chip_alma = Label.new()
	_chip_alma.name = "AlmaChip"
	_chip_alma.text = "ALMA"
	for l in [lv, _chip_alma]:
		(l as Label).add_theme_color_override("font_color", Apresentacao.COR_PERGAMINHO_FRACO)
	rotulos.add_child(lv)
	rotulos.add_child(_chip_alma)
	_chip_vida_barra = _barra_chip("BarraVida", Apresentacao.COR_BARRA_VIDA_A, Apresentacao.COR_BARRA_VIDA_B)
	_chip_alma_barra = _barra_chip("BarraAlma", Apresentacao.COR_BARRA_ALMA_A, Apresentacao.COR_BARRA_ALMA_B)
	for n in [cab, rotulos, _chip_vida_barra, _chip_alma_barra]:
		caixa_chip.add_child(n)
	_b_ficha.add_child(caixa_chip)
	_chip_caixa = caixa_chip
	$Raiz/Seguro/Camadas.add_child(_b_ficha)
	_painel_ficha = PanelContainer.new()
	_painel_ficha.name = "PainelFicha"
	_painel_ficha.z_index = 5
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
	_b_ficha.visible = Rede.na_mesa() and Estado.fase == "combate" and Estado.minha_figura_id != ""
	var cv := chip_valores()
	_chip_nome.text = str(cv["nome"]).to_upper() if str(cv["nome"]) != "" else "FICHA"
	_chip_alma.text = "ALMA · PA %d" % int(cv["pa"]) if int(cv["pa"]) >= 0 else "ALMA"
	_chip_vida.text = texto_chip_vida(cv)
	for par in [[_chip_vida_barra, cv["vida"]], [_chip_alma_barra, cv["alma"]]]:
		var barra: Control = par[0]
		if not is_equal_approx(float(barra.get_meta("fracao", -1.0)), float(par[1])):
			barra.set_meta("fracao", float(par[1]))
			barra.queue_redraw()
	if not _b_ficha.visible:
		_painel_ficha.visible = false
	var pode := Estado.tem_acao("defender")
	_b_defender.visible = pode
	_b_defender.disabled = not livre or not Estado.e_minha_vez()
	# As frases do site (seccaoReacaoDefender), sem números: o valor da Defesa é do Mestre (config da sala).
	_texto_defender.text = ("Declara-se na vez dela, ANTES de a atacarem. Vale para o próximo ataque que a atinja e gasta-se com ele."
		if pode else "DEFENDER — não está disponível agora (já declarada ou já usada nesta ronda). A Reacção renova na próxima vez dela.")


## Uma barra do chip (`.bar`): o fundo claro e o enchimento em gradiente (as duas pontas do protótipo). `fracao` em meta.
func _barra_chip(nome: String, a: Color, b: Color) -> Control:
	var c := Control.new()
	c.name = nome
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.set_meta("fracao", 1.0)
	c.draw.connect(func():
		var r := Rect2(Vector2.ZERO, c.size)
		c.draw_rect(r, Apresentacao.COR_BARRA_FUNDO)
		var f := clampf(float(c.get_meta("fracao", 0.0)), 0.0, 1.0)
		if f > 0.0:
			var w := r.size.x * f
			c.draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(w, 0), Vector2(w, r.size.y), Vector2(0, r.size.y)]),
				PackedColorArray([a, a.lerp(b, f), a.lerp(b, f), a])))
	return c


## Item 23: os valores do chip — SÓ os dela (Estado.propria: vidaActual/vidaTotal, paLivre/paTotal). Sem eles, as barras
## ficam vazias e a ALMA sem número; nunca se vai buscar nada a outra figura.
func chip_valores() -> Dictionary:
	var p: Dictionary = Estado.propria
	var v = p.get("vidaActual")
	var vt = p.get("vidaTotal")
	var a = p.get("paLivre")
	var at = p.get("paTotal")
	var num := func(x): return x is int or x is float
	return {
		"nome": Estado.nome_de(Estado.minha_figura_id),
		"vida": clampf(float(v) / float(vt), 0.0, 1.0) if num.call(v) and num.call(vt) and float(vt) > 0.0 else 0.0,
		"alma": clampf(float(a) / float(at), 0.0, 1.0) if num.call(a) and num.call(at) and float(at) > 0.0 else (1.0 if num.call(a) else 0.0),
		"pa": int(a) if num.call(a) else -1,
		"vida_atual": int(v) if num.call(v) else -1,
		"vida_total": int(vt) if num.call(vt) and float(vt) > 0.0 else -1,
	}


## Volta 2 (FALHA 3 da conferência): o número da VIDA dela junto à barra, como a ALMA tem o PA — «VIDA 31/40».
## Só os valores DELA (chip_valores lê só Estado.propria); sem eles, só «VIDA».
static func texto_chip_vida(cv: Dictionary) -> String:
	var va := int(cv.get("vida_atual", -1))
	var vt := int(cv.get("vida_total", -1))
	if va < 0:
		return "VIDA"
	return "VIDA %d/%d" % [va, vt] if vt > 0 else "VIDA %d" % va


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
	dizer("Qualidade %s." % EscolhaPerfil.NOMES[i])


func _ao_camera(i: int) -> void:
	_mudar_pref("camera", CAMERAS[i])
	_chk_dinamica.disabled = CAMERAS[i] != "360"
	# As frases do protótipo (jogo.js cam-fixa / cam-360).
	dizer("Câmera Fixa — você vê o campo todo." if CAMERAS[i] == "fixa" else "Câmera 360° — arraste no mapa para girar à volta da figura.")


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
		if _totais != null:
			for c in _totais.get_children():
				c.queue_free()


## A arena ouve a mudança (preferencia_mudou «ajuda_grid») e refaz os destaques, o cursor e os marcadores de alvo.
func _ao_chk_ajuda_grid(v: bool) -> void:
	_mudar_pref("ajuda_grid", v)


func _mudar_pref(chave: String, valor) -> void:
	pref[chave] = valor
	_guardar_preferencias()
	if chave == "perfil":
		_auto_perfil = ""
		_auto_tempo = 0.0
		_auto_quadros = 0
		valor = _perfil_a_aplicar()
	preferencia_mudou.emit(chave, valor)


## Item 13: o perfil que vai à arena — o escolhido, ou, no «Automática», o do aparelho (e o degrau a que já desceu).
func _perfil_a_aplicar() -> String:
	if str(pref["perfil"]) != "auto":
		return str(pref["perfil"])
	if _auto_perfil == "":
		_auto_perfil = EscolhaPerfil.automatico_inicial()
	return _auto_perfil


## Item 13 (cena.js, fpsBench < 42): no «Automática», a cada 4 s de jogo mede-se o FPS; abaixo de 42, desce um degrau
## (Alta → Média → Leve → Ultra Leve). Nunca sobe sozinho (o protótipo também não).
func _medir_automatica(delta: float) -> void:
	if str(pref.get("perfil", "")) != "auto" or arena == null:
		return
	_auto_tempo += delta
	_auto_quadros += 1
	if _auto_tempo < 4.0:
		return
	var fps := float(_auto_quadros) / _auto_tempo
	_auto_tempo = 0.0
	_auto_quadros = 0
	var atual := _perfil_a_aplicar()
	if fps < EscolhaPerfil.FPS_MINIMO_AUTO and atual != "ultraleve":
		_auto_perfil = EscolhaPerfil.ABAIXO.get(atual, "ultraleve")
		preferencia_mudou.emit("perfil", _auto_perfil)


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
	# HUD-MESA-PROTÓTIPO (jogo.js tickFlutuantes, aceite A9: «nenhum flutuante nasce fora do ecrã»): junto às bordas, o
	# número (e o rótulo e o total por cima dele, e a subida de 4 letras) prende-se à parte visível do ecrã.
	p = prender_ao_ecra(Vector2(p))
	var rotulo := Label.new()
	rotulo.text = _texto_numero(valor)
	rotulo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ls := LabelSettings.new()
	ls.font_size = tamanho_numero_dano(_fonte, _escala)  # V1.2: 28–36 px reais
	ls.font = _fonte_dano()  # F3-LEGIBILIDADE: a mesma letra, com o traço engrossado
	ls.font_color = _cor_dano(tipo_dano)
	ls.outline_size = maxi(6, int(_fonte * 0.6))  # F3-LEGIBILIDADE: o contorno era maxi(4, _fonte × 0,35)
	ls.outline_color = Apresentacao.COR_CONTORNO_DANO_EM_MIM if em_mim else Apresentacao.COR_CONTORNO_DANO
	_sombra_dano(ls)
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
	# Item 22 (jogo.js mostrarDano, `.dano small`): o rótulo do tipo, da cor do valor, junto dele (por cima). É filho do número
	# (sobe e desvanece com ele); o texto do número continua a ser só o valor. Os números do mesmo golpe ficam COLADOS
	# (a folga da F3-LEGIBILIDADE: lêem-se como um só, régua canónica de leitura) e por isso os rótulos descem em escada —
	# uma linha por parcela, cada um centrado debaixo do SEU valor — para nunca se taparem uns aos outros.
	var tipo_l := Label.new()
	tipo_l.name = "Tipo"
	tipo_l.text = rotulo_tipo_dano(tipo_dano)
	tipo_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var lt := LabelSettings.new()
	lt.font_size = tamanho_rotulo_dano(_fonte, _escala)
	lt.font_color = ls.font_color
	lt.outline_size = maxi(4, int(_fonte * 0.35))
	lt.outline_color = ls.outline_color
	tipo_l.label_settings = lt
	rotulo.add_child(tipo_l)
	tipo_l.reset_size()
	var degrau := 0 if desvio.x == 0.0 else _dano_degrau
	_dano_degrau = degrau + 1
	# Por CIMA do valor (por baixo fica o nome da figura, que não se tapa), em escada para cima.
	tipo_l.position = Vector2((rotulo.size.x - tipo_l.size.x) * 0.5,
		-tipo_l.size.y - float(degrau) * (tipo_l.size.y - float(_fonte) * 0.1))
	_dano_x += rotulo.size.x + float(_fonte) * 0.2  # F3-LEGIBILIDADE: a folga era _fonte × 0,6 (as partes liam-se separadas)
	rotulo.position = Vector2(p) - rotulo.size * 0.5 + desvio
	_somar_ao_total(alvo_id, valor, Vector2(p), em_mim, desvio.x == 0.0)
	var tw := rotulo.create_tween()
	tw.set_parallel(true)
	tw.tween_property(rotulo, "position:y", rotulo.position.y - _fonte * 4.0, 1.3) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(rotulo, "modulate:a", 0.0, 0.6).set_delay(0.8)
	tw.chain().tween_callback(rotulo.queue_free)


## A9 do protótipo: o ponto onde nasce o grupo de números de dano, preso para que ele, os rótulos por cima, o total e a
## subida caibam no ecrã (o canto de baixo fica livre para a faixa).
func prender_ao_ecra(p: Vector2) -> Vector2:
	var area := _numeros.size
	if area.x <= 0.0 or area.y <= 0.0:
		return p
	var f := float(_fonte)
	var topo := f * 4.0 + f * 1.4 * 3.0 + f * 5.0  # a subida, três degraus de rótulo e o total
	return Vector2(clampf(p.x, f * 3.0, maxf(f * 3.0, area.x - f * 8.0)), clampf(p.y, topo, maxf(topo, area.y - f * 7.0)))


## HUD-MESA-PROTÓTIPO, bloco D: com a Fixa do protótipo (o campo todo à vista) as figuras ficam pequenas e o número cai
## muitas vezes sobre o que brilha (a ponte branca do lago). Um halo escuro e difuso por trás do contorno separa-o do fundo
## (bateria canónica: sem ele, 17/20 na captura inteira; registo no ESTADO.md da sede).
func _sombra_dano(ls: LabelSettings) -> void:
	ls.shadow_color = Apresentacao.COR_HALO_DANO
	ls.shadow_size = maxi(10, int(_fonte * 1.2))
	ls.shadow_offset = Vector2.ZERO

## Item 22: a letra do rótulo do tipo — pequena ao lado do número, como no protótipo (`.dano small` 8,5 px para 26 px), mas
## nunca abaixo dos 13 px reais da casa.
static func tamanho_rotulo_dano(fonte: int, escala: float) -> int:
	var e := escala if escala > 0.0 else 1.0
	return maxi(ceili(FONTE_MIN_PX_REAIS / e), roundi(float(fonte) * 0.62))


## Item 22: as parcelas do MESMO golpe somam-se; no fim do quadro sai o TOTAL, maior (34/26 das parcelas, a dourado
## claro, «TOTAL» por baixo), por cima delas e depois delas (jogo.js mostrarDano: o total fecha a sequência). Soma-se o
## que o servidor mandou (as parcelas que ela vê); não há conta de regra.
func _somar_ao_total(alvo_id: String, valor, p: Vector2, em_mim: bool, primeiro: bool) -> void:
	if primeiro or alvo_id != _dano_total_alvo:
		# Um golpe novo no mesmo alvo substitui o total que ainda subia (um só total por figura de cada vez).
		if _totais != null:
			for c in _totais.get_children():
				if str(c.get_meta("alvo", "")) == alvo_id:
					c.queue_free()
		_dano_soma = 0.0
		_dano_partes = 0
		_dano_total_alvo = alvo_id
		_dano_total_pos = p
		_dano_total_em_mim = em_mim
		_dano_primeira_largura = _dano_x
	if not (valor is int or valor is float):
		_dano_partes = -1000  # uma parcela sem número: não há total a mostrar
		return
	_dano_soma += float(valor)
	_dano_partes += 1
	if not _dano_total_pendente:
		_dano_total_pendente = true
		_mostrar_total.call_deferred()


func _mostrar_total() -> void:
	_dano_total_pendente = false
	if _dano_partes < 1 or _totais == null or not bool(pref.get("numeros_dano", true)):
		return
	var partes := _dano_partes
	var t := Label.new()
	t.name = "Total"
	t.set_meta("alvo", _dano_total_alvo)
	t.text = _texto_numero(_dano_soma)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ls := LabelSettings.new()
	ls.font_size = roundi(float(tamanho_numero_dano(_fonte, _escala)) * Apresentacao.RAZAO_TOTAL_DANO)
	ls.font = _fonte_dano()
	ls.font_color = Apresentacao.COR_OURO_CLARO
	ls.outline_size = maxi(6, int(_fonte * 0.6))
	ls.outline_color = Apresentacao.COR_CONTORNO_DANO_EM_MIM if _dano_total_em_mim else Apresentacao.COR_CONTORNO_DANO
	_sombra_dano(ls)
	t.label_settings = ls
	var tl := Label.new()
	tl.name = "Tipo"
	tl.text = "TOTAL"
	var lt := LabelSettings.new()
	lt.font_size = tamanho_rotulo_dano(_fonte, _escala)
	lt.font_color = Apresentacao.COR_OURO_CLARO
	lt.outline_size = maxi(4, int(_fonte * 0.35))
	lt.outline_color = ls.outline_color
	tl.label_settings = lt
	t.add_child(tl)
	_totais.add_child(t)
	t.reset_size()
	tl.reset_size()
	tl.position = Vector2((t.size.x - tl.size.x) * 0.5, -tl.size.y)
	# Por cima das parcelas (que nascem 2,4 letras acima da cabeça e sobem 4 letras), ao centro do grupo delas.
	var centro_x := _dano_total_pos.x - _dano_primeira_largura * 0.5 + (_dano_x - float(_fonte) * 0.2) * 0.5
	var degraus := float(maxi(1, partes)) * float(tamanho_rotulo_dano(_fonte, _escala)) * 1.3
	t.position = Vector2(centro_x, _dano_total_pos.y) - t.size * 0.5 - Vector2(0.0, float(_fonte) * 2.4 + degraus + t.size.y + float(_fonte) * 1.6)
	t.modulate.a = 0.0
	var atraso := 0.1 * float(partes)  # depois das parcelas (o desfasamento de 100 ms por parcela do protótipo)
	# A mesma vida das parcelas (sobe 1,3 s; desvanece 0,6 s a partir dos 0,8 s), só desfasada pelo atraso.
	var tw := t.create_tween()
	tw.set_parallel(true)
	tw.tween_property(t, "modulate:a", 1.0, 0.12).set_delay(atraso)
	tw.tween_property(t, "position:y", t.position.y - _fonte * 4.0, 1.3).set_delay(atraso) 		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(t, "modulate:a", 0.0, 0.6).set_delay(atraso + 0.8)
	tw.chain().tween_callback(t.queue_free)


## Para os testes: os totais à vista agora.
func totais_mostrados() -> Array:
	var r: Array = []
	if _totais != null:
		for c in _totais.get_children():
			if not c.is_queued_for_deletion():
				r.append({"texto": (c as Label).text, "rotulo": ((c as Label).get_node("Tipo") as Label).text,
					"tamanho": (c as Label).label_settings.font_size})
	return r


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
	_frase_batalha_ms = Time.get_ticks_msec()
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
	if not CAMERAS.has(str(pref["camera"])):
		pref["camera"] = "fixa"  # item 16: o Panorama já não é câmara da jogadora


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
	# Item 10: o interruptor «Caixa da ordem de turnos» deste ecrã esconde-a, mesmo que o Mestre a tenha ligada.
	var mostrar := caixa_ligada and bool(pref.get("caixa_ordem", true)) and Rede.na_mesa() and Estado.fase == "combate"  # em pausa a fase continua «combate»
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
	_faixa.offset_left = m.x  # bloco B: o `_aviso` vive na faixa de baixo; só a faixa de cima (por desenhar) segue a caixa
	_faixa.offset_right = -m.y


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
	# Bloco B: o canto de baixo à esquerda é da faixa e do chip da ficha — a caixa V/D fica por cima do chip.
	if _b_ficha != null and _b_ficha.visible:
		pos.y = minf(pos.y, _b_ficha.position.y - tam.y - float(_fonte) * 0.4)
	elif _vez != null and _vez.visible:
		pos.y = minf(pos.y, _vez.position.y - tam.y - float(_fonte) * 0.6)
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
	_placa_aviso.visible = false  # bloco B: a frase assenta no fundo da faixa de baixo (o `--painel` do protótipo)
	if not _placa_aviso.visible:
		return
	var fonte: Font = _aviso.get_theme_font("font")
	var tam := _aviso.get_theme_font_size("font_size")
	var w := minf(fonte.get_string_size(_aviso.text, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x, _aviso.size.x) + float(_fonte) * 1.2
	var h := _aviso.get_combined_minimum_size().y + float(_fonte) * 0.3
	_placa_aviso.size = Vector2(w, h)
	_placa_aviso.position = Vector2(_aviso.position.x + (_aviso.size.x - w) * 0.5, _aviso.position.y - float(_fonte) * 0.15)
