extends Control
## Lobby e entrada (JV3.1). Cena principal do projeto.
##
## Fluxo do Mestre (04/11 20:46):
##   - a jogadora entra com o NOME DA PERSONAGEM e uma SENHA SIMPLES, e espera;
##   - o Mestre entra com o PIN (cenas/mestre) e escolhe mapa, criaturas e NPCs;
##   - ao confirmar (MASTER_START), todos entram; as criaturas não entram sozinhas:
##     o Mestre coloca cada uma (MASTER_PLACE).
##
## - Na web, o servidor é a origem da página (Rede.url_servidor via JavaScriptBridge).
##   No Windows e no Android há um campo editável "IP:porta" (guardado em user://rede.cfg).
## - Os erros da entrada mostram a frase `texto` do servidor (ERRO / ROOM_REJECT), nunca texto técnico.
## - O seatToken fica em user:// (pela Rede): ao reabrir, entra sozinha, sem pedir a senha.
## - Lobby → arena quando a fase passa a "combate" (ROOM_SNAPSHOT com fase "combate",
##   ou o primeiro `turno` depois do MASTER_START: ver estado.gd).

const CENA_ARENA := "res://cenas/arena/arena.tscn"
const CENA_MESTRE := "res://cenas/mestre/mestre.tscn"
## ORDEM DADOS DE APRESENTAÇÃO: as cores e os tamanhos de apresentação vêm da tabela única.
const Apresentacao := preload("res://dados/apresentacao.gd")
const LARGURA_BASE := Apresentacao.LARGURA_BASE
const ALTURA_BASE := Apresentacao.ALTURA_BASE
const FONTE_BASE := Apresentacao.FONTE_BASE
const FONTE_MIN_PX_REAIS := Apresentacao.FONTE_MIN_PX_REAIS
const OPACIDADE_PAINEL := Apresentacao.OPACIDADE_PAINEL
## Ordem 34 (N26-2): a validação do ROOM_JOIN no aparelho (limites e dicas).
const ValidarEntrada := preload("res://rede/validar_entrada.gd")
const COR_FORA := Apresentacao.COR_FORA
## Frases do próprio cliente (quando o servidor não manda `texto`).
const FRASES := {
	"senha": "O nome ou a senha não conferem.",
	"token": "Entre de novo, por favor.",
	"outro_aparelho": "Esta personagem entrou em outro aparelho.",
	"nome": "Escreva o nome da personagem.",
	"pin": "Escreva o PIN do Mestre.",
	"bloqueado": "Muitas tentativas. Espere um pouco.",
	# Ordem PLANO-2-F2 (JV2.1b): no Android, ws:// para fora da rede local não liga (rede.gd).
	"rede_local": "Este endereço não é da rede de casa. Peça ao Mestre o link certo.",
}

var _tema := Theme.new()
var _fonte := FONTE_BASE
var _painel: PanelContainer
var _titulo: Label
var _estado: Label
var _aviso: Label
var _caixa_jogadora: VBoxContainer
var _caixa_mestre: VBoxContainer
var _caixa_espera: VBoxContainer
var _caixa_servidor: HBoxContainer = null
var _campo_nome: LineEdit
var _campo_senha: LineEdit
var _campo_pin: LineEdit
var _campo_host: LineEdit = null
var _b_entrar: Button
var _b_mestre: Button
var _dica_nome: Label
var _dica_senha: Label
var _dica_pin: Label
var _sb_fora: StyleBoxFlat
var _modo_mestre := false
var _saindo := false
## Ordem CORRECÇÃO DA ENTRADA (27/11): na web a porta é HTML (web/entrada, <input> nativos, o aspecto do protótipo);
## esta caixa fica escondida e só valida e entra pelo que a porta lhe passa (rede/entrada_web.gd).
var _html := false


func _ready() -> void:
	_montar()
	_html = EntradaWeb.ativa()
	if _html:
		_painel.visible = false
		EntradaWeb.mostrar(true)
	get_viewport().size_changed.connect(_ao_redimensionar)
	_ao_redimensionar()
	Rede.ligacao_mudou.connect(_ao_ligacao)
	Rede.precisa_entrar.connect(_ao_precisa_entrar)
	Rede.entrada_recusada.connect(_ao_entrada_recusada)
	Rede.boas_vindas_recebidas.connect(_ao_boas_vindas)
	Rede.erro_recebido.connect(_ao_erro)
	Estado.snapshot_aplicado.connect(_verificar_fase)
	Estado.fase_mudou.connect(_ao_fase)
	Estado.pausa_mudou.connect(_ao_pausa)
	if Rede.motivo_entrada != "":
		_ao_precisa_entrar(Rede.motivo_entrada)  # veio da arena ou do Mestre com um motivo
	Rede.iniciar()  # com token guardado, entra sozinha; sem token, pede a entrada
	_atualizar()
	_verificar_fase()
	# Ordem PLANO-2-F2 (JV3.4): quem chega pelo QR ou pelo link escreve logo o nome (Tab → senha → Enter entra).
	if _html:
		_registar_html.call_deferred()  # depois do Rede.iniciar(): um «Entrar» em espera na porta só sai agora
	else:
		_focar_nome.call_deferred()
	print("pronto")  # o CI (JV0.2) espera esta linha no console


## A porta HTML chama estas funções (args do JS). Os campos escritos lá passam para os LineEdit escondidos daqui, para
## a validação (ValidarEntrada), as dicas e a entrada serem as de sempre.
func _registar_html() -> void:
	EntradaWeb.registar("entrar", func(_a: Array) -> void: _ao_entrar())
	EntradaWeb.registar("mestre", func(_a: Array) -> void: _ao_entrar_mestre())
	EntradaWeb.registar("modo", func(a: Array) -> void: _alternar_mestre(a.size() > 0 and bool(a[0])))
	EntradaWeb.registar("sair", func(_a: Array) -> void: _ao_sair())
	EntradaWeb.registar("campos", _campos_html)  # a última: a porta despeja o pedido em espera ao recebê-la
	_publicar()


func _campos_html(a: Array) -> void:
	if a.size() < 3:
		return
	_campo_nome.text = str(a[0])
	_campo_senha.text = str(a[1])
	_campo_pin.text = str(a[2])
	_validar_campos()
	_publicar()


## O estado da entrada para a porta HTML (só na web, com a porta presente).
func estado_entrada() -> Dictionary:
	var vista := "formulario"
	if Rede.a_ligar():
		vista = "ligando"
	elif Rede.na_mesa():
		vista = "na_mesa"
	return {
		"vista": vista,
		"texto": _estado.text,
		"aviso": _aviso.text,
		"modo_mestre": _modo_mestre,
		"papel": Rede.papel,
		"dicas": {
			"nome": ValidarEntrada.dica_nome(_campo_nome.text),
			"senha": ValidarEntrada.dica_senha(_campo_senha.text),
			"pin": ValidarEntrada.dica_pin(_campo_pin.text),
		},
	}


func _publicar() -> void:
	if _html and not _saindo:
		EntradaWeb.estado(estado_entrada())


func _focar_nome() -> void:
	if is_instance_valid(_campo_nome) and _campo_nome.is_visible_in_tree() and _campo_nome.editable:
		_campo_nome.grab_focus()


# ---------------------------------------------------------------- montagem

func _montar() -> void:
	var painel_sb := StyleBoxFlat.new()
	painel_sb.bg_color = Apresentacao.COR_PAINEL
	painel_sb.set_corner_radius_all(14)
	painel_sb.set_content_margin_all(24)
	_tema.set_stylebox("panel", "PanelContainer", painel_sb)
	_tema.set_color("font_color", "Label", Apresentacao.COR_TEXTO)
	_tema.set_color("font_color", "Button", Apresentacao.COR_TEXTO)
	theme = _tema

	var fundo := ColorRect.new()
	fundo.color = Apresentacao.COR_FUNDO
	fundo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fundo)
	fundo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var centro := CenterContainer.new()
	add_child(centro)
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_painel = PanelContainer.new()
	centro.add_child(_painel)
	var caixa := VBoxContainer.new()
	caixa.add_theme_constant_override("separation", 14)
	_painel.add_child(caixa)

	_titulo = Label.new()
	_titulo.text = "Assimilação"
	_titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caixa.add_child(_titulo)

	_estado = _rotulo_quebrado()
	caixa.add_child(_estado)
	_aviso = _rotulo_quebrado()
	_aviso.add_theme_color_override("font_color", Apresentacao.COR_AVISO)
	caixa.add_child(_aviso)

	# Jogadora: nome da personagem + senha simples.
	_caixa_jogadora = VBoxContainer.new()
	_caixa_jogadora.add_theme_constant_override("separation", 12)
	caixa.add_child(_caixa_jogadora)
	_campo_nome = LineEdit.new()
	_campo_nome.placeholder_text = "Nome da personagem"
	_campo_nome.text_changed.connect(_ao_campo_mudou)
	_caixa_jogadora.add_child(_campo_nome)
	_dica_nome = _rotulo_dica()
	_caixa_jogadora.add_child(_dica_nome)
	_campo_senha = LineEdit.new()
	_campo_senha.placeholder_text = "Senha"
	_campo_senha.secret = true
	_campo_senha.text_submitted.connect(_ao_enviar_senha)
	_campo_senha.text_changed.connect(_ao_campo_mudou)
	_caixa_jogadora.add_child(_campo_senha)
	_dica_senha = _rotulo_dica()
	_caixa_jogadora.add_child(_dica_senha)
	_b_entrar = Button.new()
	_b_entrar.text = "Entrar"
	_b_entrar.pressed.connect(_ao_entrar)
	_caixa_jogadora.add_child(_b_entrar)
	var b_sou_mestre := Button.new()
	b_sou_mestre.text = "Sou o Mestre"
	b_sou_mestre.flat = true
	b_sou_mestre.pressed.connect(_alternar_mestre.bind(true))
	_caixa_jogadora.add_child(b_sou_mestre)

	# Mestre: PIN (o servidor exige 6 dígitos ou mais e trava as tentativas, E-P9).
	_caixa_mestre = VBoxContainer.new()
	_caixa_mestre.add_theme_constant_override("separation", 12)
	caixa.add_child(_caixa_mestre)
	_campo_pin = LineEdit.new()
	_campo_pin.placeholder_text = "PIN do Mestre"
	_campo_pin.secret = true
	_campo_pin.text_submitted.connect(_ao_enviar_pin)
	_campo_pin.text_changed.connect(_ao_campo_mudou)
	_caixa_mestre.add_child(_campo_pin)
	_dica_pin = _rotulo_dica()
	_caixa_mestre.add_child(_dica_pin)
	_b_mestre = Button.new()
	_b_mestre.text = "Entrar como Mestre"
	_b_mestre.pressed.connect(_ao_entrar_mestre)
	_caixa_mestre.add_child(_b_mestre)
	var b_voltar := Button.new()
	b_voltar.text = "Voltar"
	b_voltar.flat = true
	b_voltar.pressed.connect(_alternar_mestre.bind(false))
	_caixa_mestre.add_child(b_voltar)

	# Já na mesa, à espera do Mestre.
	_caixa_espera = VBoxContainer.new()
	caixa.add_child(_caixa_espera)
	var b_sair := Button.new()
	b_sair.text = "Sair desta mesa"
	b_sair.flat = true
	b_sair.pressed.connect(_ao_sair)
	_caixa_espera.add_child(b_sair)

	# Fora da web: o endereço do servidor é editável.
	if not OS.has_feature("web"):
		_caixa_servidor = HBoxContainer.new()
		_caixa_servidor.add_theme_constant_override("separation", 10)
		caixa.add_child(_caixa_servidor)
		var l := Label.new()
		l.text = "Servidor"
		_caixa_servidor.add_child(l)
		_campo_host = LineEdit.new()
		_campo_host.text = Rede.host_configurado()
		_campo_host.placeholder_text = "IP:porta"
		_campo_host.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_caixa_servidor.add_child(_campo_host)
		var b_usar := Button.new()
		b_usar.text = "Usar"
		b_usar.pressed.connect(_ao_usar_servidor)
		_caixa_servidor.add_child(b_usar)


## A dica curta debaixo de um campo (ordem 34, N26-2): só aparece enquanto o campo está fora.
func _rotulo_dica() -> Label:
	var l := Label.new()
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_color_override("font_color", COR_FORA)
	l.visible = false
	return l


## Ordem 34 (N26-2): enquanto um campo estiver fora, o botão de entrar fica inactivo, o campo fica marcado e a dica
## aparece debaixo dele, enquanto ela escreve. Campo fora = 0 mensagens de rede, 0 tentativas gastas.
func _validar_campos() -> void:
	var d_nome := ValidarEntrada.dica_nome(_campo_nome.text)
	var d_senha := ValidarEntrada.dica_senha(_campo_senha.text)
	var d_pin := ValidarEntrada.dica_pin(_campo_pin.text)
	_marcar(_campo_nome, _dica_nome, d_nome)
	_marcar(_campo_senha, _dica_senha, d_senha)
	_marcar(_campo_pin, _dica_pin, d_pin)
	_b_entrar.disabled = d_nome != "" or d_senha != ""
	_b_mestre.disabled = d_pin != ""


func _marcar(campo: LineEdit, dica: Label, texto: String) -> void:
	dica.text = texto
	dica.visible = texto != ""
	if texto != "":
		if _sb_fora == null:
			_sb_fora = StyleBoxFlat.new()
			_sb_fora.bg_color = Apresentacao.COR_FUNDO_FORA
			_sb_fora.border_color = COR_FORA
			_sb_fora.set_border_width_all(2)
			_sb_fora.set_corner_radius_all(4)
			_sb_fora.set_content_margin_all(6)
		campo.add_theme_stylebox_override("normal", _sb_fora)
		campo.add_theme_stylebox_override("focus", _sb_fora)
	else:
		campo.remove_theme_stylebox_override("normal")
		campo.remove_theme_stylebox_override("focus")


func _ao_campo_mudou(_t: String) -> void:
	_validar_campos()


func _rotulo_quebrado() -> Label:
	var l := Label.new()
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


func _ao_redimensionar() -> void:
	var janela := Vector2(get_window().size)
	var escala := minf(janela.x / LARGURA_BASE, janela.y / ALTURA_BASE)
	if escala <= 0.0:
		escala = 1.0
	# canvas_items + expand: 1 unidade = `escala` px reais. Garante ≥ 13 px reais.
	_fonte = maxi(FONTE_BASE, ceili(FONTE_MIN_PX_REAIS / escala))
	_tema.default_font_size = _fonte
	_titulo.add_theme_font_size_override("font_size", _fonte * 2)
	_painel.custom_minimum_size = Vector2(float(_fonte) * 18.0, 0.0)


# ---------------------------------------------------------------- estado da tela

func _atualizar() -> void:
	var na_mesa: bool = Rede.na_mesa()
	var ligando: bool = Rede.a_ligar()
	var formulario := not na_mesa and not ligando
	_caixa_espera.visible = na_mesa and Rede.papel == "jogadora"
	_caixa_jogadora.visible = formulario and not _modo_mestre
	_caixa_mestre.visible = formulario and _modo_mestre
	if _caixa_servidor != null:
		_caixa_servidor.visible = formulario
	if ligando:
		_estado.text = "A conexão caiu. Voltando à mesa..." if Rede.ja_esteve_na_mesa() else "Conectando à mesa..."
	elif na_mesa:
		_estado.text = "A mesa está em pausa. O Mestre já volta." if Estado.pausada else "Esperando o Mestre começar..."
	elif _modo_mestre:
		_estado.text = "Entre com o PIN do Mestre."
	else:
		_estado.text = "Entre com o nome da sua personagem e a senha."
	_validar_campos()
	_publicar()


func _verificar_fase() -> void:
	if _saindo or not Rede.na_mesa():
		return
	if Rede.papel == "mestre":
		_ir(CENA_MESTRE)
		return
	if Estado.tem_snapshot and (Estado.fase == "combate" or Estado.fase == "fim"):
		_ir(CENA_ARENA)


func _ir(cena: String) -> void:
	if _saindo:
		return
	_saindo = true
	get_tree().change_scene_to_file.call_deferred(cena)


# ---------------------------------------------------------------- sinais

func _ao_ligacao(_e: int) -> void:
	_atualizar()


func _ao_fase(_f: String) -> void:
	_verificar_fase()


func _ao_pausa(_p: bool) -> void:
	_atualizar()


func _ao_boas_vindas(_msg: Dictionary) -> void:
	_aviso.text = ""
	_atualizar()
	_verificar_fase()


func _ao_precisa_entrar(motivo: String) -> void:
	if motivo == "token" or motivo == "outro_aparelho" or motivo == "nome" or motivo == "pin":
		_aviso.text = FRASES[motivo]
	elif motivo != "" and _aviso.text == "":
		_aviso.text = str(FRASES.get(motivo, ""))
	if Rede.papel == "mestre" and motivo != "outro_aparelho":
		_modo_mestre = true
	_atualizar()


## ERRO do servidor na entrada: mostra a frase dele (ex.: "Não foi possível entrar.").
func _ao_entrada_recusada(codigo: String, texto: String) -> void:
	_aviso.text = texto if texto != "" else str(FRASES.get(codigo, FRASES["senha"]))
	_atualizar()


func _ao_erro(codigo: String, _texto: String) -> void:
	if codigo == "versao":
		_aviso.text = "Há uma versão nova do jogo. Atualize a página."
		_publicar()
	# Os outros erros não aparecem: nada técnico na tela.


func _alternar_mestre(ligado: bool) -> void:
	_modo_mestre = ligado
	_aviso.text = ""
	_atualizar()


func _ao_enviar_senha(_t: String) -> void:
	_ao_entrar()


func _ao_enviar_pin(_t: String) -> void:
	_ao_entrar_mestre()


func _ao_entrar() -> void:
	_validar_campos()
	if _b_entrar.disabled:
		return  # ordem 34 (N26-2): campo fora não sai do aparelho (o Enter não fura o botão inactivo)
	_aviso.text = ""
	Rede.entrar(_campo_nome.text, _campo_senha.text)
	_campo_senha.text = ""
	_atualizar()


func _ao_entrar_mestre() -> void:
	_validar_campos()
	if _b_mestre.disabled:
		return  # ordem 34 (N26-2)
	_aviso.text = ""
	Rede.entrar_mestre(_campo_pin.text)
	_campo_pin.text = ""  # o PIN nunca fica na tela nem no disco
	_atualizar()


func _ao_usar_servidor() -> void:
	if _campo_host == null:
		return
	Rede.definir_servidor(_campo_host.text)
	_aviso.text = "Endereço guardado."


func _ao_sair() -> void:
	Rede.sair()
	_atualizar()
