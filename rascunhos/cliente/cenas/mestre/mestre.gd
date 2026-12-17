extends Control
## Ecrã do Mestre (JV3.1 — desenho aprovado com emendas pelo Muse, CM-000009, 08/11/2026). I0004.
##
## - Só abre para o lugar do Mestre: noutro papel recusa, escreve no registo e volta ao lobby.
## - À esquerda a arena 3D (arena_mestre.gd, num SubViewport); à direita a folha do Mestre, a toda a
##   altura, em duas colunas: coluna 1 FIXA (o cartão activo e os botões, a fila, a sala, os alertas) e
##   coluna 2 com abas que rolam por dentro (Figuras, Agir, Mesa, Ambiente, Registo, Sala). Cabe a
##   844×390 e a 780×360, com letra de 13 px reais ou mais (testes/medir_mestre.gd).
## - Nada se decide por tempo: os botões só mandam comandos quando o Mestre toca neles.
## - Palavras: cenas/mestre/textos_mestre.gd (as do site e a regra da casa; emenda 1).
## - «Terminar batalha» e «Recomeçar» (N4, palavra do Mestre de 08/11, como no site): aba Sala, com segundo toque;
##   MASTER_SUPERVISOR terminar/recomecar.
## - §12 do desenho: arena 3D, aba Mesa (lobby e colocar), «Voltar até aqui» (L8) e aba Agir (jogar a
##   criatura à mão). «Escolher outra» no cartão de IA fica desligado (ver aba_agir.gd).
## - Ordem 13 (dívida E1): a aba Ambiente manda no clima (a chuva), na hora e nos raios, e tem o «⚡ Raio agora»
##   (MASTER_AMBIENTE). O raio e o fogo narram-se aqui, com os números, e ficam no registo; a Party vê o fogo
##   e o raio, nunca o painel, o combustível nem os dados.
## - Ordem 13 (parte D): o «Exportar registo» leva também a narração deste ecrã (Modelo.conteudo_export).

const Textos := preload("res://cenas/mestre/textos_mestre.gd")
const Modelo := preload("res://cenas/mestre/modelo_mestre.gd")
const ArenaMestre := preload("res://cenas/mestre/arena_mestre.gd")
const ControlosLivre := preload("res://cenas/mestre/controlos_camara_livre.gd")
const AbaRegisto := preload("res://cenas/mestre/aba_registo.gd")
const AbaMesa := preload("res://cenas/mestre/aba_mesa.gd")
const AbaAgir := preload("res://cenas/mestre/aba_agir.gd")
## Ordem HUD: a caixa da ordem de turnos (dois modos do Mestre) e os retratos dos próprios modelos.
const OrdemTurnos := preload("res://hud/ordem_turnos.gd")
const CaixaOrdem := preload("res://hud/caixa_ordem.gd")
const Retratos := preload("res://hud/retratos.gd")
const NomesSemSobrepor := preload("res://cenas/comum/nomes_sem_sobrepor.gd")
const CAIXA_LIGADA := "Caixa da ordem: ligada"
const CAIXA_DESLIGADA := "Caixa da ordem: desligada"
## Ordem 52: a escolha do perfil gráfico das definições — a MESMA da ⚙ da jogadora (o mesmo ficheiro, a mesma chave,
## o mesmo seletor «Gráficos»).
const EscolhaPerfil := preload("res://arte/perfis/escolha_perfil.gd")

const CENA_LOBBY := "res://cenas/lobby/lobby.tscn"
## ORDEM DADOS DE APRESENTAÇÃO: os tamanhos de apresentação vêm da tabela única.
const Apresentacao := preload("res://dados/apresentacao.gd")
const LARGURA_BASE := Apresentacao.LARGURA_BASE
const ALTURA_BASE := Apresentacao.ALTURA_BASE
const FONTE_BASE := Apresentacao.FONTE_BASE
const FONTE_MIN_PX_REAIS := Apresentacao.FONTE_MIN_PX_REAIS
const FRACAO_TABULEIRO := 0.55
const LINHAS_CARTAO := 6
const LINHAS_TITULO := 2
## ORDEM-D-AUD-16-SEGUIMENTO-B (B-2): o rótulo dos alertas — a linha «Alertas: N» e até 5 do texto do último.
const LINHAS_ALERTA := 6
## ORDEM-D-AUD-16-SEGUIMENTO-B (B-1): o rótulo da ligação. Eram 2: as frases da espera e da versão precisam de 3 na
## coluna estreita (ficavam cortadas).
const LINHAS_LIGACAO := 4
const ARQ_CFG := "user://mestre.cfg"
const ESPERA_VISTA_S := 0.25
## Ordem 49 (A): o tecto da nova tentativa do pedido da vista — 40 pedidos que não saem, de ESPERA_VISTA_S em
## ESPERA_VISTA_S (40 × 0,25 s = 10 s). Chega para o limite de 10 envios/s do aparelho (a janela é de 1 s); a ligação
## que cai e volta arma um pedido novo (`_ao_ligacao`), com a conta do zero.
const TENTATIVAS_VISTA_MAX := 40
## O nome da falha ao fim do tecto (vai ao registo do Godot; o alerta do Mestre é Textos.ALERTA["vista_sem_pedido"]).
const FALHA_VISTA := "vista_sem_pedido"

## ORDEM CORRECÇÃO DO ECRÃ DO MESTRE NA WEB (F1, 28/11/2026). Num celular em retrato (web), o ecrã nascia numa faixa de
## ~197 de 360 px CSS com letra de 4–5 px: o mínimo de 13 px era contado em px de APARELHO (DPR 3 → 4,3 px CSS) e a
## folha ficava ao lado do tabuleiro. Só na web e só em retrato: a letra e os toques contam-se em px CSS e a folha
## passa para baixo do tabuleiro, a toda a largura. Paisagem, Windows, Android e os testes sem cabeça ficam iguais.
## A letra de base (px CSS) do ecrã do Mestre em retrato na web.
const RETRATO_TEXTO_CSS := 15.0
## O mínimo de qualquer texto do ecrã do Mestre em retrato na web (px CSS) — o critério da ordem.
const RETRATO_TEXTO_MIN_CSS := 13.0
## A área de toque mínima (px CSS) dos botões, abas e campos em retrato na web — o critério da ordem.
const RETRATO_TOQUE_CSS := 44.0
## A parte de cima do ecrã que fica para o tabuleiro em retrato (a folha fica com o resto, a toda a largura).
const RETRATO_FRACAO_TABULEIRO := 0.36
## Em retrato a folha é ~3× mais larga do que a coluna 1 de 14 letras: o mesmo texto cabe em menos linhas.
const RETRATO_LINHAS_TITULO := 1
const RETRATO_LINHAS_CARTAO := 3
const RETRATO_LINHAS_ALERTA := 3
const RETRATO_LINHAS_LIGACAO := 2

## Ficou recusado (papel que não é o do Mestre). Os testes lêem-no.
var recusado := false
## Por onde saem os comandos: (tipo, campos, revision) -> id. Os testes trocam-no por uma captura.
var enviar_fn: Callable
## Pedido da MASTER_VIEW (os testes trocam-no).
var pedir_vista_fn: Callable
## Pesquisa de fichas, MASTER_SEARCH (os testes trocam-no).
var pesquisar_fn: Callable
## Ordem 29 (V25): RECEIPT_QUERY com os ids dos comandos em voo, ao voltar à mesa (os testes trocam-no).
var consultar_fn: Callable
## Ordem 34 (N32-1): a confirmação dos alertas por id, MASTER_ALERTA_ACK (os testes trocam-no): (ids, perdidos).
var confirmar_alertas_fn: Callable

var vista: Dictionary = {}
var cartao: Dictionary = {}
var alertas: Array[String] = []
## Ordem 12 (caída atingida): o estadoMorte que este ecrã já viu, por figura (vista + eventos entre vistas), para
## comparar com o que o `ataque` traz; e o que já se narrou ao Mestre (frase + linha do registo).
var mortes: Dictionary = {}
var narracao: Array[String] = []
var som_ligado := true
## Ordem 49 (A): a falha nomeada do pedido da vista (FALHA_VISTA) ao fim do tecto, ou "" (os testes lêem-na). Limpa-se
## quando um pedido sai e quando a conta recomeça.
var falha_vista := ""

## O aviso da primeira entrada já foi visto nesta execução (vale também quando não se escreve em disco).
static var _aviso_visto_sessao := false

var _fonte := FONTE_BASE
var _escala := 1.0
## F1: o devicePixelRatio da página (só na web; 0 = fora da web). Os testes sem cabeça põem-no para simular a web.
var dpr_web := 0.0
## F1: o ecrã está no arranjo de retrato da web (os testes lêem-no).
var retrato_web := false
## ORDEM PAISAGEM (29/11/2026): o ecrã está no arranjo da web (letra e toque em px CSS), em retrato OU em paisagem.
var web_css := false
## F1: px CSS por unidade do ecrã (só com dpr_web > 0).
var _px_css := 0.0
var _ultima_medida_impressa := ""
var _ultimas_abas_impressas := ""
var _tema := Theme.new()
var _encolhida := false
var _em_voo := {}  # id do comando -> true
var _armado := ""  # acção à espera do segundo toque
var _espera_vista := -1.0
## Ordem 49 (A): pedidos da vista que não saíram, seguidos, desde o último pedido novo (o tecto é TENTATIVAS_VISTA_MAX).
var _vista_nao_saiu := 0
var _repassar := false
## FU-1 volta 2 (29/11/2026): em retrato na web, a altura (unidades) da faixa no topo da folha onde fica a caixa da
## ordem (0 = caixa apagada). A caixa saiu de cima do tabuleiro: as figuras e os nomes ficam com o tabuleiro todo.
var _reserva_caixa := 0.0
var _doca_sem_cartao := false
var _relogio_medida := 0.0
## ORDEM-D-AUD-14-LARGURA: o mínimo da barra das abas com que a folha foi medida da última vez (-1 = ainda não medida).
## A barra só sabe a letra nova um pouco depois de o tema mudar; quando o mínimo dela muda, a folha volta a medir-se.
var _abas_medidas := -1.0
var _remedir_pendente := false

var _tabuleiro: SubViewportContainer
var _arena: ArenaMestre
## Decisão 10 (ordem 6; site REF_29): os controlos da câmara livre, por cima do tabuleiro. Só aqui.
var _livre: ControlosLivre
var _aba_registo: AbaRegisto
var _aba_mesa: AbaMesa
var _aba_agir: AbaAgir
## D-AUD-01-CORRECCOES: a ficha do «Colocar» que o «Mover» desarmou. Só vale enquanto esse «Mover» estiver armado:
## o «Cancelar» gasta-a (cancelou_mover) e qualquer outro desarme apaga-a (desarmou_mover, D-AUD-01-CORRECCOES-2).
var _colocar_guardado := ""
var _folha: PanelContainer
## F1: BoxContainer (horizontal como antes; vertical só no retrato da web — o HBoxContainer não deixa mudar).
var _colunas: BoxContainer
var _col1: VBoxContainer
## ORDEM PAISAGEM (29/11/2026): em paisagem na web a coluna 1 vive dentro disto (rola por dentro quando um cartão não
## cabe nos 360 px CSS de altura); fora da paisagem da web a coluna 1 volta a ser filha directa das colunas.
var _rolar_col1: ScrollContainer
var _titulo_cartao: Label
var _texto_cartao: Label
var _caixa_botoes: VBoxContainer
## Doca do cartão: altura FIXA e corta o que sobra, para os botões nunca mexerem (F5-MESTRE-01).
var _doca: Control
var _botoes: Array[Button] = []
var _fila: Label
var _sala: Label
var _alerta: Label
## ORDEM-D-AUD-16-SEGUIMENTO: o estado da ligação até ao primeiro WELCOME («A ligar à mesa…»). No arranque directo o
## ecrã abre com a Rede ainda a ligar; sem isto, com o servidor fora do ar, o Mestre via o painel parado e calado.
var _ligacao: Label
var _encolher: Button
var _abas: TabContainer
var _lista_figuras: VBoxContainer
var _lista_ambiente: VBoxContainer
## Ordem 13: os controlos do painel Ambiente.
var _botoes_clima: Dictionary = {}  # clima -> Button
var _raios: Button
var _raio_agora: Button
## Os eventos do ambiente já narrados (seq), para o mesmo evento repetido no fio não narrar duas vezes.
var _amb_narrados := {}
## Ordem 14: a falha crítica de um monstro à espera do evento seguinte (a `desgraca` que a fecha, ou nenhuma).
var _falha_pendente: Dictionary = {}
## Os `ataque` falhados já narrados (seq), para o mesmo evento repetido no fio não narrar duas vezes.
var _falhas_narradas := {}
var _pausar: Button
var _terminar: Button
var _recomecar: Button
## N4: o botão de fim à espera do segundo toque ("terminar", "recomecar" ou "").
var armado_fim := ""
## Ordem 8 (item 8): a escala que o Mestre está a escolher (m por casa) e o segundo toque do «Mudar a escala».
## Ordem 11 (paridade P8a, REF_36 do site): só valem 1 / 1,5 / 2 m por casa; os botões − e + andam nesta lista e
## param nas pontas (o servidor recusa qualquer outro valor).
const ESCALAS := Apresentacao.ESCALAS_CASA_M  # Ordem ESCALA: a lista vive na tabela (DADOS), não aqui
var escala_nova := 0.0
var armado_escala := false
var _escala_rotulo: Label
var _escala_valor: Label
var _escala_menos: Button
var _escala_mais: Button
var _escala_mudar: Button
var _continuar: Button
var _atualizar: Button
var _som: Button
## Ordem 52: a linha «Gráficos» da aba Sala (Baixo / Médio / Alto). Sem escolha guardada, nenhum item marcado.
var _graficos: OptionButton
var _escolha: PanelContainer
## Ordem HUD: a ordem (modelo), a caixa no tabuleiro e o interruptor dela na aba Sala.
var ordem_turnos := OrdemTurnos.new()
var caixa_ligada := true
var _caixa: CaixaOrdem
## Ordem CAIXA-PERSISTENTE: o id do último MASTER_SUPERVISOR op 'caixa' que mandámos. Enquanto ele está em voo, a escolha
## que o Mestre acabou de fazer manda sobre a da vista (que pode ser de antes dela); depois, manda a do servidor.
var _caixa_cmd := ""
var _retratos: Retratos
var _b_caixa: Button
var _lista_escolha: VBoxContainer
var _aviso_primeira: PanelContainer
## FU-1 volta 2 (29/11/2026): o indicador dos nomes de figuras escondidos por não caberem entre as caixas do ecrã (em
## retrato na web). Nunca se esconde um nome em silêncio: com 1 ou mais escondidos, isto vê-se no canto de cima, à
## direita, do tabuleiro (ou no sítio livre mais perto dele, se ali houver um controlo: `_sitio_aviso_nomes`) e diz quantos.
var _aviso_nomes: PanelContainer
var _aviso_nomes_texto: Label
## FU-1 volta 2 (retoma): o indicador conta os nomes escondidos por uma caixa E os das figuras que a câmara não apanha.
const AVISO_NOMES_1 := "+1 nome oculto"
const AVISO_NOMES_N := "+%d nomes ocultos"
## Ordem 34 (N32-1): o bloco dos avisos de quando o Mestre estava fora (um bloco, um toque para fechar).
var _bloco_avisos: PanelContainer
var _bloco_rolar: ScrollContainer
var _bloco_texto: Label
var _bloco_fechar: Button


func _ready() -> void:
	if Rede.papel != "mestre":
		recusar("papel «%s»" % Rede.papel)
		return
	if not enviar_fn.is_valid():
		enviar_fn = Callable(Rede, "enviar_mestre")
	if not pedir_vista_fn.is_valid():
		pedir_vista_fn = Callable(Rede, "pedir_vista_mestre")
	if not pesquisar_fn.is_valid():
		pesquisar_fn = Callable(Rede, "pesquisar_fichas")
	if not consultar_fn.is_valid():
		consultar_fn = Callable(Rede, "consultar_recibos")
	if not confirmar_alertas_fn.is_valid():
		confirmar_alertas_fn = Callable(Rede, "confirmar_alertas")
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = _tema
	_montar()
	_aplicar_perfil_escolhido()  # Ordem 52: só se o Mestre já escolheu um perfil nas definições
	Rede.mestre_recebido.connect(_ao_mestre)
	Rede.comando_respondido.connect(_ao_resposta)
	Rede.evento_recebido.connect(_ao_evento)
	Rede.sala_pausada.connect(_ao_pausa)
	Rede.sala_retomada.connect(_ao_retomada)
	Rede.ligacao_mudou.connect(_ao_ligacao)
	Rede.precisa_entrar.connect(_ao_precisa_entrar)
	Rede.erro_recebido.connect(_ao_erro)  # ORDEM-D-AUD-16-SEGUIMENTO-B (B-1): a PARADA por versão não fica calada
	Estado.opcoes_mudaram.connect(func(): _aba_agir.atualizar())
	get_viewport().size_changed.connect(_ao_redimensionar)
	_ler_dpr_web()
	# F1: os botões que nascem depois (listas das abas, «Escolher outra») também ficam do tamanho do dedo em retrato.
	get_tree().node_added.connect(_ao_no_novo)
	_ao_redimensionar()
	if not Rede.ultima_vista_mestre.is_empty():
		aplicar_vista(Rede.ultima_vista_mestre)
	if not Rede.cartao_ativo.is_empty():
		aplicar_cartao(Rede.cartao_ativo)
	_mostrar_aviso_se_preciso()
	_mostrar_ligacao()  # a Rede pode já estar a ligar (arranque directo): o sinal disso foi antes desta cena
	if is_inside_tree() and get_tree().current_scene == self and abre_sem_saida(Rede.estado_ligacao, Rede.motivo_parada):
		# ORDEM-D-AUD-16-SEGUIMENTO-B (B-1): desligada (ex.: a guarda da rede local do Android, antes desta cena) ou
		# parada por outro aparelho, a Rede já pediu a entrada antes de a cena existir e ninguém a ouviu: o lobby
		# pede-a (e mostra o motivo, Rede.motivo_entrada). Nos testes de ecrã a cena não é a principal: não sai.
		print("ecrã do Mestre aberto sem ligação (estado %d): para o lobby" % Rede.estado_ligacao)
		get_tree().change_scene_to_file.call_deferred(CENA_LOBBY)
		return
	_pedir_vista_agora()


## Defesa da privacidade (desenho §7 b): fora do lugar do Mestre esta cena não mostra nada.
func recusar(porque: String) -> void:
	recusado = true
	print("ecrã do Mestre recusado: %s" % porque)
	for n in get_children():
		n.queue_free()
	if is_inside_tree() and get_tree().current_scene == self:
		get_tree().change_scene_to_file.call_deferred(CENA_LOBBY)
	else:
		queue_free.call_deferred()


func _process(delta: float) -> void:
	if _espera_vista >= 0.0:
		_espera_vista -= delta
		if _espera_vista < 0.0:
			_tentar_vista()
	_dar_caixas_aos_nomes()
	_contar_camara_parada()
	# FU-1 volta 2: na web em retrato, a medida volta a imprimir-se a cada segundo se mudou (a pinça e o arrasto da
	# câmara mudam os nomes sem nenhum evento do ecrã): cada foto da prova tem a medida dela na consola.
	if web_css and OS.has_feature("web"):
		_relogio_medida += delta
		# FU-1 VOLTA 3 (F6): enquanto o ecrã não assenta, a medida sai a cada 0,25 s (a prova web guarda-as todas como o
		# rasto da transitória, até à medida assente que vale); assente, a cada segundo, como antes.
		if _relogio_medida >= (1.0 if ecra_assente() else 0.25):
			_relogio_medida = 0.0
			_imprimir_medida()


## ORDEM PAISAGEM (29/11/2026): o ecrã está ASSENTE quando nada do que a medida dos nomes usa mexe há QUADROS_ASSENTE
## quadros: a câmara à vista (posição, rotação, `h_offset`/`v_offset` — o reenquadramento das figuras mexe nestes sem
## mover a câmara), o tamanho do tabuleiro e a posição/desvio de cada nome (1 mm / 1e-4 / 0,5 px). A medida da consola
## diz-o («assente=sim/nao»): a prova web mede cada estado no ecrã assente. No SwiftShader do CI um quadro pode levar
## segundos, e nenhuma espera por tempo chegava (o CI de a3dac82 leu «abas escondidas» a meio do reenquadramento:
## 19,81 px fora e 2/3; a medida seguinte, 7,6 s depois, dava 3/3 e 0,00).
const QUADROS_ASSENTE := 10
var _assinatura_ultima: Array = []
var _quadros_parada := 0


func _contar_camara_parada() -> void:
	var cam := _arena.get_viewport().get_camera_3d() if _arena != null and _arena.is_inside_tree() else null
	if cam == null or _tabuleiro == null:
		return
	var t := cam.global_transform
	var a: Array = [t.origin, t.basis.x, t.basis.y, t.basis.z, Vector2(cam.h_offset, cam.v_offset), _tabuleiro.size]
	for no in _arena._nos.values():
		var l := (no as Node).get_node_or_null("Rotulo") as Label3D if is_instance_valid(no) else null
		if l != null:
			a.append(Vector3(l.offset.x, l.offset.y, l.position.y * 1000.0))
			a.append(l.visible)
	var igual := a.size() == _assinatura_ultima.size()
	if igual:
		for i in a.size():
			var x = a[i]
			var y = _assinatura_ultima[i]
			if x is bool:
				igual = igual and x == y
			elif i == 0:
				igual = igual and (x as Vector3).distance_to(y) < 0.001
			elif x is Vector3:
				igual = igual and (x as Vector3).distance_to(y) < (0.0001 if i <= 3 else 0.5)
			else:
				igual = igual and (x as Vector2).distance_to(y) < (0.0001 if i == 4 else 0.5)
			if not igual:
				break
	_quadros_parada = _quadros_parada + 1 if igual else 0
	_assinatura_ultima = a


func ecra_assente() -> bool:
	return _quadros_parada >= QUADROS_ASSENTE


## Ordem 35 (trabalho 2): o pedido que não saiu (`false`: o limite de 10 envios/s do aparelho, ou fora da mesa) volta
## a ser feito daqui a ESPERA_VISTA_S, até sair. Antes perdia-se calado: depois de uma rajada de toques (ex.: o
## «Voltar até aqui» logo a seguir a «Confirmar»), a vista ficava a do instante antigo até chegar outro evento.
## Quem não diz (`null`, as funções dos testes de ecrã) conta como saído.
## Ordem 49 (A): com tecto. Ao fim de TENTATIVAS_VISTA_MAX pedidos que não saem, seguidos, pára e nomeia a falha
## (`falha_vista`, o alerta uma vez e uma linha no registo do Godot) em vez de tentar para sempre. Só recomeçam a
## conta o abrir, o «Atualizar» e a ligação que volta à mesa; um evento ou recibo arma o pedido mas não a recomeça
## (senão um fluxo de eventos com o pedido sempre a falhar voltava a ser um ciclo sem fim): depois do tecto, cada
## evento dá-lhe uma tentativa, sem alerta novo.
func _pedir_vista_agora() -> void:
	_recomecar_conta_vista()
	_tentar_vista()


func _recomecar_conta_vista() -> void:
	_vista_nao_saiu = 0
	falha_vista = ""


func _pedir_vista_em_breve() -> void:
	if _espera_vista < 0.0:
		_espera_vista = ESPERA_VISTA_S


func _tentar_vista() -> void:
	if pedir_vista_fn.call() != false:
		_vista_nao_saiu = 0
		falha_vista = ""
		return
	if vista_espera_pela_ligacao():
		# ORDEM-D-AUD-16-SEGUIMENTO-B (B-2): fora da mesa por a ligação estar a abrir (ou parada) o pedido não pode
		# sair, e o «Atualizar» também não ajuda. Não se conta para o tecto nem se alerta: o rótulo da ligação já diz
		# a causa. O pedido fica parado; a ligação que chega à mesa arma um novo, com a conta do zero (`_ao_ligacao`).
		_espera_vista = -1.0
		_vista_nao_saiu = 0
		return
	_vista_nao_saiu += 1
	if _vista_nao_saiu < TENTATIVAS_VISTA_MAX:
		_pedir_vista_em_breve()
		return
	_espera_vista = -1.0
	if falha_vista != "":
		return  # já nomeada neste episódio
	falha_vista = FALHA_VISTA
	push_warning("MASTER_VIEW: %s — o pedido não saiu %d vezes seguidas (%.0f s); parei" % [FALHA_VISTA,
		_vista_nao_saiu, TENTATIVAS_VISTA_MAX * ESPERA_VISTA_S])
	_juntar_alerta(Textos.ALERTA[FALHA_VISTA] % TENTATIVAS_VISTA_MAX)


# ---------------------------------------------------------------- entrada

## N4: «Terminar batalha» (só em combate), com segundo toque «Sim, terminar», como no site.
func pedir_terminar() -> void:
	if str(vista.get("fase", "")) != "combate":
		return
	if armado_fim != "terminar":
		armado_fim = "terminar"
		_desenhar_fim()
		return
	armado_fim = ""
	_enviar("MASTER_SUPERVISOR", {"op": "terminar"})
	_desenhar_fim()


## N4: «Recomeçar» (a mesma batalha do zero; em combate ou depois do fim), com segundo toque.
func pedir_recomecar() -> void:
	var fase := str(vista.get("fase", ""))
	if fase != "combate" and fase != "fim":
		return
	if armado_fim != "recomecar":
		armado_fim = "recomecar"
		_desenhar_fim()
		return
	armado_fim = ""
	_enviar("MASTER_SUPERVISOR", {"op": "recomecar"})
	_desenhar_fim()


## Ordem 8 (item 8): a escala que vale agora (mapa.casaM da vista; a pré-definida da tabela, 1,5, se ainda não veio).
func escala_atual() -> float:
	var mapa = vista.get("mapa")
	if mapa is Dictionary:
		var c = mapa.get("casaM")
		if (c is float or c is int) and float(c) > 0.0:
			return float(c)
	return Apresentacao.CASA_M


func ajustar_escala(passos: int) -> void:
	escala_nova = ESCALAS[clampi(_indice_escala(escala_nova) + passos, 0, ESCALAS.size() - 1)]
	armado_escala = false
	_desenhar_escala()


## Ordem 8 (item 8): «Mudar a escala» (lobby ou combate), com segundo toque. Sem custo; o servidor é dono da posição.
func pedir_escala() -> void:
	var fase := str(vista.get("fase", ""))
	if fase != "lobby" and fase != "combate":
		return
	if is_equal_approx(escala_nova, escala_atual()):
		return
	if not armado_escala:
		armado_escala = true
		_desenhar_escala()
		return
	armado_escala = false
	_enviar("MASTER_SUPERVISOR", {"op": "escala", "casaM": escala_nova})
	_desenhar_escala()


## O índice, em ESCALAS, do valor que vale mais perto de `v` (um valor de fora cai no mais próximo).
static func _indice_escala(v: float) -> int:
	var melhor := 0
	for i in ESCALAS.size():
		if absf(float(ESCALAS[i]) - v) < absf(float(ESCALAS[melhor]) - v):
			melhor = i
	return melhor


static func _metros(v: float) -> String:
	# «3» e não «3.0»; «1,5» com vírgula (centésimos no máximo).
	var cent := int(roundf(v * 100.0))
	var txt := str(cent / 100)
	var resto := cent % 100
	if resto != 0:
		txt += "," + (str(resto).pad_zeros(2).trim_suffix("0") if resto % 10 == 0 else str(resto).pad_zeros(2))
	return txt


func _desenhar_escala() -> void:
	if _escala_rotulo == null:
		return
	if escala_nova <= 0.0:
		escala_nova = escala_atual()
	var fase := str(vista.get("fase", ""))
	var pode := fase == "lobby" or fase == "combate"
	_escala_rotulo.text = Textos.ESCALA_ATUAL % _metros(escala_atual())
	_escala_valor.text = Textos.ESCALA_NOVA % _metros(escala_nova)
	_escala_menos.disabled = not pode or escala_nova <= float(ESCALAS[0]) + 0.001
	_escala_mais.disabled = not pode or escala_nova >= float(ESCALAS.back()) - 0.001
	_escala_mudar.disabled = not pode or is_equal_approx(escala_nova, escala_atual())
	_escala_mudar.text = (Textos.SIM_MUDAR_ESCALA % _metros(escala_nova)) if armado_escala else Textos.MUDAR_ESCALA


func _desenhar_fim() -> void:
	if _terminar == null:
		return
	var fase := str(vista.get("fase", ""))
	_terminar.disabled = fase != "combate"
	_recomecar.disabled = fase != "combate" and fase != "fim"
	_terminar.text = Textos.SIM_TERMINAR if armado_fim == "terminar" else Textos.TERMINAR_BATALHA
	_recomecar.text = Textos.SIM_RECOMECAR if armado_fim == "recomecar" else Textos.RECOMECAR


func aplicar_vista(msg: Dictionary) -> void:
	_fechar_falha({})  # a vista chega depois dos eventos da transacção: uma falha crítica sem `desgraca` fecha-se aqui
	if vista.is_empty() and OS.has_feature("web"):
		# F2: a prova web do CI espera esta linha para saber que o Mestre entrou pelo PIN e o ecrã dele abriu.
		print("mestre: MASTER_VIEW fase=%s" % str(msg.get("fase", "")))
	vista = msg
	mortes = Modelo.mortes_da_vista(msg)
	_arena.aplicar_vista(msg)
	_desenhar_figuras()
	_desenhar_ambiente()
	ordem_turnos.carregar_do_servidor(msg.get("ordemDinamica"))  # Ordem INICIATIVA NO SERVIDOR: o servidor é o dono
	_carregar_caixa_do_servidor(msg.get("caixaMestre"))  # Ordem CAIXA-PERSISTENTE: a escolha da caixa também
	_desenhar_ordem()
	_aba_registo.atualizar(msg)
	_aba_mesa.atualizar(msg)
	_aba_agir.atualizar(msg)
	_desenhar_fim()
	_avisar_motor_da_vista(msg)  # ordem 22 (N21-1)
	if not armado_escala:
		escala_nova = escala_atual()  # a vista nova manda; uma escolha a meio (armada) fica até ao segundo toque
	_desenhar_escala()
	_desenhar_cartao()
	if _aviso_primeira.visible and str(msg.get("fase", "")) == "combate":
		_aviso_primeira.visible = false  # emenda 2: nunca por cima da batalha


func aplicar_cartao(msg: Dictionary) -> void:
	var mesmo: bool = not cartao.is_empty() and cartao.get("cartaoId") == msg.get("cartaoId")
	cartao = msg
	if not mesmo:
		_armado = ""
		_fechar_escolha()
		_aba_agir.editar("")
		if som_ligado:
			_avisar_cartao()
	_desenhar_cartao()


func _ao_mestre(msg: Dictionary) -> void:
	match str(msg.get("type", "")):
		"MASTER_VIEW":
			aplicar_vista(msg)
		"MASTER_CARD":
			aplicar_cartao(msg)
		"MASTER_ALERTA":
			_receber_alerta(msg)
		"MASTER_ALERTAS":
			_receber_bloco(msg)
		"MASTER_RESULTS":
			_aba_mesa.receber_resultados(msg)
		"MASTER_EXPORT":
			_guardar_export(msg)
		_:
			pass


func _ao_evento(msg: Dictionary) -> void:
	if ordem_turnos.registar_evento(msg):
		_desenhar_ordem()
	_narrar_falha(msg)
	_narrar_caida(msg)
	_narrar_ambiente(msg)
	_avisar_motor(msg)
	_avisar_figuras_bloqueadas(msg)
	if str(msg.get("tipo", "")) == "cartao_fechado":
		var d = msg.get("dados")
		if d is Dictionary and not cartao.is_empty() and d.get("cartaoId") == cartao.get("cartaoId"):
			cartao = {}
			_armado = ""
			_fechar_escolha()
			_aba_agir.editar("")
			_desenhar_cartao()
	_pedir_vista_em_breve()


## Ordem 62: o servidor recusou a mudança de escala (ou o «Recomeçar») porque deixava figuras em casas que o mapa
## bloqueia — a regra da colocação (CASA_BLOQUEADA). O evento `recusa` (só ao Mestre) traz a lista em
## soMestre.figuras; vai aos alertas com o nome, a casa e o motivo de cada figura, como a recusa do pé da Ordem 60, para
## o Mestre saber quem tirar do caminho. O recibo recusado já dá o alerta genérico («O servidor não aceitou…»); este
## diz porquê. Um alerta por evento (o mesmo seq repetido no fio não o repete).
func _avisar_figuras_bloqueadas(msg: Dictionary) -> void:
	if str(msg.get("tipo", "")) != "recusa":
		return
	var d = msg.get("dados")
	var so = d.get("soMestre") if d is Dictionary else null
	var texto := texto_figuras_bloqueadas(so if so is Dictionary else {}, vista)
	var chave := "bloqueadas:seq:" + str(msg.get("seq", ""))
	if texto == "" or _amb_narrados.has(chave):
		return
	_amb_narrados[chave] = true
	_juntar_alerta(texto)


## Ordem 62: o texto do alerta de uma recusa com figuras em casas bloqueadas ("" se a recusa não traz figuras). Os
## nomes vêm da vista (o nome do Mestre); uma figura que a vista ainda não tem fica com o id.
static func texto_figuras_bloqueadas(so: Dictionary, vista_atual: Dictionary) -> String:
	var lista = so.get("figuras")
	if not (lista is Array) or lista.is_empty():
		return ""
	var partes: Array[String] = []
	for e in lista:
		if not (e is Dictionary):
			continue
		var id := str(e.get("figuraId", ""))
		var f: Dictionary = Modelo.figura(vista_atual, id)
		var nome: String = Modelo.nome_mestre(f) if not f.is_empty() else id
		partes.append("«%s» (%d,%d) %s" % [nome if nome != "" else id, int(e.get("x", 0)), int(e.get("y", 0)), str(e.get("motivo", ""))])
	if partes.is_empty():
		return ""
	var chave := "recomeco_bloqueado" if str(so.get("detalhe", "")).begins_with("RECOMECAR") else "escala_bloqueada"
	return Textos.ALERTA[chave] % "; ".join(partes)


## Ordem 21 (N18-2, decisão do Mestre): o servidor restaurou a sala no fim com um motor de outra versão; o «Recomeçar»
## vai ser recusado (17-3). O journal traz o evento `aviso_motor` (só ao Mestre): vai aos alertas.
## Ordem 22 (N21-1, decisão do Mestre): o mesmo aviso vem também na MASTER_VIEW (`avisoMotor`), para o Mestre que entra
## de fresco (sem lastSeq não recebe eventos). Um alerta por par de versões (gravada → agora), venha pelo fluxo ou pela
## vista: a vista repete-se a cada pedido e o evento pode chegar depois dela.
func _avisar_motor(msg: Dictionary) -> void:
	if str(msg.get("tipo", "")) != "aviso_motor":
		return
	var d = msg.get("dados")
	var so = d.get("soMestre") if d is Dictionary else null
	_alertar_motor(so if so is Dictionary else {}, str(msg.get("seq", "")))


func _avisar_motor_da_vista(msg: Dictionary) -> void:
	var a = msg.get("avisoMotor")
	if a is Dictionary:
		_alertar_motor(a, "")


func _alertar_motor(aviso: Dictionary, seq_reserva: String) -> void:
	var chave := "motor:%s>%s" % [str(aviso.get("motorGravado", "")), str(aviso.get("motorAgora", ""))]
	if not aviso.has("motorGravado") and not aviso.has("motorAgora"):
		chave = "motor:seq:" + seq_reserva  # evento sem soMestre (não devia acontecer): como na ordem 21, por seq
	if _amb_narrados.has(chave):
		return
	_amb_narrados[chave] = true
	_juntar_alerta(texto_aviso_motor(aviso))


## Ordem 34 (N27-2): o texto do aviso do motor. Com `quaisDiferem` (os nomes dos campos que diferem), cada um em
## palavra simples e todos de uma vez, num alerta só («a versão de dano mudou», «… e …»). Sem o campo (evento de um
## journal de antes desta ordem), o texto de sempre. O hash (motorGravado/motorAgora) nunca entra no texto.
static func texto_aviso_motor(aviso: Dictionary) -> String:
	var frases: Array[String] = []
	var quais = aviso.get("quaisDiferem")
	if quais is Array:
		for nome in ["vlabSha", "dmgVersao", "levelupSha"]:  # a ordem fixa do contrato
			if quais.has(nome):
				frases.append(Textos.MOTOR_MUDOU[nome])
	if frases.is_empty():
		return Textos.ALERTA["aviso_motor"]
	var junto := frases[0]
	if frases.size() == 2:
		junto = "%s e %s" % [frases[0], frases[1]]
	elif frases.size() == 3:
		junto = "%s, %s e %s" % [frases[0], frases[1], frases[2]]
	return Textos.ALERTA["aviso_motor_qual"] % junto


## Ordem 12 (paridade com o site, REF_35): a heroína já caída levou um golpe e o motor subiu-lhe as falhas. O site
## narra «ela, caída, piora visivelmente» e regista a falha por golpe; aqui o mesmo, SÓ neste ecrã (o lugar da jogadora
## nunca carrega cenas/mestre/). Nada de regra: compara o estadoMorte de antes com o que o servidor mandou.
func _narrar_caida(msg: Dictionary) -> void:
	var r := Modelo.falha_por_golpe(msg, mortes, vista)
	var novas := Modelo.mortes_do_evento(msg)
	for k in novas:
		mortes[k] = novas[k]  # o mesmo evento repetido já não volta a narrar (as falhas deixam de subir)
	if r.is_empty():
		return
	var frase := Modelo.frase_caida_piora(vista, r)
	var linha := Modelo.linha_registo_caida(vista, r)
	narracao.append(frase + "\n" + linha)
	_juntar_alerta(frase)
	_aba_registo.narrar(frase, linha)


## Ordem 14 (paridade com o site, jogo.js atacarIA e série de oportunidade): o monstro falhou o golpe. A frase do site
## com o verbo da ficha (verbos.falha), ao Mestre (alerta + registo). Na falha crítica espera-se o evento seguinte: a
## `desgraca` do mesmo atacante junta a frase dela; qualquer outro evento (ou a vista) fecha com «O golpe correu mal.».
func _narrar_falha(msg: Dictionary) -> void:
	if not _falha_pendente.is_empty():
		var desg := Modelo.desgraca_da_falha(msg, _falha_pendente)
		_fechar_falha(desg)
		if not desg.is_empty():
			return
	var r := Modelo.falha_do_monstro(msg, vista)
	if r.is_empty():
		return
	var chave := str(msg.get("seq", ""))  # como no ambiente: o mesmo evento repetido no fio traz o mesmo seq
	if chave != "" and _falhas_narradas.has(chave):
		return
	if chave != "":
		_falhas_narradas[chave] = true
	if r.get("critica") == true:
		_falha_pendente = r
		return
	_escrever_falha(r, {})


func _fechar_falha(desg: Dictionary) -> void:
	if _falha_pendente.is_empty():
		return
	var r := _falha_pendente
	_falha_pendente = {}
	_escrever_falha(r, desg)


func _escrever_falha(r: Dictionary, desg: Dictionary) -> void:
	var frase := Modelo.frase_falha_monstro(vista, r, desg)
	var linha := Modelo.linha_registo_falha(vista, r, desg)
	narracao.append(frase + "\n" + linha)
	_juntar_alerta(frase)
	_aba_registo.narrar(frase, linha)


## Ordem 13 (dívida E1): o raio, o fogo e quem se apagou, narrados ao Mestre (frase do site + linha com os números).
func _narrar_ambiente(msg: Dictionary) -> void:
	var lista := Modelo.narrar_ambiente(msg, vista)
	if lista.is_empty():
		return
	var chave := str(msg.get("seq", ""))
	if chave != "" and _amb_narrados.has(chave):
		return
	if chave != "":
		_amb_narrados[chave] = true
	for n in lista:
		var frase: String = n["frase"]
		var linha: String = n["linha"]
		narracao.append(linha if frase == "" else frase + "\n" + linha)
		if frase != "":
			_juntar_alerta(frase)
		_aba_registo.narrar(frase, linha)


# ---------------------------------------------------------------- painel Ambiente (ordem 13)

func mudar_clima(clima: String) -> void:
	_enviar("MASTER_AMBIENTE", {"clima": clima})


func mudar_hora(passo: int) -> void:
	_enviar("MASTER_AMBIENTE", Modelo.hora_mais(vista, passo))


func alternar_raios() -> void:
	_enviar("MASTER_AMBIENTE", Modelo.alternar_raios(vista))


## «⚡ Raio agora»: um raio ao acaso no começo da rodada seguinte (o servidor confere e sorteia).
func pedir_raio() -> void:
	if not Modelo.raio_agora_possivel(vista):
		return
	if _enviar("MASTER_AMBIENTE", {"raioAgora": true}) != "":
		_juntar_alerta(Textos.RAIO_PEDIDO)


func _ao_resposta(id: String, msg: Dictionary) -> void:
	if not _em_voo.has(id):
		return
	_em_voo.erase(id)
	var recusada := str(msg.get("type", "")) == "ROOM_REJECT" or str(msg.get("estado", "")) == "RECUSADA"
	# Ordem 29 (V25): DESCONHECIDA (resposta à consulta depois de a ligação cair) = o servidor não o aplicou. Não é
	# recusa (nenhum alerta): destranca o cartão; no esquema conta como não feita (pára e a colocação fica na lista).
	var desconhecida := str(msg.get("estado", "")) == "DESCONHECIDA"
	if recusada:
		var texto := str(msg.get("texto", "")) if msg.get("texto") is String else str(msg.get("motivo", ""))
		_juntar_alerta(Textos.ALERTA["recusa"] % texto)
	_aba_mesa.resposta(id, recusada or desconhecida)  # L5: o esquema de colocação segue (ou pára) com cada recibo
	_desenhar_cartao()
	_pedir_vista_em_breve()


func _ao_pausa(_motivo: String) -> void:
	_juntar_alerta(Textos.ALERTA["pausa"])
	_pedir_vista_em_breve()


func _ao_retomada() -> void:
	_pedir_vista_em_breve()


## ORDEM-D-AUD-16-SEGUIMENTO-B (B-2): o pedido da vista não sai porque a Rede está a ligar, à espera de tentar de
## novo ou parada — não por causa do limite de envios. (Desligada é o estado dos testes de ecrã: aí fica como antes.)
func vista_espera_pela_ligacao() -> bool:
	return Rede.a_ligar() or Rede.estado_ligacao == Rede.Ligacao.PARADA


## ORDEM-D-AUD-16-SEGUIMENTO-B (B-1): o ecrã do Mestre que abre (como cena principal) com a Rede desligada, ou parada
## por outro aparelho, fica sem saída — a Rede já pediu a entrada antes de a cena existir. Vai ao lobby. A PARADA por
## versão fica: o rótulo diz o que fazer.
static func abre_sem_saida(estado: int, motivo_parada: String) -> bool:
	if estado == Rede.Ligacao.DESLIGADA:
		return true
	return estado == Rede.Ligacao.PARADA and motivo_parada != "versao"


## ORDEM-D-AUD-16-SEGUIMENTO-B (B-1): o ERRO do servidor. O «versao» (o servidor não aceita esta versão; a Rede fica
## PARADA e não tenta de novo) vai ao Mestre num alerta, uma vez, e o rótulo da ligação mostra-o. Os outros códigos não
## aparecem (nada técnico no ecrã, como no lobby e no HUD).
func _ao_erro(codigo: String, _texto: String) -> void:
	if codigo != "versao":
		return
	print("ecrã do Mestre: o servidor não aceita esta versão do jogo (ligação PARADA)")
	_mostrar_ligacao()
	if not alertas.has(Textos.ALERTA["versao"]):
		_juntar_alerta(Textos.ALERTA["versao"])


func _ao_ligacao(_e: int) -> void:
	_mostrar_ligacao()
	if not Rede.na_mesa():
		# ORDEM-D-AUD-16: no arranque directo o ecrã abre com a ligação ainda a abrir; isso não é uma queda.
		# ORDEM-D-AUD-16-SEGUIMENTO-B (B-1): a PARADA não tenta de novo — o «a tentar de novo» seria falso (o alerta
		# da versão vem por `_ao_erro`).
		if Rede.ja_esteve_na_mesa() and Rede.estado_ligacao != Rede.Ligacao.PARADA:
			_juntar_alerta(Textos.ALERTA["ligacao"])
	else:
		_consultar_em_voo()
		_recomecar_conta_vista()  # Ordem 49 (A): de volta à mesa, a conta do tecto recomeça
		_pedir_vista_em_breve()


## ORDEM-D-AUD-16-SEGUIMENTO: o estado «a ligar…» no ecrã do Mestre, enquanto ele ainda NÃO esteve na mesa (até ao
## primeiro WELCOME). A ligar ou a entrar: «A ligar à mesa…»; à espera de tentar de novo (A_ESPERAR: o servidor não
## respondeu): a mesma frase e que o servidor não responde. Na mesa, desligada (testes de ecrã) ou depois de ter
## estado na mesa (aí a queda já dá o alerta «A ligação caiu»), o rótulo some e não ocupa lugar.
func _mostrar_ligacao() -> void:
	if _ligacao == null:
		return
	_ligacao.text = texto_ligacao(Rede.estado_ligacao, Rede.ja_esteve_na_mesa(), Rede.motivo_parada)
	_ligacao.visible = _ligacao.text != ""


## A frase do estado da ligação (pura; "" quando não há nada a mostrar).
## ORDEM-D-AUD-16-SEGUIMENTO-B (B-1): a PARADA por versão dá a sua frase, tenha ou não estado na mesa.
func texto_ligacao(estado: int, ja_esteve: bool, motivo_parada := "") -> String:
	if estado == Rede.Ligacao.PARADA and motivo_parada == "versao":
		return Textos.LIGACAO["versao"]
	if ja_esteve:
		return ""
	if estado == Rede.Ligacao.A_LIGAR or estado == Rede.Ligacao.A_ENTRAR:
		return Textos.LIGACAO["a_ligar"]
	if estado == Rede.Ligacao.A_ESPERAR:
		return Textos.LIGACAO["a_esperar"]
	return ""


## Ordem 29 (V25): a ligação caiu com comandos em voo e os recibos deles podem ter-se perdido. Sem eles o `_em_voo`
## nunca se esvaziava (botões do cartão desligados até ao fim da sessão, esquema parado). Ao voltar à mesa pergunta-se
## por eles (RECEIPT_QUERY, que o servidor responde aos cmdId/intentId do Mestre); a resposta chega por `_ao_resposta`.
func _consultar_em_voo() -> void:
	if _em_voo.is_empty():
		return
	consultar_fn.call(_em_voo.keys())


func _ao_precisa_entrar(_motivo: String) -> void:
	if is_inside_tree() and get_tree().current_scene == self:
		get_tree().change_scene_to_file.call_deferred(CENA_LOBBY)


# ---------------------------------------------------------------- comandos

## Para as abas: manda um comando do Mestre (com cmdId/intentId e revisão) e devolve o id ("" se não saiu).
func enviar(tipo: String, campos: Dictionary) -> String:
	return _enviar(tipo, campos)


func pesquisar(texto: String) -> void:
	pesquisar_fn.call(texto)


## Destaca casas na arena (as que o servidor mandou nas opções).
func destacar(casas: Array[Vector2i]) -> void:
	_arena.destacar(casas)


## ORDEM-D-AUD-06: marca na arena as figuras alvo (os `alvoId` dos ataques que o servidor mandou à criatura da vez),
## com o mesmo marcador de alvo da jogadora. Lista vazia tira-os.
func marcar_alvos(ids: Array) -> void:
	_arena.marcar_alvos(ids)


## Casa tocada na arena: vai para o modo que estiver armado — o «Colocar» da aba Mesa ou o «Mover» da aba Agir.
## D-AUD-01: os dois nunca estão armados ao mesmo tempo (armou_colocar / armou_mover), por isso a ordem daqui não
## escolhe nada. Antes, o «Colocar» ficava armado depois de colocar e roubava o toque do «Mover»: o clique de mover
## punha uma 2.ª cópia da criatura.
func casa_tocada(casa: Vector2i) -> void:
	if _aba_mesa.colocar(casa):
		return
	_aba_agir.mover(casa)


## D-AUD-01: o Mestre escolheu uma ficha para colocar (aba Mesa) — o «Mover» do Agir desarma.
## A escolha nova manda: o «Colocar» guardado pelo «Mover» deixa de valer (D-AUD-01-CORRECCOES).
func armou_colocar() -> void:
	_colocar_guardado = ""
	if _aba_agir != null:
		_aba_agir.parar_mover()


## D-AUD-01: o Mestre armou o «Mover» (aba Agir) — o «Colocar» da Mesa desarma (o esquema, se houver, fica na lista).
## D-AUD-01-CORRECCOES: a ficha que estava a colocar fica guardada, para voltar se o Mestre cancelar o «Mover».
func armou_mover() -> void:
	if _aba_mesa != null:
		if _aba_mesa.a_colocar != "":  # D-AUD-01-CORRECCOES-2: armar o «Mover» outra vez não apaga a ficha guardada
			_colocar_guardado = _aba_mesa.a_colocar
		_aba_mesa.parar()


## D-AUD-01-CORRECCOES: o Mestre cancelou o «Mover» (botão «Cancelar» do Agir) — o «Colocar» que o «Mover» desarmou
## volta armado, com a mesma ficha. Só no cancelamento: depois de mover, ou se a vez mudar, o «Colocar» não volta.
func cancelou_mover() -> void:
	var ficha := _colocar_guardado
	_colocar_guardado = ""
	if ficha != "" and _aba_mesa != null:
		_aba_mesa.escolher_colocar(ficha)


## D-AUD-01-CORRECCOES-2: o «Mover» desarmou-se sem «Cancelar» (moveu, a vez mudou, ficou sem opções, ou o Mestre
## escolheu um «Colocar») — a ficha guardada deixa de valer. Sem isto, como armou_mover() já não a escreve por cima
## quando não há «Colocar», um «Mover» armado mais tarde e cancelado repunha uma ficha velha.
func desarmou_mover() -> void:
	_colocar_guardado = ""


func _enviar(tipo: String, campos: Dictionary) -> String:
	var id: String = enviar_fn.call(tipo, campos, Estado.revisao)
	if id == "":
		_juntar_alerta(Textos.ALERTA["sem_envio"])
		return ""
	_em_voo[id] = true
	return id


## Toque num botão do cartão. As acções «duas_vezes» só mandam ao segundo toque.
func tocar(acao: String) -> void:
	if cartao.is_empty() or not _em_voo.is_empty():
		return
	var desc := Modelo.descrever_cartao(cartao, vista)
	var botao: Dictionary = {}
	for b in desc["botoes"]:
		if b["acao"] == acao:
			botao = b
	if botao.is_empty() or botao.get("ligado") != true:
		return
	if acao == "escolher":
		if str(cartao.get("tipo", "")) == "ia":
			# L10: o servidor manda as opções da criatura com o cartão aberto; escolhe-se na aba Agir.
			_aba_agir.editar(str(cartao.get("cartaoId", "")))
			mostrar_aba(_aba_agir)
		else:
			_abrir_escolha()
		return
	if botao["duas_vezes"] and _armado != acao:
		_armado = acao
		_desenhar_cartao()
		return
	_armado = ""
	var cmd := Modelo.comando(cartao, acao)
	if not cmd.is_empty():
		_enviar(cmd["tipo"], cmd["campos"])
		if acao == "jogo_eu":
			mostrar_aba(_aba_agir)  # a IA pára: a vez passa à mão do Mestre
	_desenhar_cartao()


func mostrar_aba(aba: Control) -> void:
	var rolar := aba.get_parent()
	for i in _abas.get_tab_count():
		if _abas.get_tab_control(i) == rolar:
			_abas.current_tab = i


## Escolha na lista do «Escolher outra» (L2: só a lista do cartão).
func escolher(desgraca: String) -> void:
	if cartao.is_empty() or not _em_voo.is_empty():
		return
	if desgraca == "acerta-amigo" and not Modelo.amigos_para_escolher(cartao).is_empty():
		_abrir_escolha_amigo()  # Q12: mais de um amigo ao alcance — o Mestre declara qual
		return
	var cmd := Modelo.comando(cartao, "escolha", desgraca)
	if cmd.is_empty():
		return
	_fechar_escolha()
	_enviar(cmd["tipo"], cmd["campos"])
	_desenhar_cartao()


## Ordem 8 (item 5): «Não acontece nada» na lista do «Escolher outra» → MASTER_APPROVE recusar {semDesgraca}.
func escolher_nada() -> void:
	if cartao.is_empty() or not _em_voo.is_empty():
		return
	var cmd := Modelo.comando(cartao, "nada")
	if cmd.is_empty():
		return
	_fechar_escolha()
	_enviar(cmd["tipo"], cmd["campos"])
	_desenhar_cartao()


func exportar_registo() -> void:
	# «exportar» é isento de revisão e não tem recibo: a resposta é o MASTER_EXPORT.
	enviar_fn.call("MASTER_SUPERVISOR", {"op": "exportar"}, Estado.revisao)


func _guardar_export(msg: Dictionary) -> String:
	var nome := "user://registo-MESTRE-ONLY-%s.json" % Time.get_datetime_string_from_system().replace(":", "-")
	var f := FileAccess.open(nome, FileAccess.WRITE)
	if f != null:
		# Ordem 13 (parte D): o registo do servidor, intacto, e a narração deste ecrã.
		f.store_string(JSON.stringify(Modelo.conteudo_export(msg.get("conteudo", {}), narracao)))
		f.close()
	_aba_registo.mostrar_export(nome.get_file())
	return nome


# ---------------------------------------------------------------- desenho

func _desenhar_cartao() -> void:
	if _titulo_cartao == null:
		return
	var desc := Modelo.descrever_cartao(cartao, vista)
	_titulo_cartao.text = desc["titulo"]
	_texto_cartao.text = "\n".join(PackedStringArray(desc["linhas"]))
	var botoes: Array = desc["botoes"]
	for i in _botoes.size():
		var b := _botoes[i]
		if i < botoes.size():
			var d: Dictionary = botoes[i]
			b.visible = true
			b.text = Textos.DE_NOVO_PARA % d["rotulo"] if _armado == d["acao"] else d["rotulo"]
			if not _em_voo.is_empty():
				b.text = Textos.A_ENVIAR if i == 0 else b.text
			b.disabled = d.get("ligado") != true or not _em_voo.is_empty()
			b.set_meta("acao", d["acao"])
		else:
			b.visible = false
	var abertos := Modelo.cartoes_abertos(vista).size()
	_fila.text = Textos.FILA % (abertos - 1) if abertos > 1 else ""
	_fila.visible = abertos > 1
	_sala.text = Modelo.linha_sala(vista) if not vista.is_empty() else ""
	# FU-1 volta 2: em retrato a doca muda de altura com e sem cartão: a folha mede-se outra vez.
	if web_css and _sem_cartao() != _doca_sem_cartao and not _remedir_pendente:
		_remedir_pendente = true
		_remedir_folha.call_deferred()


## FU-1 volta 2: a doca não tem cartão (só o título «Nada por decidir.», sem linhas nem botões).
func _sem_cartao() -> bool:
	if _texto_cartao == null or _texto_cartao.text.strip_edges() != "":
		return false
	for b in _botoes:
		if b.visible:
			return false
	return true


func _desenhar_figuras() -> void:
	for n in _lista_figuras.get_children():
		n.queue_free()
	for f in Modelo.figuras_por_ordem(vista):
		var l := Label.new()
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.text = Modelo.linha_figura(vista, f)
		# Ordem 60: a figura que o mapa não deixa pôr de pé diz porquê na folha (a recusa do pé: arena_mestre.gd).
		var motivo: String = _arena.motivo_do_pe_recusado(str(f.get("id", "")))
		if motivo != "":
			l.text += Textos.NAO_DE_PE % motivo
		l.set_meta("figura", str(f.get("id", "")))
		_lista_figuras.add_child(l)


func _desenhar_ambiente() -> void:
	for n in _lista_ambiente.get_children():
		n.queue_free()
	for linha in Modelo.linhas_ambiente(vista):
		var l := Label.new()
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.text = linha
		_lista_ambiente.add_child(l)
	if _raios == null:
		return
	var a := Modelo.painel_ambiente(vista)
	_raios.text = Textos.DESLIGAR_RAIOS if a.get("raios") == true else Textos.LIGAR_RAIOS
	_raio_agora.disabled = not Modelo.raio_agora_possivel(vista)
	for c in _botoes_clima:
		(_botoes_clima[c] as Button).disabled = str(a.get("clima", "")) == c


func _juntar_alerta(texto: String) -> void:
	if texto == "":
		return
	alertas.append(texto)
	_alerta.text = Textos.ALERTAS % alertas.size() + "\n" + texto
	if web_css and not _alerta.visible:
		_alerta.visible = true  # FU-1 volta 2: o alerta vazio não ocupava linha em retrato


## Ordem 34 (N32-1): o alerta ao vivo. Confirma-se ao servidor pelo id (sai da fila); o mesmo id outra vez (a ligação
## caiu antes de a confirmação chegar) não aparece duas vezes, mas confirma-se outra vez.
func _receber_alerta(msg: Dictionary) -> void:
	var id := str(msg.get("id", "")) if msg.get("id") is String else ""
	if id == "":
		_juntar_alerta(Modelo.texto_alerta(msg))  # servidor de antes da fila: como sempre
		return
	confirmar_alertas_fn.call([id], 0)
	if Rede.alertas_vistos.has(id):
		return
	Rede.alertas_vistos[id] = true
	_juntar_alerta(Modelo.texto_alerta(msg))


## Ordem 34 (N32-1): o bloco dos avisos de quando estava fora (vem com a MASTER_VIEW). Um bloco, por ordem: primeiro
## «perdidos por limite: N» (se houve perdas), depois «N avisos enquanto estavas fora:» e um aviso por linha, com a
## hora. Tudo se confirma (ids e perdidos); o que já foi mostrado (o mesmo id; os mesmos perdidos) não se repete.
func _receber_bloco(msg: Dictionary) -> void:
	var lista: Array = msg.get("alertas") if msg.get("alertas") is Array else []
	var perdidos := int(msg.get("perdidos")) if (msg.get("perdidos") is int or msg.get("perdidos") is float) else 0
	var ids: Array = []
	var novos: Array = []
	for a in lista:
		if not (a is Dictionary) or not (a.get("id") is String):
			continue
		var id := str(a.get("id"))
		ids.append(id)
		if not Rede.alertas_vistos.has(id):
			Rede.alertas_vistos[id] = true
			novos.append(a)
	if not ids.is_empty() or perdidos > 0:
		confirmar_alertas_fn.call(ids, perdidos)
	var mostrar_perdidos := perdidos > 0 and perdidos != Rede.perdidos_mostrados
	Rede.perdidos_mostrados = perdidos
	if novos.is_empty() and not mostrar_perdidos:
		return
	var linhas: Array[String] = []
	if mostrar_perdidos:
		linhas.append(Textos.PERDIDOS_LIMITE % perdidos)
	if not novos.is_empty():
		linhas.append(Textos.AVISOS_FORA_1 if novos.size() == 1 else Textos.AVISOS_FORA % novos.size())
		for a in novos:
			linhas.append(Textos.LINHA_AVISO % [hora_local(str(a.get("hora", ""))), Modelo.texto_alerta(a)])
	var texto := "\n".join(linhas)
	if _bloco_avisos.visible and _bloco_texto.text != "":
		texto = _bloco_texto.text + "\n" + texto  # ainda aberto: junta-se ao mesmo bloco, nunca outra janela
	_bloco_texto.text = texto
	_bloco_avisos.visible = true
	_ao_redimensionar()


func _fechar_bloco() -> void:
	_bloco_avisos.visible = false
	_bloco_texto.text = ""


## Ordem 34 (N32-1): «HH:MM» na hora deste aparelho, a partir da hora ISO do servidor (UTC). Sem hora legível: «--:--».
static func hora_local(iso: String) -> String:
	if iso.length() < 16 or iso[13] != ":":
		return "--:--"
	var h := iso.substr(11, 2)
	var m := iso.substr(14, 2)
	if not (h.is_valid_int() and m.is_valid_int()):
		return "--:--"
	var bias := int(Time.get_time_zone_from_system().get("bias", 0))
	var minutos := posmod(int(h) * 60 + int(m) + bias, 24 * 60)
	return "%02d:%02d" % [floori(minutos / 60.0), minutos % 60]


func _avisar_cartao() -> void:
	# Aviso só neste aparelho: vibra no telemóvel (o som entra com os assets da V2.1).
	if OS.has_feature("mobile"):
		Input.vibrate_handheld(200)


func _abrir_escolha() -> void:
	for n in _lista_escolha.get_children():
		n.queue_free()
	var titulo := Label.new()
	titulo.name = "TituloEscolha"  # FU-1 VOLTA 3 (F5): a prova web arrasta a lista por aqui (como o dedo do Mestre)
	titulo.text = Textos.ESCOLHER_TITULO
	_lista_escolha.add_child(titulo)
	var lista = cartao.get("desgracas")
	if lista is Array:
		for d in lista:
			var b := Button.new()
			b.text = str(Textos.NOME_DESGRACA.get(str(d), str(d)))
			b.set_meta("desgraca", str(d))
			b.pressed.connect(escolher.bind(str(d)))
			_lista_escolha.add_child(b)
	# Ordem 8 (item 5; REF_34): ao recusar a proposta, «Não acontece nada» — fora da tabela, só do Mestre.
	var nada := Button.new()
	nada.name = "NaoAconteceNada"
	nada.text = Textos.NAO_ACONTECE_NADA
	nada.set_meta("sem_desgraca", true)
	nada.pressed.connect(escolher_nada)
	_lista_escolha.add_child(nada)
	var voltar := Button.new()
	voltar.name = "VoltarEscolha"  # FU-1 VOLTA 3 (F5): a prova web toca-lhe pelo centro que a consola dá
	voltar.text = Textos.VOLTAR
	voltar.pressed.connect(_fechar_escolha)
	_lista_escolha.add_child(voltar)
	_fundo_escolha()
	_escolha.visible = true


## FU-1 VOLTA 3 (F5, 30/11/2026): o painel do «Escolher outra» fica por cima da coluna 2 (as abas e a lista delas)
## com fundo OPACO, da cor da folha. Com o painel do tema (translúcido) as letras das abas e da lista de figuras viam-se
## por baixo das da lista — texto sobre texto, no navegador, em retrato e em paisagem (a guarda web com os cartões
## mostrou-o: web-15/web-16 da 1.ª corrida desta volta).
func _fundo_escolha() -> void:
	# Só a COR do painel da folha (as margens dele não: a da folha tem a faixa da caixa da ordem).
	var base := _folha.get_theme_stylebox("panel")
	var sb := StyleBoxFlat.new()
	sb.bg_color = (base as StyleBoxFlat).bg_color if base is StyleBoxFlat else Color(0.16, 0.16, 0.16)
	sb.bg_color.a = 1.0
	sb.draw_center = true
	_escolha.add_theme_stylebox_override("panel", sb)


## Q12: a segunda lista do «Escolher outra» → «Acerta um amigo»: os amigos elegíveis, do mais perto.
func _abrir_escolha_amigo() -> void:
	for n in _lista_escolha.get_children():
		n.queue_free()
	var titulo := Label.new()
	titulo.text = Textos.ESCOLHER_AMIGO
	_lista_escolha.add_child(titulo)
	var nomes := {}
	for f in Modelo.figuras(vista):
		if f is Dictionary:
			nomes[str(f.get("id", ""))] = Modelo.nome_mestre(f)
	for a in Modelo.amigos_para_escolher(cartao):
		var b := Button.new()
		b.text = str(nomes.get(str(a), str(a)))
		b.set_meta("amigo", str(a))
		b.pressed.connect(escolher_amigo.bind(str(a)))
		_lista_escolha.add_child(b)
	var voltar := Button.new()
	voltar.text = Textos.VOLTAR
	voltar.pressed.connect(_abrir_escolha)
	_lista_escolha.add_child(voltar)
	_fundo_escolha()
	_escolha.visible = true


func escolher_amigo(aliado_id: String) -> void:
	if cartao.is_empty() or not _em_voo.is_empty():
		return
	var cmd := Modelo.comando(cartao, "amigo", aliado_id)
	if cmd.is_empty():
		return
	_fechar_escolha()
	_enviar(cmd["tipo"], cmd["campos"])
	_desenhar_cartao()


func _fechar_escolha() -> void:
	if _escolha != null:
		_escolha.visible = false


func _mostrar_aviso_se_preciso() -> void:
	var visto := _aviso_visto_sessao
	if not visto and Rede.persistir:
		var cfg := ConfigFile.new()
		if cfg.load(ARQ_CFG) == OK:
			visto = cfg.get_value("ecra", "aviso_visto", false) == true
	var fase := str(vista.get("fase", Estado.fase))
	_aviso_primeira.visible = not visto and fase != "combate"


func _aviso_entendido() -> void:
	_aviso_visto_sessao = true
	_aviso_primeira.visible = false
	if Rede.persistir:
		var cfg := ConfigFile.new()
		cfg.load(ARQ_CFG)
		cfg.set_value("ecra", "aviso_visto", true)
		cfg.save(ARQ_CFG)


func _alternar_folha() -> void:
	_encolhida = not _encolhida
	_ao_redimensionar()


# ---------------------------------------------------------------- montagem e tamanho

func _montar() -> void:
	# Arena 3D num SubViewport (o lado esquerdo). stretch: o SubViewport segue o tamanho do contentor.
	_tabuleiro = SubViewportContainer.new()
	_tabuleiro.name = "Tabuleiro"
	_tabuleiro.stretch = true
	add_child(_tabuleiro)
	var sv := SubViewport.new()
	sv.name = "Vista3D"
	sv.own_world_3d = true
	sv.handle_input_locally = true
	_tabuleiro.add_child(sv)
	_arena = ArenaMestre.new()
	_arena.name = "ArenaMestre"
	sv.add_child(_arena)
	_arena.casa_tocada.connect(casa_tocada)
	_arena.recusas_novas.connect(_juntar_alerta)  # Ordem 60: a recusa do pé vê-se nos alertas
	_livre = ControlosLivre.new()
	add_child(_livre)
	_livre.montar(_arena)
	# Ordem HUD: a caixa da ordem de turnos, por cima do tabuleiro (em cima, à esquerda).
	_retratos = Retratos.new()
	_retratos.name = "Retratos"
	add_child(_retratos)
	_caixa = CaixaOrdem.new()
	_caixa.com_botao = true
	_caixa.visible = false
	_caixa.pediu_iniciativa.connect(definir_modo_iniciativa)
	# Ordem CAIXA-EXPANDE-VISTAS (D4): ao abrir e fechar a expandida, a caixa volta a arrumar-se (tecto e protecção com
	# o rectângulo da vista aberta), como no HUD.
	_caixa.vista_mudou.connect(func(_e: bool): _posicionar_caixa())
	# ORDEM PAISAGEM (29/11/2026): na web a faixa da caixa no topo da folha tem a altura da caixa compacta. Um texto que
	# parte em linhas (a caixa vazia: «A ordem forma-se à medida que as figuras agem.») só sabe quantas linhas tem um
	# quadro depois de a largura mudar (ao rodar o celular): a faixa ficava com a altura velha (106 de 127 px CSS) e a
	# caixa tapava o «Nada por decidir.». Quando o tamanho mínimo da caixa muda, a faixa volta a medir-se.
	_caixa.minimum_size_changed.connect(_ao_mudar_tamanho_caixa)
	add_child(_caixa)
	# A caixa fica por baixo dos controlos de cima do tabuleiro: ao entrar/sair da câmara livre, muda de sítio
	# (em diferido: o «Entrar» muda antes dos outros controlos da câmara livre).
	_livre.entrar_botao.visibility_changed.connect(_desenhar_ordem, CONNECT_DEFERRED)
	# R5 (FU-1 volta 2): entrar/sair da câmara livre volta a imprimir a medida na web (a prova web mede esse estado).
	_livre.entrar_botao.visibility_changed.connect(_ao_mudar_aba.bind(-1), CONNECT_DEFERRED)

	_folha = PanelContainer.new()
	_folha.name = "Folha"
	add_child(_folha)
	# FU-1 volta 2 (29/11/2026): em retrato a caixa da ordem vive numa faixa no topo da folha (fora do tabuleiro): tem de
	# se desenhar por cima da folha. Em paisagem não se tocam (a caixa fica no tabuleiro).
	move_child(_folha, _caixa.get_index())
	_colunas = BoxContainer.new()
	_colunas.name = "Colunas"
	_folha.add_child(_colunas)

	# Coluna 1: fixa, nunca rola.
	_col1 = VBoxContainer.new()
	_col1.name = "Coluna1"
	_col1.clip_contents = true
	_colunas.add_child(_col1)
	_doca = Control.new()
	_doca.name = "Doca"
	_doca.clip_contents = true
	_col1.add_child(_doca)
	var dentro := VBoxContainer.new()
	dentro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_doca.add_child(dentro)
	_titulo_cartao = _rotulo(dentro, "TituloCartao")
	_titulo_cartao.max_lines_visible = LINHAS_TITULO
	_texto_cartao = _rotulo(dentro, "TextoCartao")
	_texto_cartao.max_lines_visible = LINHAS_CARTAO
	_texto_cartao.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_caixa_botoes = VBoxContainer.new()
	_caixa_botoes.name = "Botoes"
	_col1.add_child(_caixa_botoes)
	for i in 3:
		var b := Button.new()
		b.name = "Botao%d" % i
		b.visible = false
		b.pressed.connect(func(): tocar(str(b.get_meta("acao", ""))))
		_caixa_botoes.add_child(b)
		_botoes.append(b)
	_fila = _rotulo(_col1, "Fila")
	_sala = _rotulo(_col1, "Sala")
	_alerta = _rotulo(_col1, "Alerta")
	# ORDEM-D-AUD-16-SEGUIMENTO-B (B-2): eram 2 linhas («Alertas: N» + 1 linha do texto) e a coluna 1 é estreita
	# (14 letras de largura): o alerta da vista ficava em «A vista da mesa não se». A linha da conta + 5 do texto.
	_alerta.max_lines_visible = LINHAS_ALERTA
	_ligacao = _rotulo(_col1, "Ligacao")
	_ligacao.max_lines_visible = LINHAS_LIGACAO
	_ligacao.visible = false
	_encolher = Button.new()
	_encolher.name = "Encolher"
	_encolher.pressed.connect(_alternar_folha)
	_col1.add_child(_encolher)

	# Coluna 2: abas que rolam por dentro.
	var col2 := Control.new()
	col2.name = "Coluna2"
	col2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col2.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_colunas.add_child(col2)
	_abas = TabContainer.new()
	_abas.name = "Abas"
	_abas.tab_changed.connect(_ao_mudar_aba)
	_abas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_abas.clip_tabs = false
	col2.add_child(_abas)
	_abas.get_tab_bar().minimum_size_changed.connect(_ao_mudar_barra_abas)
	_lista_figuras = _aba(Textos.ABA_FIGURAS)
	_aba_agir = _aba_com(Textos.ABA_AGIR, AbaAgir.new()) as AbaAgir
	_aba_agir.montar(self)
	_aba_mesa = _aba_com(Textos.ABA_MESA, AbaMesa.new()) as AbaMesa
	_aba_mesa.montar(self)
	_montar_ambiente(_aba(Textos.ABA_AMBIENTE))
	_aba_registo = _aba_com(Textos.ABA_REGISTO_CURTA, AbaRegisto.new()) as AbaRegisto
	_aba_registo.montar(self)
	var sala := _aba(Textos.ABA_SALA)
	_terminar = _botao(sala, Textos.TERMINAR_BATALHA, pedir_terminar)
	_recomecar = _botao(sala, Textos.RECOMECAR, pedir_recomecar)
	_pausar = _botao(sala, Textos.PAUSAR, func(): _enviar("MASTER_PAUSE", {}))
	_continuar = _botao(sala, Textos.CONTINUAR, func(): _enviar("MASTER_RESUME", {}))
	_atualizar = _botao(sala, Textos.ATUALIZAR, func(): _pedir_vista_agora())
	_som = _botao(sala, Textos.SOM_LIGADO, _alternar_som)
	_b_caixa = _botao(sala, CAIXA_LIGADA, func(): ligar_caixa(not caixa_ligada))
	_b_caixa.name = "LigarCaixaOrdem"
	# Ordem 52: «Gráficos», o mesmo seletor da ⚙ da jogadora (arte/perfis/escolha_perfil.gd).
	var linha_graficos := HBoxContainer.new()
	linha_graficos.name = "LinhaGraficos"
	sala.add_child(linha_graficos)
	var rotulo_graficos := _rotulo(linha_graficos, "GraficosRotulo")
	rotulo_graficos.text = Textos.GRAFICOS
	rotulo_graficos.autowrap_mode = TextServer.AUTOWRAP_OFF
	_graficos = EscolhaPerfil.seletor()
	_graficos.name = "Graficos"
	_graficos.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_graficos.item_selected.connect(_ao_graficos)
	linha_graficos.add_child(_graficos)
	# R2 (FU-1 volta 2): em retrato o menu aberto acabava exactamente na borda de baixo do ecrã (0 px): sobe até ter
	# MARGEM_MENU_CSS de folga.
	_graficos.get_popup().visibility_changed.connect(_afastar_menu_da_borda.bind(_graficos.get_popup()), CONNECT_DEFERRED)
	# Ordem 8 (item 8): mudar a escala a meio da batalha.
	_escala_rotulo = _rotulo(sala, "EscalaAtual")
	var linha_escala := HBoxContainer.new()
	linha_escala.name = "LinhaEscala"
	sala.add_child(linha_escala)
	_escala_menos = _botao(linha_escala, Textos.ESCALA_MENOS, ajustar_escala.bind(-1))
	_escala_valor = _rotulo(linha_escala, "EscalaNova")
	_escala_valor.autowrap_mode = TextServer.AUTOWRAP_OFF
	_escala_valor.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_escala_mais = _botao(linha_escala, Textos.ESCALA_MAIS, ajustar_escala.bind(1))
	_escala_mudar = _botao(sala, Textos.MUDAR_ESCALA, pedir_escala)

	# «Escolher outra»: por cima da coluna 2, nunca empurra os botões da coluna 1.
	_escolha = PanelContainer.new()
	_escolha.name = "Escolha"
	_escolha.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_escolha.visible = false
	col2.add_child(_escolha)
	var rolar := ScrollContainer.new()
	_escolha.add_child(rolar)
	_lista_escolha = VBoxContainer.new()
	_lista_escolha.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rolar.add_child(_lista_escolha)

	# Aviso da primeira entrada (emenda 2): uma vez só, curto.
	_aviso_primeira = PanelContainer.new()
	_aviso_primeira.name = "AvisoPrimeira"
	_aviso_primeira.visible = false
	add_child(_aviso_primeira)
	var caixa := VBoxContainer.new()
	_aviso_primeira.add_child(caixa)
	_rotulo(caixa, "AvisoTexto").text = Textos.AVISO_PRIMEIRA
	_botao(caixa, Textos.ENTENDIDO, _aviso_entendido)

	# FU-1 volta 2: o indicador dos nomes escondidos (só se vê com 1 ou mais).
	_aviso_nomes = PanelContainer.new()
	_aviso_nomes.name = "AvisoNomes"
	_aviso_nomes.visible = false
	_aviso_nomes.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_aviso_nomes)
	_aviso_nomes_texto = Label.new()
	_aviso_nomes_texto.name = "AvisoNomesTexto"
	_aviso_nomes_texto.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_aviso_nomes.add_child(_aviso_nomes_texto)

	# Ordem 34 (N32-1): o bloco dos avisos de quando o Mestre estava fora — um bloco só, a rolar se for comprido, e um
	# toque («Fechar») para o fechar.
	_bloco_avisos = PanelContainer.new()
	_bloco_avisos.name = "BlocoAvisos"
	_bloco_avisos.visible = false
	add_child(_bloco_avisos)
	var caixa_bloco := VBoxContainer.new()
	_bloco_avisos.add_child(caixa_bloco)
	_bloco_rolar = ScrollContainer.new()
	_bloco_rolar.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	caixa_bloco.add_child(_bloco_rolar)
	_bloco_texto = Label.new()
	_bloco_texto.name = "BlocoTexto"
	_bloco_texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_bloco_texto.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_bloco_rolar.add_child(_bloco_texto)
	_bloco_fechar = _botao(caixa_bloco, Textos.FECHAR_AVISOS, _fechar_bloco)
	_bloco_fechar.name = "FecharAvisos"
	_desenhar_cartao()


## Ordem 13: a aba Ambiente — as linhas do painel e, por baixo, os controlos (clima, hora, raios, «⚡ Raio agora»).
func _montar_ambiente(aba: VBoxContainer) -> void:
	_lista_ambiente = VBoxContainer.new()
	_lista_ambiente.name = "LinhasAmbiente"
	aba.add_child(_lista_ambiente)
	var climas := HFlowContainer.new()
	climas.name = "Climas"
	aba.add_child(climas)
	for c in Textos.CLIMA_BOTOES:
		var b := _botao(climas, str(Textos.NOME_CLIMA.get(c, c)), mudar_clima.bind(c))
		b.name = "Clima_" + c
		_botoes_clima[c] = b
	var horas := HBoxContainer.new()
	horas.name = "Horas"
	aba.add_child(horas)
	_botao(horas, Textos.HORA_MENOS, mudar_hora.bind(-1)).name = "HoraMenos"
	_botao(horas, Textos.HORA_MAIS, mudar_hora.bind(1)).name = "HoraMais"
	_raios = _botao(aba, Textos.LIGAR_RAIOS, alternar_raios)
	_raios.name = "Raios"
	_raio_agora = _botao(aba, Textos.RAIO_AGORA, pedir_raio)
	_raio_agora.name = "RaioAgora"
	_raio_agora.disabled = true


func _aba(titulo: String) -> VBoxContainer:
	return _aba_com(titulo, VBoxContainer.new())


## Uma aba que rola por dentro, com `conteudo` lá dentro.
func _aba_com(titulo: String, conteudo: VBoxContainer) -> VBoxContainer:
	var rolar := ScrollContainer.new()
	rolar.name = titulo
	rolar.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_abas.add_child(rolar)
	conteudo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rolar.add_child(conteudo)
	return conteudo


func _rotulo(pai: Node, nome: String) -> Label:
	var l := Label.new()
	l.name = nome
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	pai.add_child(l)
	return l


func _botao(pai: Node, texto: String, acao: Callable) -> Button:
	var b := Button.new()
	b.text = texto
	b.pressed.connect(acao)
	pai.add_child(b)
	return b


## Ordem 52: o perfil que ficou escolhido nas definições (user://preferencias.cfg [pref] perfil, a chave da ⚙ da
## jogadora) aplica-se à arena do Mestre ao abrir. Sem escolha guardada, ou sem disco (Rede.persistir falso, como o
## mestre.cfg), não se aplica nada: a relva fica a 1,0 e o clima no Médio, como antes.
func _aplicar_perfil_escolhido() -> void:
	var nome := EscolhaPerfil.escolhido() if Rede.persistir else ""
	if nome != "":
		escolher_perfil(nome, false)


## Ordem 52: o Mestre escolhe um perfil na linha «Gráficos». A arena dele obedece (o mesmo AplicadorPerfil da arena
## do jogador) e a escolha fica guardada na mesma chave da ⚙ da jogadora. Devolve false se o nome não é um perfil.
func escolher_perfil(nome: String, guardar := true) -> bool:
	var chave := AplicadorPerfil.normalizar(nome)
	# HUD-MESA-PROTÓTIPO (item 13): «Automática» aplica o perfil do aparelho (no ecrã do Mestre não desce sozinho).
	if not EscolhaPerfil.PERFIS.has(chave) or not _arena.aplicar_perfil(EscolhaPerfil.resolver(chave)):
		return false
	_graficos.select(EscolhaPerfil.PERFIS.find(chave))
	if guardar and Rede.persistir:
		EscolhaPerfil.guardar(chave)
	return true


func _ao_graficos(i: int) -> void:
	if i >= 0 and i < EscolhaPerfil.PERFIS.size():
		escolher_perfil(EscolhaPerfil.PERFIS[i])


func _alternar_som() -> void:
	som_ligado = not som_ligado
	_som.text = Textos.SOM_LIGADO if som_ligado else Textos.SOM_DESLIGADO


func _ao_redimensionar() -> void:
	if _folha == null:
		return
	var janela := Vector2(get_window().size)
	_escala = minf(janela.x / LARGURA_BASE, janela.y / ALTURA_BASE)
	if _escala <= 0.0:
		_escala = 1.0
	var area := get_viewport_rect().size
	# F1: na web, o retrato tem o arranjo dele (letra e toques em px CSS; a folha por baixo do tabuleiro).
	if OS.has_feature("web"):
		_ler_dpr_web()
	retrato_web = dpr_web > 0.0 and area.y > area.x
	# ORDEM PAISAGEM (29/11/2026): na web, a letra e o toque contam-se em px CSS nas DUAS orientações (em paisagem,
	# 640×360 px CSS, a menor letra dava 7,3 px CSS). Só a geometria (folha por baixo / à direita) depende do retrato.
	web_css = dpr_web > 0.0
	_px_css = _escala / dpr_web if dpr_web > 0.0 else 0.0
	# canvas_items + expand: 1 unidade = _escala px reais. Garante ≥ 13 px reais (como o HUD).
	_fonte = maxi(FONTE_BASE, ceili(FONTE_MIN_PX_REAIS / _escala))
	if web_css:
		_fonte = maxi(_fonte, ceili(RETRATO_TEXTO_CSS / _px_css))
	_tema.default_font_size = _fonte
	_aplicar_tema_toque()
	_aplicar_abas_toque()
	var largura_col1 := float(_fonte) * 14.0
	_col1.custom_minimum_size = Vector2(0.0 if web_css else largura_col1, 0.0)
	_colunas.vertical = web_css
	var l_titulo := RETRATO_LINHAS_TITULO if web_css else LINHAS_TITULO
	var l_cartao := RETRATO_LINHAS_CARTAO if web_css else LINHAS_CARTAO
	_titulo_cartao.max_lines_visible = l_titulo
	_texto_cartao.max_lines_visible = l_cartao
	_alerta.max_lines_visible = RETRATO_LINHAS_ALERTA if web_css else LINHAS_ALERTA
	_ligacao.max_lines_visible = RETRATO_LINHAS_LIGACAO if web_css else LINHAS_LIGACAO
	for b in _botoes:
		b.custom_minimum_size = Vector2(0.0, maxf(_fonte * 2.2, _toque_unidades()))
	var fonte_res := get_theme_default_font()
	var altura_linha := fonte_res.get_height(_fonte) if fonte_res != null else float(_fonte) * 1.4
	_doca.custom_minimum_size = Vector2(0.0, ceilf(altura_linha * (l_titulo + l_cartao) + float(_fonte) * 0.5))
	# FU-1 volta 2 (29/11/2026): em retrato a caixa da ordem ocupa uma faixa no topo da folha; para as abas não ficarem
	# sem espaço, a doca sem cartão («Nada por decidir.») fica com uma linha (não as 4 do cartão) e o alerta vazio
	# não ocupa a linha dele. Com um cartão, a doca volta às 4 linhas.
	_doca_sem_cartao = web_css and _sem_cartao()
	if _doca_sem_cartao:
		_doca.custom_minimum_size = Vector2(0.0, ceilf(altura_linha * l_titulo + float(_fonte) * 0.5))
	_alerta.visible = not web_css or _alerta.text.strip_edges() != ""
	# FU-1 volta 2: em retrato as abas ficam sempre com pelo menos 2 linhas à vista por baixo da barra (com um cartão
	# e a faixa da caixa, a folha cresce e o tabuleiro encolhe, em vez de a aba ficar com altura 0).
	var barra_min := _abas.get_tab_bar().get_minimum_size().y
	(_colunas.get_child(1) as Control).custom_minimum_size = Vector2(0.0, ceilf(barra_min + altura_linha * 2.2)) if web_css else Vector2.ZERO
	var margem := float(_fonte) * 0.5
	(_colunas.get_child(1) as Control).visible = not _encolhida
	_encolher.text = (Textos.FOLHA_MOSTRAR if _encolhida else Textos.FOLHA_ESCONDER) if web_css else ("▸" if _encolhida else "◂")
	_ajustar_toques(self)
	_aba_mesa.folga_procurar(web_css, _fonte)  # FU-2
	# O rectângulo do tabuleiro (o que sobra da folha).
	var tab := Rect2()
	if retrato_web:
		# Retrato: tabuleiro em cima, folha por baixo a toda a largura. Encolhida, a folha fica só com a coluna 1.
		_col1_rola(false)
		# FU-1 volta 2: as margens da folha (e a faixa da caixa da ordem) antes de medir o mínimo dela.
		_margem_folha_retrato(true)
		var alto_folha := area.y * (1.0 - RETRATO_FRACAO_TABULEIRO)
		if _encolhida:
			alto_folha = _folha.get_combined_minimum_size().y
		alto_folha = clampf(alto_folha, _folha.get_combined_minimum_size().y, area.y * 0.85)
		_abas_medidas = _abas.get_tab_bar().get_minimum_size().x
		# FU-2 (28/11/2026): o texto não encosta às bordas do ecrã (o «Escolher outra» começava em x = 0 e o «limpo»
		# do Ambiente acabava a 0,75 px CSS da direita): a folha ganha 4 px CSS por dentro, de cada lado.
		_margem_folha_retrato(true)
		_margem_rolagem_retrato(true)
		_folha.position = Vector2(0.0, area.y - alto_folha)
		_folha.size = Vector2(area.x, alto_folha)
		tab = Rect2(Vector2.ZERO, Vector2(area.x, area.y - alto_folha))
	elif web_css:
		# ORDEM PAISAGEM (29/11/2026): paisagem na web (640×360 px CSS num celular deitado). A folha continua à direita,
		# a toda a altura, mas com as colunas uma por cima da outra (como no retrato): a letra de 15 px CSS e os toques de
		# 44 px CSS não cabem lado a lado em 640 px. A folha tem a largura das 6 abas (nunca se cortam); encolhida, a
		# da coluna 1. A caixa da ordem fica no tabuleiro e os nomes desviam-se dela (como as outras caixas: FU-1).
		_col1_rola(true)
		_margem_folha_retrato(true)
		_margem_rolagem_retrato(true)
		_abas_medidas = _abas.get_tab_bar().get_minimum_size().x
		var sb_folha := _folha.get_theme_stylebox("panel")
		var lados := sb_folha.get_margin(SIDE_LEFT) + sb_folha.get_margin(SIDE_RIGHT) if sb_folha != null else 0.0
		# A caixa da ordem (na faixa do topo da folha) cabe sempre na largura da folha, também com as abas escondidas.
		var largura_caixa := (_caixa.tamanho_compacto().x + margem * 4.0) if _caixa.visible else 0.0
		var largura_folha := maxf(largura_col1, _col1.get_combined_minimum_size().x + _margem_rolar_col1()) + lados
		if not _encolhida:
			largura_folha = maxf(maxf(largura_folha, area.x * (1.0 - FRACAO_TABULEIRO)), _abas_medidas + lados + float(_fonte) * 0.5)
		largura_folha = minf(maxf(largura_folha, largura_caixa), area.x * 0.7)
		_folha.position = Vector2(area.x - largura_folha, 0.0)
		_folha.size = Vector2(largura_folha, area.y)
		tab = Rect2(Vector2.ZERO, Vector2(area.x - largura_folha, area.y))
		# A coluna 1 fica com a altura que sobra da faixa da caixa e do mínimo das abas (2 linhas por baixo da barra);
		# se o conteúdo dela (um cartão com 3 botões) não cabe, rola por dentro — sem nunca passar do fundo do ecrã.
		var sobra := area.y - (sb_folha.get_minimum_size().y if sb_folha != null else 0.0)
		if not _encolhida:
			sobra -= (_colunas.get_child(1) as Control).get_combined_minimum_size().y + float(_colunas.get_theme_constant("separation"))
		_rolar_col1.custom_minimum_size = Vector2(0.0, maxf(0.0, minf(_col1.get_combined_minimum_size().y, floorf(sobra))))
	else:
		_col1_rola(false)
		_margem_folha_retrato(false)
		_margem_rolagem_retrato(false)
		var largura_folha := area.x * (1.0 - FRACAO_TABULEIRO)
		if _encolhida:
			largura_folha = largura_col1 + margem * 2.0
		# A barra das abas nunca se corta: a folha alarga o que for preciso (o tabuleiro encolhe).
		if not _encolhida:
			_abas_medidas = _abas.get_tab_bar().get_minimum_size().x
			var largura_abas := _abas_medidas + float(_fonte)
			largura_folha = maxf(largura_folha, largura_col1 + largura_abas + margem * 3.0)
			largura_folha = minf(largura_folha, area.x * 0.85)
		largura_folha = maxf(largura_folha, largura_col1 + margem * 2.0)
		_folha.position = Vector2(area.x - largura_folha, 0.0)
		_folha.size = Vector2(largura_folha, area.y)
		tab = Rect2(Vector2.ZERO, Vector2(area.x - largura_folha, area.y))
	_tabuleiro.position = tab.position
	_tabuleiro.size = tab.size
	# Os controlos da câmara livre estão em «px do site»: em retrato na web, px CSS.
	_livre.ajustar(Rect2(_tabuleiro.position, _tabuleiro.size), _px_css if web_css else _escala)
	# VC15 (layout em retrato, fecha a VC14): na web a caixa vive numa faixa no topo da folha, e o cartão da vez em pé
	# (à vista desde o início da batalha, D-AUD-03) fazia a faixa crescer 84 px CSS e o tabuleiro encolher outro tanto
	# («ia» 114 → 30, cartões 159 → 75 px CSS): na faixa o cartão fica deitado, da altura das duas linhas do nome.
	# Em retrato a faixa tem a largura do ecrã e o texto da caixa vazia estica nela (fica em 2 linhas, como antes).
	_caixa.cartao_deitado = web_css
	_caixa.encher_largura = retrato_web
	_caixa.ajustar(_fonte_caixa())
	_arrumar_cabeca_caixa()
	# F1: os nomes das figuras no tabuleiro com a letra mínima (o SubViewport conta em unidades do ecrã).
	_arena.nome_min_px = (RETRATO_TEXTO_MIN_CSS + 1.0) / _px_css if web_css else 0.0
	_desenhar_ordem()
	# FU-9 (28/11/2026): o aviso ficava por cima do «Entrar na câmera livre» (texto sobre texto, foto 10 desta ordem):
	# desce para debaixo dele.
	var abaixo_entrar := margem * 2.0
	if _livre != null and _livre.entrar_botao != null and _livre.entrar_botao.visible:
		abaixo_entrar = maxf(abaixo_entrar, _livre.position.y + _livre.entrar_botao.position.y + _livre.entrar_botao.size.y + margem)
	_aviso_primeira.position = Vector2(margem * 2.0, abaixo_entrar)
	_aviso_primeira.custom_minimum_size = Vector2(minf(tab.size.x - margem * 4.0, float(_fonte) * 18.0), 0.0)
	_aviso_primeira.size = _aviso_primeira.custom_minimum_size
	# Ordem 34 (N32-1): o bloco dos avisos por cima do tabuleiro; a lista rola até metade da altura.
	if _bloco_avisos:
		var largura_bloco := maxf(minf(tab.size.x - margem * 4.0, float(_fonte) * 24.0), float(_fonte) * 10.0)
		var n_linhas := maxi(_bloco_texto.text.count("\n") + 1, 1)
		var alto := minf(altura_linha * float(n_linhas) * 1.3 + float(_fonte) * 0.5, area.y * 0.5)
		_bloco_rolar.custom_minimum_size = Vector2(largura_bloco - margem * 2.0, alto)
		_bloco_avisos.position = Vector2(margem * 2.0, margem * 2.0)
		_bloco_avisos.custom_minimum_size = Vector2(largura_bloco, 0.0)
		_bloco_avisos.size = _bloco_avisos.get_combined_minimum_size()
	# A letra nova só muda o tamanho mínimo da barra das abas no quadro seguinte: uma segunda passagem.
	if _repassar:
		_repassar = false
	else:
		_repassar = true
		_ao_redimensionar.call_deferred()
	if web_css and OS.has_feature("web") and not _medida_agendada:
		_medida_agendada = true
		get_tree().create_timer(0.5).timeout.connect(_imprimir_medida)


# ---------------------------------------------------------------- F1: o retrato da web (letra e toque em px CSS)

var _medida_agendada := false
var _tema_toque_px := -1.0


## Na web, o devicePixelRatio da página (o Godot conta em px de aparelho; o critério da ordem é em px CSS).
func _ler_dpr_web() -> void:
	if not OS.has_feature("web"):
		return
	var v = JavaScriptBridge.eval("window.devicePixelRatio || 1", true)
	dpr_web = maxf(float(v) if (v is float or v is int) else 1.0, 0.5)


## A área de toque mínima em unidades do ecrã (0 fora do retrato da web).
func _toque_unidades() -> float:
	return ceilf(RETRATO_TOQUE_CSS / _px_css) if web_css else 0.0


## A letra da caixa da ordem: a menor letra dela é LETRA_NOME (0,75) da que recebe; em retrato na web, essa menor
## também tem de dar ≥ 13 px CSS.
func _fonte_caixa() -> int:
	if not web_css:
		return _fonte
	return maxi(_fonte, ceili((RETRATO_TEXTO_MIN_CSS + 0.5) / (_px_css * CaixaOrdem.LETRA_NOME)))


## As abas e as listas dos menus (o «Gráficos») do tamanho do dedo em retrato na web; fora dele, as do tema de sempre.
func _aplicar_tema_toque() -> void:
	var toque := _toque_unidades()
	if is_equal_approx(toque, _tema_toque_px):
		return
	_tema_toque_px = toque
	var padrao := ThemeDB.get_default_theme()
	for nome in ["tab_selected", "tab_unselected", "tab_hovered", "tab_disabled", "tab_focus"]:
		if toque <= 0.0:
			if _tema.has_stylebox(nome, "TabContainer"):
				_tema.clear_stylebox(nome, "TabContainer")
			continue
		var sb: StyleBox = padrao.get_stylebox(nome, "TabContainer").duplicate()
		var alto_letra := (get_theme_default_font().get_height(_fonte) if get_theme_default_font() else _fonte * 1.4)
		var v := maxf(sb.content_margin_top, ceilf((toque - alto_letra) * 0.5))
		sb.content_margin_top = v
		sb.content_margin_bottom = v
		sb.content_margin_left = maxf(sb.content_margin_left, ceilf(5.0 / _px_css))
		sb.content_margin_right = maxf(sb.content_margin_right, ceilf(5.0 / _px_css))
		_tema.set_stylebox(nome, "TabContainer", sb)
	if toque <= 0.0:
		if _tema.has_constant("v_separation", "PopupMenu"):
			_tema.clear_constant("v_separation", "PopupMenu")
	else:
		var alto := get_theme_default_font().get_height(_fonte) if get_theme_default_font() else _fonte * 1.4
		_tema.set_constant("v_separation", "PopupMenu", int(ceilf(maxf(0.0, toque - alto))))


## F1: a cabeça da caixa da ordem («Ordem de turnos · dinâmica (pelas acções) [Modo iniciativa]») numa linha passava
## dos 360 px. Em retrato na web, o «· dinâmica…» desce para a linha de baixo da cabeça (e parte em linhas, se for
## preciso); fora dele volta ao sítio de sempre. Só se muda de lugar: a caixa (hud/caixa_ordem.gd, também do HUD da
## jogadora) não muda.
func _arrumar_cabeca_caixa() -> void:
	var modo := _caixa.find_child("Modo", true, false) as Label
	var cabeca := _caixa.find_child("Cabeca", true, false) as Control
	if modo == null or cabeca == null:
		return
	var col := cabeca.get_parent()
	# FU-1: «Ordem de turnos» e «Modo iniciativa» colavam-se («turnosModo»): em retrato na web, meia letra de
	# intervalo entre os dois; fora dele, o intervalo do tema de sempre.
	if web_css:
		cabeca.add_theme_constant_override("separation", maxi(4, int(round(_fonte_caixa() * 0.6))))
	elif cabeca.has_theme_constant_override("separation"):
		cabeca.remove_theme_constant_override("separation")
	if web_css and modo.get_parent() == cabeca:
		cabeca.remove_child(modo)
		col.add_child(modo)
		col.move_child(modo, cabeca.get_index() + 1)
		modo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	elif not web_css and modo.get_parent() != cabeca:
		modo.get_parent().remove_child(modo)
		cabeca.add_child(modo)
		cabeca.move_child(modo, 1)
		modo.autowrap_mode = TextServer.AUTOWRAP_OFF


## As abas curtas («Agir», «Sala», «Mesa») ficavam mais estreitas do que o dedo e as 6 já quase enchem os 360 px: em
## retrato na web, só as que não chegam a 44 px CSS ganham espaços inquebráveis dos dois lados do título. Fora do
## retrato, os títulos de sempre.
func _aplicar_abas_toque() -> void:
	var toque := _toque_unidades()
	var barra := _abas.get_tab_bar()
	var fonte := barra.get_theme_font("font")
	var tam := barra.get_theme_font_size("font_size")
	var sb := barra.get_theme_stylebox("tab_unselected")
	var lados := (sb.content_margin_left + sb.content_margin_right) if sb != null else 0.0
	for i in _abas.get_tab_count():
		var no := _abas.get_tab_control(i)
		# FU-11: o título de sempre fica em meta, e também o que se pôs; se o título à vista já não é nenhum dos dois,
		# alguém o mudou durante o jogo — esse passa a ser o de sempre (antes, repunha-se o título velho por cima).
		var atual := _abas.get_tab_title(i)
		if not no.has_meta("f1_titulo") or (atual != str(no.get_meta("f1_titulo")) and atual != str(no.get_meta("f1_posto", ""))):
			no.set_meta("f1_titulo", atual)
		var titulo: String = no.get_meta("f1_titulo")
		if toque > 0.0 and fonte != null:
			while fonte.get_string_size(titulo, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x + lados < toque:
				titulo = " " + titulo + " "
		no.set_meta("f1_posto", titulo)
		if atual != titulo:
			_abas.set_tab_title(i, titulo)


## Botões, campos e escolhas do ecrã do Mestre com ≥ 44 px CSS de lado em retrato na web; fora dele, o tamanho que
## tinham. Os da câmara livre medem-se sozinhos (`_livre.ajustar`), os 3 do cartão também (acima).
func _ajustar_toques(no: Node) -> void:
	if no == _livre or no == _retratos:
		return
	if no is Control and (no is BaseButton or no is LineEdit) and not (no is Button and _botoes.has(no)):
		_ajustar_toque(no as Control)
	for c in no.get_children():
		_ajustar_toques(c)


func _ajustar_toque(c: Control) -> void:
	var toque := _toque_unidades()
	if toque > 0.0:
		if not c.has_meta("f1_minimo"):
			c.set_meta("f1_minimo", c.custom_minimum_size)
		var orig: Vector2 = c.get_meta("f1_minimo")
		c.custom_minimum_size = Vector2(maxf(orig.x, toque), maxf(orig.y, toque))
	elif c.has_meta("f1_minimo"):
		c.custom_minimum_size = c.get_meta("f1_minimo")
		c.remove_meta("f1_minimo")


func _ao_no_novo(n: Node) -> void:
	if not web_css or not (n is BaseButton or n is LineEdit) or (n is Button and _botoes.has(n)):
		return
	if not is_ancestor_of(n) or (_livre != null and _livre.is_ancestor_of(n)):
		return
	# FU-11: como em `_ajustar_toques`, os nós dos retratos (fora do ecrã, só fazem as imagens da caixa) não contam.
	if _retratos != null and _retratos.is_ancestor_of(n):
		return
	_ajustar_toque.call_deferred(n)
	# R1 (FU-1 volta 2): o botão novo dentro de uma lista que rola da folha deixa o dedo rolar a lista.
	if web_css and n is BaseButton and _folha.is_ancestor_of(n):
		var pai := n.get_parent()
		while pai != null and pai != _folha:
			if pai is ScrollContainer:
				_dedo_rola(n as Control, true)
				break
			pai = pai.get_parent()


## FU-1: as caixas 2D que estão à vista por cima do tabuleiro (unidades do ecrã): a caixa da ordem, os controlos da
## câmara livre, o aviso da 1.ª entrada e o bloco dos avisos.
func caixas_sobre_tabuleiro() -> Array[Rect2]:
	var r: Array[Rect2] = []
	if _livre == null:
		return r
	var nos: Array = [_caixa, _aviso_primeira, _bloco_avisos, _livre.entrar_botao, _livre.sair_botao, _livre.dica,
		_livre.manipulo, _livre.sobe_botao, _livre.desce_botao, _livre.vel_caixa]
	for n in nos:
		var c := n as Control
		if c != null and is_instance_valid(c) and c.is_visible_in_tree():
			r.append(c.get_global_rect())
	return r


## FU-1: em retrato na web, os nomes das figuras desviam-se das caixas por cima do tabuleiro e ficam dentro dele
## (arena_mestre.gd / nomes_sem_sobrepor.gd); fora dele, como sempre. A cada quadro (as caixas e a câmara mexem-se).
func _dar_caixas_aos_nomes() -> void:
	if _arena == null or _tabuleiro == null:
		return
	if not web_css:
		if _arena.nomes_dentro or not _arena.obstaculos_nomes.is_empty():
			_arena.obstaculos_nomes = []
			_arena.nomes_dentro = false
		if _arena.camera != null and _arena.camera.desvio_ecra != Vector2.ZERO:
			_arena.camera.desvio_ecra = Vector2.ZERO
		if _aviso_nomes != null and _aviso_nomes.visible:
			_aviso_nomes.visible = false
		_arena.livre_olha_figuras = false
		return
	var tr := _tabuleiro.get_global_rect()
	var sv := _arena.get_viewport() as SubViewport
	if sv == null or tr.size.x <= 0.0 or tr.size.y <= 0.0:
		return
	_enquadrar_figuras_retrato(tr)
	var esc := Vector2(sv.size) / tr.size
	var obs: Array = []
	# O sítio do indicador dos nomes escondidos fica sempre reservado (à vista ou não): assim os nomes não mudam de
	# sítio quando ele aparece (sem isto, um nome podia ficar debaixo dele no quadro em que aparecia).
	var gs: Array[Rect2] = caixas_sobre_tabuleiro()
	gs.append(_sitio_aviso_nomes(tr))
	for g in gs:
		var o := g.intersection(tr)
		if o.has_area():
			obs.append(Rect2((o.position - tr.position) * esc, o.size * esc))
	_arena.obstaculos_nomes = obs
	_arena.nomes_dentro = true
	_arena.livre_olha_figuras = true
	_indicar_nomes_escondidos(tr)


## FU-1 volta 2: quantos nomes de figuras estão fora da vista agora — escondidos por não caberem entre as caixas
## (META_OCULTO) ou com a figura fora da câmara (META_FORA, ex.: o Mestre arrastou o tabuleiro): os metas que
## nomes_sem_sobrepor.gd põe. Nenhum deles fica sem o indicador.
func nomes_escondidos() -> Array:
	var r: Array = []
	if _arena == null:
		return r
	for no in _arena._nos.values():
		var l := (no as Node).get_node_or_null("Rotulo") as Label3D if is_instance_valid(no) else null
		if l != null and (l.has_meta(NomesSemSobrepor.META_OCULTO) or l.has_meta(NomesSemSobrepor.META_FORA)):
			r.append(l.text)
	return r


## FU-1 volta 2: o indicador no canto de cima, à direita, do tabuleiro (o sítio é o de `_sitio_aviso_nomes`: o livre mais
## perto desse canto, sem cobrir nenhum controlo) — à vista enquanto houver nomes escondidos.
func _indicar_nomes_escondidos(tr: Rect2) -> void:
	var n := nomes_escondidos().size()
	var ver := web_css and n > 0
	if not ver:
		if _aviso_nomes.visible:
			_aviso_nomes.visible = false
		return
	var texto := AVISO_NOMES_1 if n == 1 else AVISO_NOMES_N % n
	if _aviso_nomes_texto.text != texto:
		_aviso_nomes_texto.text = texto
	var r := _sitio_aviso_nomes(tr)
	_aviso_nomes.size = r.size
	_aviso_nomes.position = r.position
	_aviso_nomes.visible = true


## FU-1 volta 2: o sítio do indicador — no canto de cima, à direita, do tabuleiro: na fila do «Entrar na câmera livre»
## (a câmara do jogo enquadra as figuras e os nomes por baixo dela); na câmara livre, por baixo dos controlos de cima.
## O tamanho é o do texto mais comprido que pode ter (o sítio não muda com o número).
func _sitio_aviso_nomes(tr: Rect2) -> Rect2:
	var margem := float(_fonte) * 0.5
	var fonte := _aviso_nomes_texto.get_theme_font("font")
	var letra := _aviso_nomes_texto.get_theme_font_size("font_size")
	var tam := fonte.get_string_size(AVISO_NOMES_N % 99, HORIZONTAL_ALIGNMENT_LEFT, -1, letra) if fonte != null else Vector2(float(_fonte) * 12.0, float(_fonte) * 1.4)
	tam.y = maxf(tam.y, fonte.get_height(letra) if fonte != null else 0.0)
	var sb := _aviso_nomes.get_theme_stylebox("panel")
	if sb != null:
		tam += sb.get_minimum_size()
	tam = tam.ceil()
	var y := tr.position.y + margem * 2.0
	if _livre.entrar_botao != null and _livre.entrar_botao.is_visible_in_tree():
		var e := _livre.entrar_botao.get_global_rect()
		y = e.position.y + maxf(0.0, (e.size.y - tam.y) * 0.5)
	else:
		for n in [_livre.sair_botao, _livre.dica]:
			var c := n as Control
			if c != null and c.is_visible_in_tree():
				y = maxf(y, c.get_global_rect().end.y + margem)
	var pref := Rect2(Vector2(tr.end.x - tam.x - margem * 2.0, y), tam)
	# FU-1 VOLTA 3 (F2, 30/11/2026): o indicador nunca cobre um controlo do tabuleiro. Na câmara livre em retrato o
	# sítio de cima à direita caía em cima do «+» (subir) — foto 04f da volta 2. Se o sítio preferido toca num controlo
	# (com a margem), procura-se o sítio livre mais perto dele dentro do tabuleiro, numa grelha de meia margem.
	var ctl := _controlos_do_tabuleiro()
	if _aviso_livre(pref, ctl, margem):
		return pref
	# A procura só se refaz quando o tabuleiro, o tamanho ou os controlos mudam (corre a cada quadro).
	var chave := [tr, pref, ctl]
	if chave == _sitio_aviso_chave:
		return _sitio_aviso_cache
	var melhor := pref
	var melhor_d := INF
	var passo := maxf(1.0, margem * 0.5)
	var yy := tr.position.y + margem
	while yy + tam.y + margem <= tr.end.y:
		var xx := tr.position.x + margem
		while xx + tam.x + margem <= tr.end.x:
			var r := Rect2(Vector2(xx, yy), tam)
			var dd := r.position.distance_squared_to(pref.position)
			if dd < melhor_d and _aviso_livre(r, ctl, margem):
				melhor = r
				melhor_d = dd
			xx += passo
		yy += passo
	_sitio_aviso_chave = chave
	_sitio_aviso_cache = melhor
	return melhor


var _sitio_aviso_chave: Array = []
var _sitio_aviso_cache := Rect2()


## FU-1 VOLTA 3 (F2): os controlos que ficam por cima do tabuleiro, com o nome que a medida dá (o indicador não pode
## cobrir nenhum: o Mestre tocava no indicador em vez do botão).
func _controlos_do_tabuleiro() -> Array:
	var r: Array = []
	if _livre == null:
		return r
	for par in [["caixa da ordem", _caixa], ["Entrar na câmera livre", _livre.entrar_botao], ["Voltar à câmera do jogo", _livre.sair_botao],
			["dica", _livre.dica], ["manípulo", _livre.manipulo], ["+ (subir)", _livre.sobe_botao], ["− (descer)", _livre.desce_botao],
			["1×/2×/4×", _livre.vel_caixa], ["aviso da 1.ª entrada", _aviso_primeira], ["avisos", _bloco_avisos]]:
		var c := par[1] as Control
		if c != null and is_instance_valid(c) and c.is_visible_in_tree():
			r.append([par[0], c.get_global_rect()])
	return r


func _aviso_livre(r: Rect2, ctl: Array, margem: float) -> bool:
	var g := r.grow(margem * 0.5)
	for par in ctl:
		if g.intersects(par[1]):
			return false
	return true


## FU-1 volta 2 (29/11/2026): em retrato na web, a câmara do jogo (Fixa, enquanto o Mestre não a arrastar nem rodar)
## olha para o meio das figuras colocadas e desloca a imagem na vertical até o conjunto das figuras e dos nomes (os
## nomes sobem uns por cima dos outros quando as figuras estão juntas) ficar ao meio da zona livre do tabuleiro (por
## baixo do «Entrar na câmera livre»). Mexida pelo Mestre, fica onde ele a pôs (com o último desvio); escolher um modo
## volta a enquadrar as figuras. Antes (FU-1 da 1.ª volta) a câmara olhava para o meio da grelha e a caixa da ordem
## tapava o resto: 2 dos 4 nomes da fixture escondiam-se.
func _enquadrar_figuras_retrato(tr: Rect2) -> void:
	var cam = _arena.camera
	if cam == null or cam.mexida or cam.modo == cam.Modo.PANORAMA or _arena.camara_livre_ativa():
		return
	var sv := _arena.get_viewport() as SubViewport
	var cam_ativa := _arena.get_viewport().get_camera_3d()
	if sv == null or cam_ativa != cam or tr.size.y <= 0.0:
		return
	var topo := 0.0
	# ORDEM PAISAGEM: em paisagem na web a caixa da ordem fica no tabuleiro (por baixo do «Entrar»): a zona livre das
	# figuras começa por baixo dela. Em retrato a caixa está na folha (não toca no tabuleiro) e não conta.
	for n in [_livre.entrar_botao, _livre.sair_botao, _livre.dica, _caixa]:
		var c := n as Control
		if c != null and c.is_visible_in_tree() and c.get_global_rect().intersects(tr):
			topo = maxf(topo, c.get_global_rect().end.y - tr.position.y + float(_fonte) * 0.5)
	topo = clampf(topo, 0.0, tr.size.y * 0.5)
	var caixa := AABB()
	var n_fig := 0
	var esc := tr.size / Vector2(sv.size)
	var conjunto := Rect2()
	var tem_conjunto := false
	for no in _arena._nos.values():
		var f := no as Node3D
		if f == null or not is_instance_valid(f) or not f.is_visible_in_tree():
			continue
		caixa = AABB(f.global_position, Vector3.ZERO) if n_fig == 0 else caixa.expand(f.global_position)
		n_fig += 1
		var pontos: Array[Vector2] = []
		if not cam.is_position_behind(f.global_position):
			pontos.append(cam.unproject_position(f.global_position) * esc)
		var l := f.get_node_or_null("Rotulo") as Label3D
		if l != null:
			# FU-1 VOLTA 3 (30/11/2026): o nome conta no sítio NATURAL (sem o empurrão para dentro, visível ou não), não
			# na caixa arrumada. Com a arrumada, no zoom 3,0 a câmara não parava: andava, um nome deixava de caber (ou a
			# figura saía), a caixa dele sumia do conjunto, o centro saltava e a câmara voltava — um ciclo de 3 quadros,
			# com os nomes a piscar (sonda_zoom3_varrer.gd: 8 de 52 partidas). O arranjo dos nomes não muda.
			var cx := NomesSemSobrepor.caixa_natural(l, cam)
			if cx.has_area():
				pontos.append(cx.position * esc)
				pontos.append(cx.end * esc)
			elif not cam.is_position_behind(l.global_position):
				pontos.append(cam.unproject_position(l.global_position) * esc)
		for pt in pontos:
			conjunto = Rect2(pt, Vector2.ZERO) if not tem_conjunto else conjunto.expand(pt)
			tem_conjunto = true
	if n_fig == 0 or not tem_conjunto:
		return
	_afastar_para_os_nomes(tr, esc)
	var meio := caixa.get_center()
	if not Vector2(cam.foco.x, cam.foco.z).is_equal_approx(Vector2(meio.x, meio.z)):
		cam.focar(meio)
	# Quanto falta (px do ecrã) para o conjunto ficar ao meio da zona livre; metade por quadro (sem saltos).
	var falta := (topo + tr.size.y) * 0.5 - conjunto.get_center().y
	# E na horizontal: o conjunto ao meio da largura (um nome comprido por cima de uma figura perto da borda era
	# empurrado para dentro — deixava de estar por cima da figura).
	var falta_x := tr.size.x * 0.5 - conjunto.get_center().x
	if absf(falta) < 0.5 and absf(falta_x) < 0.5:
		return
	var d: Vector2 = cam.desvio_ecra
	d.y = clampf(d.y + 0.5 * falta / (tr.size.y * 0.5), -0.9, 0.9)
	d.x = clampf(d.x + 0.5 * falta_x / (tr.size.x * 0.5), -0.9, 0.9)
	cam.desvio_ecra = d


## ORDEM PAISAGEM (29/11/2026): em paisagem na web o tabuleiro é estreito (~276 px CSS com as abas à vista): com o
## zoom por omissão, as figuras e os nomes no sítio natural (por cima de cada figura) ficavam mais largos do que ele e
## os das pontas eram empurrados para dentro (descolados das figuras). Com o zoom por omissão, a câmara afasta-se um
## pouco até caberem (e volta a chegar-se quando sobra largura); com outro zoom (o Mestre fez pinça) ou no retrato, nada.
## A largura conta-se sem o empurrão para dentro (o `offset` horizontal que nomes_sem_sobrepor.gd põe).
const AFASTAR_MAX := 2.0


func _afastar_para_os_nomes(tr: Rect2, esc: Vector2) -> void:
	var cam = _arena.camera
	if retrato_web or not web_css or cam.modo != cam.Modo.FIXA or not is_equal_approx(cam.zoom, cam.ZOOM_PADRAO):
		if cam.afastar_ecra != 1.0:
			cam.afastar_ecra = 1.0
		return
	var x0 := INF
	var x1 := -INF
	for no in _arena._nos.values():
		var f := no as Node3D
		if f == null or not is_instance_valid(f) or not f.is_visible_in_tree():
			continue
		var l := f.get_node_or_null("Rotulo") as Label3D
		if l == null or cam.is_position_behind(l.global_position):
			continue
		var cx := NomesSemSobrepor.caixa_no_ecra(l, cam)
		if not cx.has_area():
			continue
		var p0: Vector2 = cam.unproject_position(l.global_position)
		var px_dir: float = cam.unproject_position(l.global_position + cam.global_basis.x).distance_to(p0)
		var nx := cx.position.x - l.offset.x * l.pixel_size * px_dir
		x0 = minf(x0, nx * esc.x)
		x1 = maxf(x1, (nx + cx.size.x) * esc.x)
	if x1 <= x0:
		return
	var livre := tr.size.x - float(_fonte) * 2.0
	var w := x1 - x0
	if w > livre and cam.afastar_ecra < AFASTAR_MAX:
		cam.afastar_ecra = minf(AFASTAR_MAX, cam.afastar_ecra * 1.03)
	elif w < livre * 0.85 and cam.afastar_ecra > 1.0:
		cam.afastar_ecra = maxf(1.0, cam.afastar_ecra / 1.03)


## FU-1: os nomes das figuras que estão à vista, com a caixa do texto no ecrã (unidades do ecrã, não px do tabuleiro).
func nomes_no_ecra() -> Array:
	var r: Array = []
	if _arena == null or _tabuleiro == null:
		return r
	var cam := _arena.get_viewport().get_camera_3d()
	var tr := _tabuleiro.get_global_rect()
	var sv := _arena.get_viewport() as SubViewport
	if cam == null or sv == null or sv.size.x <= 0 or sv.size.y <= 0:
		return r
	var esc := tr.size / Vector2(sv.size)
	for no in _arena.find_children("Rotulo", "Label3D", true, false):
		var l := no as Label3D
		var cx := NomesSemSobrepor.caixa_no_ecra(l, cam)
		if not cx.has_area():
			continue
		var g := Rect2(tr.position + cx.position * esc, cx.size * esc)
		if not g.intersects(tr):
			continue
		r.append({"texto": l.text, "rect": g, "no": l})
	return r


## FU-1 VOLTA 4 (30/11/2026, D-col): o desvio de um nome no ecrã, em px CSS — o `offset` do Label3D (px da letra, no
## plano virado para a câmara) levado ao ecrã como em `NomesSemSobrepor.caixa_no_ecra`, e do viewport da arena ao ecrã
## do Mestre como em `nomes_no_ecra`. x positivo: para a direita; y positivo: para baixo. {"nome", "id", "dx", "dy"}.
## FU-1 VOLTA 5 (30/11/2026, FU-2): `id` é o id da figura (o da vista do Mestre): duas figuras com o mesmo nome (na mesa
## de prova, a Arqueira e a Batedora levam a mesma ficha, «Arqueira de Bancada») distinguem-se pelo id.
func _desvio_css(l: Label3D, cam: Camera3D, tr: Rect2, k: float, id: String) -> Dictionary:
	var sv := _arena.get_viewport() as SubViewport
	var esc := tr.size / Vector2(sv.size) if sv != null and sv.size.x > 0 and sv.size.y > 0 else Vector2.ONE
	var p := cam.unproject_position(l.global_position)
	var px_dir := cam.unproject_position(l.global_position + cam.global_basis.x).distance_to(p)
	var px_cam_cima := cam.unproject_position(l.global_position + cam.global_basis.y).distance_to(p)
	return {"nome": l.text, "id": id, "dx": snappedf(l.offset.x * l.pixel_size * px_dir * esc.x * k, 0.01),
		"dy": snappedf(-l.offset.y * l.pixel_size * px_cam_cima * esc.y * k, 0.01)}


## ORDEM PAISAGEM (29/11/2026): na web a caixa da ordem (compacta) fica na faixa do topo da folha: nenhum texto da
## folha à vista pode ficar debaixo dela (ao rodar o celular, a faixa ficava mais baixa do que a caixa e a caixa tapava
## o «Nada por decidir.» — a foto web-09 da prova web; a medida não o via). Conta os textos (os glifos, cortados pela
## lista que rola onde estão) que a caixa tapa. A expandida (aberta pelo toque) cresce por cima da folha de propósito.
func _textos_sob_caixa(r: Dictionary) -> void:
	if not web_css or _caixa == null or not _caixa.is_visible_in_tree() or _caixa.expandida():
		return
	var rc := _caixa.get_global_rect()
	for no in _folha.find_children("*", "Control", true, false):
		var c := no as Control
		if not c.is_visible_in_tree() or not (c is Label or c is Button):
			continue
		var texto: String = c.text
		var tam := c.get_theme_font_size("font_size")
		if texto.strip_edges() == "" or tam <= 0:
			continue
		var g: Rect2 = _glifos(c, texto, tam)
		var pai := c.get_parent()
		while pai != null and pai != _folha:
			if pai is ScrollContainer:
				g = g.intersection((pai as Control).get_global_rect())
				break
			pai = pai.get_parent()
		if g.has_area() and g.intersects(rc):
			r["textos_sob_caixa"] += 1
			r["texto_sob_caixa"] = "%s × caixa %s" % [str(get_path_to(c)), rc]


## F1: a medida do critério, em px CSS, de tudo o que está à vista no ecrã do Mestre: a menor letra de texto não vazio
## e o menor lado de botão/aba/campo. Usada pelos testes e impressa na consola na web (a prova do CI lê-a).
## FU-2: o `fora` mede a extensão do TEXTO (os glifos, com a letra e o alinhamento do controlo), não só o rectângulo
## do controlo: o que passa de uma das quatro bordas do ecrã ou, pelos lados, do contentor que o corta (ex.: a aba que
## rola — por baixo rola-se), e os nomes 3D que passam do tabuleiro. FU-1: `nomes_sobre_caixas` conta os nomes 3D à
## vista que cruzam uma caixa por cima do tabuleiro (tem de ser 0).
func medir_ecra() -> Dictionary:
	var dpr := dpr_web if dpr_web > 0.0 else 1.0
	var r := {"retrato_web": retrato_web, "web_css": web_css, "dpr": dpr, "texto_min_css": INF, "texto_min_no": "", "toque_min_css": INF,
		"toque_min_no": "", "folha": [], "tabuleiro": [], "n_textos": 0, "n_toques": 0, "fora_css": 0.0, "fora_no": "",
		"n_nomes": 0, "nomes_sobre_caixas": 0, "nome_sobre_caixa": "", "nomes": [],
		"n_nomes_total": 0, "nomes_escondidos": [], "nomes_fora_do_tabuleiro": [], "n_nomes_colados": 0,
		"nomes_descolados": [], "aviso_nomes": false, "glifos_em_falta": [], "textos_sob_caixa": 0, "texto_sob_caixa": "", "aviso_sobre": "",
		"aviso_sitio_sobre": "", "aviso_sitio": [], "nomes_desvio": [], "escondidos_id": [], "colados_id": []}
	var k := get_viewport().get_final_transform().get_scale().y / dpr  # unidades → px CSS
	_medir_no(self, k, r, get_viewport_rect(), false)
	_textos_sob_caixa(r)
	# Os nomes das figuras (Label3D no tabuleiro): a letra no ecrã = font_size × pixel_size × px do viewport por metro.
	var cam := _arena.get_viewport().get_camera_3d()
	var tr := _tabuleiro.get_global_rect()
	var esc_sv := tr.size.y / maxf(1.0, float(_arena.get_viewport().size.y))
	var caixas: Array[Rect2] = []
	var com_aviso := caixas_sobre_tabuleiro()
	if _aviso_nomes != null and _aviso_nomes.is_visible_in_tree():
		com_aviso.append(_aviso_nomes.get_global_rect())
	for g0 in com_aviso:
		# FU-1 volta 2: só a parte de cada caixa que está POR CIMA do tabuleiro (a caixa da ordem em retrato está na folha).
		var g1 := g0.intersection(tr)
		if g1.has_area():
			caixas.append(g1)
	for item in nomes_no_ecra():
		var l: Label3D = item["no"]
		var g: Rect2 = item["rect"]
		var p := cam.unproject_position(l.global_position)
		var px_por_m := cam.unproject_position(l.global_position + cam.global_basis.y).distance_to(p)
		var css := float(l.font_size) * l.pixel_size * px_por_m * esc_sv * k
		r["n_textos"] += 1
		r["n_nomes"] += 1
		r["nomes"].append({"texto": l.text, "css": [snappedf(g.position.x * k, 0.01), snappedf(g.position.y * k, 0.01),
			snappedf(g.size.x * k, 0.01), snappedf(g.size.y * k, 0.01)]})
		if css < r["texto_min_css"]:
			r["texto_min_css"] = css
			r["texto_min_no"] = "nome 3D «%s»" % l.text
		_glifos_em_falta(l.font if l.font != null else ThemeDB.fallback_font, l.text, "nome 3D", r)
		_contar_fora(g, tr.intersection(get_viewport_rect()), k, "nome 3D «%s»" % l.text, r)
		for cx in caixas:
			if g.intersects(cx):
				r["nomes_sobre_caixas"] += 1
				r["nome_sobre_caixa"] = "nome 3D «%s» %s × caixa %s" % [l.text, g, cx]
				break
	# FU-1 volta 2 (29/11/2026): o denominador é o TOTAL de nomes da cena (todas as figuras com nome), não só os que se
	# vêem — a 1.ª volta contava só os à vista e um nome bastava para passar. Cada nome é: à vista (e então colado à
	# figura ou desviado), escondido por não caber entre as caixas (o meta) ou fora do tabuleiro (a câmara não o
	# apanha). «Colado»: por cima da sua figura, sem desvio para o lado nem para baixo (subir por cima do nome da figura
	# da frente é o arranjo de sempre).
	var vistos := {}
	for item in nomes_no_ecra():
		vistos[item["no"]] = item["rect"]
	for fid in _arena._nos:
		var no = _arena._nos[fid]
		if not is_instance_valid(no):
			continue
		var l := (no as Node).get_node_or_null("Rotulo") as Label3D
		if l == null or l.text.strip_edges() == "" or not (no as Node3D).is_visible_in_tree():
			continue
		r["n_nomes_total"] += 1
		if vistos.has(l):
			if absf(l.offset.x) < 0.5 and l.offset.y > -0.5:
				r["n_nomes_colados"] += 1
				# FU-1 VOLTA 6 (02/12/2026, FU-2): o colado também com o id da figura e o desvio (o mesmo `_desvio_css`): quem
				# está à vista diz-se por medida directa, não por eliminação dos descolados e escondidos.
				r["colados_id"].append(_desvio_css(l, cam, tr, k, str(fid)))
			else:
				r["nomes_descolados"].append(l.text)
				# FU-1 VOLTA 4 (30/11/2026, D-col): o desvio do nome descolado, medido — o `offset` do Label3D (o
				# empurrão do arranjo: para dentro pelos lados, ou para baixo de uma caixa) em px CSS no ecrã; x para a
				# direita, y para baixo. A subida por cima do nome da figura da frente não é desvio (é o arranjo de sempre).
				# FU-1 VOLTA 5 (FU-2): com o id da figura (dois nomes iguais distinguem-se).
				r["nomes_desvio"].append(_desvio_css(l, cam, tr, k, str(fid)))
		elif l.has_meta(NomesSemSobrepor.META_OCULTO):
			r["nomes_escondidos"].append(l.text)
			r["escondidos_id"].append({"nome": l.text, "id": str(fid)})
		else:
			r["nomes_fora_do_tabuleiro"].append(l.text)
	r["aviso_nomes"] = _aviso_nomes != null and _aviso_nomes.is_visible_in_tree()
	# FU-1 VOLTA 3 (F2): o controlo que o indicador cobre (vazio: nenhum).
	if r["aviso_nomes"]:
		var ga := _aviso_nomes.get_global_rect()
		for par in _controlos_do_tabuleiro():
			if ga.intersects(par[1]):
				r["aviso_sobre"] = str(par[0])
				break
	# PAISAGEM VOLTA 2 (F1, 30/11/2026): o SÍTIO do indicador (o que fica reservado para ele, à vista ou não) também não
	# cobre nenhum controlo. Assim a guarda vale em todos os estados, mesmo nos que não têm nomes escondidos (antes, com
	# o indicador apagado, `aviso_sobre` dava sempre «nenhum» e não provava nada sobre onde ele ia aparecer).
	if web_css and _aviso_nomes != null:
		var gs := _sitio_aviso_nomes(tr)
		r["aviso_sitio"] = [snappedf(gs.position.x * k, 0.01), snappedf(gs.position.y * k, 0.01), snappedf(gs.size.x * k, 0.01), snappedf(gs.size.y * k, 0.01)]
		for par in _controlos_do_tabuleiro():
			if gs.intersects(par[1]):
				r["aviso_sitio_sobre"] = str(par[0])
				break
	var fr := _folha.get_global_rect()
	r["folha"] = [roundi(fr.position.x * k), roundi(fr.position.y * k), roundi(fr.size.x * k), roundi(fr.size.y * k)]
	r["tabuleiro"] = [roundi(tr.position.x * k), roundi(tr.position.y * k), roundi(tr.size.x * k), roundi(tr.size.y * k)]
	return r


## FU-2: quanto o rectângulo `g` (unidades do ecrã) passa para fora de `vis` (a área à vista: o ecrã cortado pelos
## contentores que cortam o que têm dentro), em px CSS. As quatro bordas, menos em cima e em baixo quando `rola`: o
## que está dentro de uma lista que rola na vertical vê-se a rolar (FU-9: a borda de baixo do ecrã conta no resto).
func _contar_fora(g: Rect2, vis: Rect2, k: float, nome: String, r: Dictionary, rola := false) -> void:
	var f := maxf(vis.position.x - g.position.x, g.end.x - vis.end.x)
	if not rola:
		f = maxf(f, maxf(vis.position.y - g.position.y, g.end.y - vis.end.y))
	f *= k
	if f > r["fora_css"]:
		r["fora_css"] = f
		r["fora_no"] = nome


## FU-2: o rectângulo dos glifos do texto de um Label/Button numa linha (unidades do ecrã): a largura do texto com a
## letra do controlo, posta pelo alinhamento dentro da área de conteúdo. O texto que se corta ou parte em linhas
## dentro do controlo (clip_text, reticências, autowrap) fica dentro do controlo.
func _glifos(c: Control, texto: String, tam: int) -> Rect2:
	var g := c.get_global_rect()
	var esc := c.get_global_transform().get_scale()
	var fonte := c.get_theme_font("font")
	if fonte == null or texto == "":
		return g
	var largura := 0.0
	for linha in texto.split("\n"):
		largura = maxf(largura, fonte.get_string_size(linha, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x)
	var esq := 0.0
	var dir := 0.0
	var alinh := HORIZONTAL_ALIGNMENT_LEFT
	if c is Label:
		var l := c as Label
		if l.autowrap_mode != TextServer.AUTOWRAP_OFF or l.clip_text or l.text_overrun_behavior != TextServer.OVERRUN_NO_TRIMMING:
			return g
		alinh = l.horizontal_alignment
		var sb := l.get_theme_stylebox("normal")
		if sb != null:
			esq = sb.get_margin(SIDE_LEFT)
			dir = sb.get_margin(SIDE_RIGHT)
	elif c is Button:
		var b := c as Button
		if b.clip_text or b.text_overrun_behavior != TextServer.OVERRUN_NO_TRIMMING or b.autowrap_mode != TextServer.AUTOWRAP_OFF:
			return g
		alinh = b.alignment
		var sb := b.get_theme_stylebox("normal")
		if sb != null:
			esq = sb.get_margin(SIDE_LEFT)
			dir = sb.get_margin(SIDE_RIGHT)
		if b.icon != null:
			esq += float(b.icon.get_width()) + float(b.get_theme_constant("h_separation"))
	else:
		return g
	var dentro := c.size.x - esq - dir
	var x := esq
	if alinh == HORIZONTAL_ALIGNMENT_CENTER:
		x = esq + (dentro - largura) * 0.5
	elif alinh == HORIZONTAL_ALIGNMENT_RIGHT:
		x = c.size.x - dir - largura
	return Rect2(g.position.x + x * esc.x, g.position.y, largura * esc.x, g.size.y)


## R3 (FU-1 volta 2): junta a `r["glifos_em_falta"]` cada letra de `texto` que a `fonte` (e as letras de recurso dela)
## não tem.
func _glifos_em_falta(fonte: Font, texto: String, nome: String, r: Dictionary) -> void:
	if fonte == null:
		return
	for i in texto.length():
		var ch := texto.unicode_at(i)
		if ch <= 32 or ch == 0xA0:
			continue
		if not _tem_glifo(fonte, ch, 0):
			r["glifos_em_falta"].append("%s «%s» (U+%04X)" % [nome, String.chr(ch), ch])


static func _tem_glifo(fonte: Font, ch: int, fundo: int) -> bool:
	if fonte.has_char(ch):
		return true
	if fundo < 4:
		for f in fonte.fallbacks:
			if f != null and _tem_glifo(f, ch, fundo + 1):
				return true
	return false


## FU-2: a folga mínima, em px CSS, entre o glifo de um texto numa linha e a borda à vista (ecrã, contentor que
## corta, barra de rolar).
const FOLGA_GLIFO_CSS := 2.0


func _medir_no(no: Node, k: float, r: Dictionary, vis: Rect2, rola: bool) -> void:
	if no is CanvasItem and not (no as CanvasItem).is_visible_in_tree():
		return
	if no is Control:
		var c := no as Control
		var esc := c.get_global_transform().get_scale().y
		var texto := ""
		var tam := 0
		if c is Label:
			texto = (c as Label).text
			tam = c.get_theme_font_size("font_size")
		elif c is Button:
			texto = (c as Button).text
			tam = c.get_theme_font_size("font_size")
		elif c is LineEdit:
			texto = (c as LineEdit).text + (c as LineEdit).placeholder_text
			tam = c.get_theme_font_size("font_size")
		elif c is TabBar:
			texto = "abas"
			tam = c.get_theme_font_size("font_size")
		if (texto.strip_edges() != "" and tam > 0) or c is BaseButton:
			# Nada que se lê ou se toca passa da borda do ecrã nem do contentor que o corta: o rectângulo do controlo e
			# (FU-2) a extensão dos glifos do texto.
			var nome := str(get_path_to(c))
			_contar_fora(c.get_global_rect(), vis, k, nome, r, rola)
			if texto.strip_edges() != "" and tam > 0 and (c is Label or c is Button):
				# O fim do glifo medido (texto numa linha, não cortado pelo próprio controlo) não pode chegar a menos de
				# FOLGA_GLIFO_CSS da borda à vista: encostado, o último glifo corta-se no celular (o «r» do «Procurar»
				# na captura 06 da F1 acabava exactamente na borda). O começo da linha pode encostar (alinhado à esquerda).
				var gl := _glifos(c, texto, tam)
				if gl != c.get_global_rect():
					gl = gl.grow_side(SIDE_RIGHT, FOLGA_GLIFO_CSS / k)
				_contar_fora(gl, vis, k, nome + " (texto)", r, rola)
			if c is TabBar:
				var tb := c as TabBar
				for i in tb.tab_count:
					var rr := tb.get_tab_rect(i)
					_contar_fora(Rect2(c.get_global_rect().position + rr.position * esc, rr.size * esc), vis, k, "%s[aba %d]" % [nome, i], r, rola)
		if texto.strip_edges() != "" and tam > 0 and (c is Label or c is Button or c is LineEdit):
			# R3 (FU-1 volta 2): os glifos DESENHADOS — cada letra do texto tem de existir na letra do controlo (ou numa
			# das letras de recurso dela); na web não há letras do sistema e o que falta sai um quadrado.
			_glifos_em_falta(c.get_theme_font("font"), texto, str(get_path_to(c)), r)
		if texto.strip_edges() != "" and tam > 0:
			var css := float(tam) * esc * k
			r["n_textos"] += 1
			if css < r["texto_min_css"]:
				r["texto_min_css"] = css
				r["texto_min_no"] = str(get_path_to(c))
		if c is BaseButton or c is LineEdit:
			var lado := minf(c.size.x, c.size.y) * esc * k
			r["n_toques"] += 1
			if lado < r["toque_min_css"]:
				r["toque_min_css"] = lado
				r["toque_min_no"] = str(get_path_to(c))
		if c is TabBar:
			var tb := c as TabBar
			for i in tb.tab_count:
				var rr := tb.get_tab_rect(i)
				var lado_aba := minf(rr.size.x, rr.size.y) * esc * k
				r["n_toques"] += 1
				if lado_aba < r["toque_min_css"]:
					r["toque_min_css"] = lado_aba
					r["toque_min_no"] = "%s[aba %d]" % [get_path_to(c), i]
		# O contentor que corta o que tem dentro (ex.: a aba que rola) estreita a área à vista dos filhos; a lista que
		# rola na vertical deixa de contar em cima e em baixo.
		if c.clip_contents and not (c is SubViewportContainer):
			vis = vis.intersection(c.get_global_rect())
			if c is ScrollContainer and (c as ScrollContainer).vertical_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED:
				rola = true
				# FU-2: a barra de rolar à vista é desenhada por cima da borda direita (o «r» do «Procurar» acabava
				# debaixo dela, na captura 06 da F1): o que lá fica não se lê.
				var vb := (c as ScrollContainer).get_v_scroll_bar()
				if vb != null and vb.visible:
					var bx := vb.get_global_rect().position.x
					if bx > vis.position.x and bx < vis.end.x:
						vis.size.x = bx - vis.position.x
	for f in no.get_children(true):
		_medir_no(f, k, r, vis, rola)


func _imprimir_medida() -> void:
	_medida_agendada = false
	if not is_inside_tree() or not web_css:
		return
	var m := medir_ecra()
	# ORDEM PAISAGEM: «mestre: ecra retrato …» ou «mestre: ecra paisagem …» (a prova web mede as duas).
	# FU-8: os mínimos com 2 casas, arredondados PARA BAIXO (com 1 casa e arredondado, 13,9964 saía «14.0»; assim sai
	# «13.99» e o CI nunca lê um mínimo maior do que o medido); o `fora`, para cima. FU-2 / FU-1: o `fora` (glifos) e
	# os nomes 3D que cruzam uma caixa, para o passo do CI os ler.
	# FU-1 volta 2: os nomes contam-se sobre o TOTAL da cena (vistos/total, colados/total, escondidos com indicador).
	var linha := "mestre: ecra %s texto_min_css=%.2f (%s) toque_min_css=%.2f (%s) folha=%s tabuleiro=%s fora_css=%.2f (%s) nomes_sobre_caixas=%d nomes_vistos=%d/%d nomes_colados=%d/%d nomes_escondidos=%d nomes_fora=%d aviso_nomes=%s glifos_em_falta=%d textos_sob_caixa=%d" % [
		"retrato" if retrato_web else "paisagem", floorf(m["texto_min_css"] * 100.0) / 100.0, m["texto_min_no"], floorf(m["toque_min_css"] * 100.0) / 100.0,
		m["toque_min_no"], m["folha"], m["tabuleiro"], ceilf(m["fora_css"] * 100.0) / 100.0, m["fora_no"],
		m["nomes_sobre_caixas"], m["n_nomes"], m["n_nomes_total"], m["n_nomes_colados"], m["n_nomes_total"],
		(m["nomes_escondidos"] as Array).size(), (m["nomes_fora_do_tabuleiro"] as Array).size(), "sim" if m["aviso_nomes"] else "nao", (m["glifos_em_falta"] as Array).size(), m["textos_sob_caixa"]]
	# FU-1 VOLTA 3 (F2/F5): o controlo que o indicador cobre («nenhum» ou o nome entre «»), o cartão aberto (o tipo, ou
	# «nenhum») e a lista do «Escolher outra» (aberta/fechada): a prova web mede os cartões e o «Escolher outra».
	# FU-1 VOLTA 4 (D-col): cada nome à vista que não está colado à sua figura, com o desvio medido em px CSS
	# («nenhum», ou «nome»(dx,dy) seguidos; x para a direita, y para baixo) — a prova web e o CI lêem-no.
	# FU-1 VOLTA 5 (FU-2): cada descolado e cada escondido com o id da figura entre [] («nome»[id](dx,dy) e «nome»[id]):
	# com duas figuras do mesmo nome na mesa, o relatório diz qual descolou ou se escondeu.
	var desc := ""
	for dv in m["nomes_desvio"]:
		desc += "«%s»[%s](%.2f,%.2f)" % [dv["nome"], dv["id"], dv["dx"], dv["dy"]]
	linha += " descolados=%s" % ("nenhum" if desc == "" else desc)
	var escs := ""
	for e in m["escondidos_id"]:
		escs += "«%s»[%s]" % [e["nome"], e["id"]]
	linha += " escondidos=%s" % ("nenhum" if escs == "" else escs)
	# FU-1 VOLTA 6 (FU-2): cada colado com o id da figura, no formato dos descolados («nome»[id](dx,dy)).
	var cols := ""
	for cv in m["colados_id"]:
		cols += "«%s»[%s](%.2f,%.2f)" % [cv["nome"], cv["id"], cv["dx"], cv["dy"]]
	linha += " colados_id=%s" % ("nenhum" if cols == "" else cols)
	linha += " aviso_sobre=%s" % ("nenhum" if str(m["aviso_sobre"]) == "" else "«%s»" % m["aviso_sobre"])
	# PAISAGEM VOLTA 2 (F1): o controlo que o SÍTIO do indicador cobre, à vista ou não («nenhum» ou o nome entre «»).
	linha += " aviso_sitio_sobre=%s" % ("nenhum" if str(m["aviso_sitio_sobre"]) == "" else "«%s»" % m["aviso_sitio_sobre"])
	linha += " cartao=%s" % (str(cartao.get("tipo", "?")) if not cartao.is_empty() else "nenhum")
	linha += " escolha=%s" % ("aberta" if _escolha != null and _escolha.is_visible_in_tree() else "fechada")
	# FU-2: com a aba à vista (as filas das abas só se medem quando se vêem) e, numa linha à parte, o centro de cada
	# aba em px CSS — a prova web do CI toca na «Mesa» por aí e lê a medida dela.
	if not _encolhida and _abas.get_current_tab_control() != null:
		linha += " aba=%s" % _abas.get_current_tab_control().name
	# R5 (FU-1 volta 2): o estado do ecrã, para a prova web medir cada um (abas visíveis/escondidas, câmara livre).
	# R1 (FU-1 volta 2): a rolagem da aba à vista (px CSS: onde está / quanto pode rolar), para a prova web ver se rola.
	if not _encolhida and _abas.get_current_tab_control() is ScrollContainer:
		var sc := _abas.get_current_tab_control() as ScrollContainer
		var vb := sc.get_v_scroll_bar()
		var kk := get_viewport().get_final_transform().get_scale().y / (dpr_web if dpr_web > 0.0 else 1.0)
		linha += " rolagem=%d/%d" % [roundi(sc.scroll_vertical * kk), roundi(maxf(0.0, vb.max_value - vb.page) * kk)]
	linha += " estado=%s" % ("camara_livre" if _arena.camara_livre_ativa() else ("abas_escondidas" if _encolhida else "abas_visiveis"))
	linha += " assente=%s" % ("sim" if ecra_assente() else "nao")  # ORDEM PAISAGEM: a câmara parada (a prova mede assim)
	if linha != _ultima_medida_impressa:
		_ultima_medida_impressa = linha
		print(linha)
	var k := get_viewport().get_final_transform().get_scale().y / (dpr_web if dpr_web > 0.0 else 1.0)
	var barra := _abas.get_tab_bar()
	var centros: Array = []
	if not _encolhida and barra != null and barra.is_visible_in_tree():
		var esc := barra.get_global_transform().get_scale().x
		for i in barra.tab_count:
			var rr := barra.get_tab_rect(i)
			var c := barra.get_global_rect().position + (rr.position + rr.size * 0.5) * esc
			centros.append("%s=%d,%d" % [_abas.get_tab_control(i).name, roundi(c.x * k), roundi(c.y * k)])
	# R5 (FU-1 volta 2): os centros dos toques que mudam de estado — «Esconder/Mostrar as abas», «Entrar na câmera
	# livre» e «Voltar à câmera do jogo» —, para a prova web passar por todos os estados.
	# FU-1 VOLTA 3 (F5): e o «Escolher outra» do cartão e o «Voltar» da lista dele (só se estão dentro do ecrã).
	var escolher: Control = null
	for bb in _botoes:
		if bb.visible and bb.has_meta("acao") and str(bb.get_meta("acao")) == "escolher":
			escolher = bb
	var voltar_esc: Control = _lista_escolha.get_node_or_null("VoltarEscolha") as Control if _lista_escolha != null else null
	for par in [["Encolher", _encolher], ["Entrar", _livre.entrar_botao], ["Voltar", _livre.sair_botao], ["Graficos", _graficos],
			["Escolher", escolher], ["VoltarEscolha", voltar_esc], ["Cartao", _texto_cartao],
			["TituloEscolha", _lista_escolha.get_node_or_null("TituloEscolha") if _lista_escolha != null else null],
			["ListaEscolha", _lista_escolha.get_parent() if _lista_escolha != null else null]]:
		var b := par[1] as Control
		var vis := _parte_a_vista(b)
		if vis.has_area():
			var cb := vis.get_center()
			centros.append("%s=%d,%d" % [par[0], roundi(cb.x * k), roundi(cb.y * k)])
	# FU-1 VOLTA 6 (03/12/2026, FU-4): na câmara livre, também os centros do «+» (Subir), do «−» (Descer) e do manípulo,
	# e «Olhar»: o ponto do tabuleiro mais longe de todos os controlos (e das bordas) — onde um dedo arrasta para olhar
	# sem tocar em nenhum. A grelha de enquadramentos da prova web (`--grelha`) toca por aqui, como o Mestre.
	if _livre != null and _arena.camara_livre_ativa():
		for par in [["Subir", _livre.sobe_botao], ["Descer", _livre.desce_botao], ["Manipulo", _livre.manipulo]]:
			var vis2 := _parte_a_vista(par[1] as Control)
			if vis2.has_area():
				var cb2 := vis2.get_center()
				centros.append("%s=%d,%d" % [par[0], roundi(cb2.x * k), roundi(cb2.y * k)])
		var ol := _ponto_livre_para_olhar()
		if ol.is_finite():
			centros.append("Olhar=%d,%d" % [roundi(ol.x * k), roundi(ol.y * k)])
	var linha_abas := "mestre: abas_css " + " ".join(centros)
	if not centros.is_empty() and linha_abas != _ultimas_abas_impressas:
		_ultimas_abas_impressas = linha_abas
		print(linha_abas)


## FU-1 VOLTA 6 (FU-4): o ponto do tabuleiro (em unidades do ecrã) mais longe de todos os controlos do tabuleiro e das
## bordas dele, numa grelha de 4 % do tabuleiro — determinístico. INF se o tabuleiro não tem área.
func _ponto_livre_para_olhar() -> Vector2:
	var tr := _tabuleiro.get_global_rect()
	if not tr.has_area():
		return Vector2.INF
	var ctl := _controlos_do_tabuleiro()
	if _aviso_nomes != null and _aviso_nomes.is_visible_in_tree():
		ctl.append(["aviso", _aviso_nomes.get_global_rect()])
	var melhor := Vector2.INF
	var melhor_d := -1.0
	for iy in range(1, 25):
		for ix in range(1, 25):
			var p := tr.position + tr.size * Vector2(ix / 25.0, iy / 25.0)
			var d := minf(minf(p.x - tr.position.x, tr.end.x - p.x), minf(p.y - tr.position.y, tr.end.y - p.y))
			for par in ctl:
				var rc := par[1] as Rect2
				var q := Vector2(clampf(p.x, rc.position.x, rc.end.x), clampf(p.y, rc.position.y, rc.end.y))
				d = minf(d, p.distance_to(q))
			if d > melhor_d + 0.001:
				melhor_d = d
				melhor = p
	return melhor


## FU-1 VOLTA 3 (F5): a parte de um controlo que está à vista — dentro do ecrã e de cada lista que rola por onde ele
## passa (o «Escolher outra» em paisagem fica abaixo da parte à vista da coluna 1: o centro dele caía na barra das
## abas). Vazia se não se vê. A prova web só toca no que está à vista (e rola a lista antes, como o Mestre).
func _parte_a_vista(c: Control) -> Rect2:
	if c == null or not is_instance_valid(c) or not c.is_visible_in_tree():
		return Rect2()
	var r := c.get_global_rect().intersection(get_viewport_rect())
	var pai := c.get_parent()
	while pai != null and r.has_area():
		if pai is ScrollContainer:
			r = r.intersection((pai as Control).get_global_rect())
		pai = pai.get_parent()
	return r if r.has_area() else Rect2()


## R2 (FU-1 volta 2): a folga do menu aberto à borda de baixo do ecrã, em retrato na web (px CSS).
const MARGEM_MENU_CSS := 8.0


func _afastar_menu_da_borda(pm: Window) -> void:
	if not web_css or not pm.visible or _px_css <= 0.0:
		return
	var limite := get_viewport_rect().size.y - MARGEM_MENU_CSS / _px_css
	if float(pm.position.y + pm.size.y) > limite:
		pm.position.y = maxi(0, floori(limite) - pm.size.y)
	# R2: a medida do menu aberto na consola (px CSS), para a prova no navegador.
	if OS.has_feature("web"):
		var k := get_viewport().get_final_transform().get_scale().y / dpr_web
		var r := Rect2(Vector2(pm.position), Vector2(pm.size))
		print("mestre: menu graficos css=[%.2f, %.2f, %.2f, %.2f] folga_baixo_css=%.2f linhas=%d" % [r.position.x * k, r.position.y * k,
			r.size.x * k, r.size.y * k, (get_viewport_rect().size.y - r.end.y) * k, (pm as PopupMenu).item_count])


## ORDEM PAISAGEM (29/11/2026): a coluna 1 dentro de uma lista que rola (paisagem na web) ou directa nas colunas.
## Só muda de pai: os nós dela (a doca, os botões do cartão, o «Esconder as abas») são os mesmos.
func _col1_rola(ligar: bool) -> void:
	if ligar:
		if _rolar_col1 == null:
			_rolar_col1 = ScrollContainer.new()
			_rolar_col1.name = "RolarColuna1"
			_rolar_col1.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
			_rolar_col1.follow_focus = true
		if _col1.get_parent() == _rolar_col1:
			return
		_colunas.remove_child(_col1)
		_rolar_col1.add_child(_col1)
		_col1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_colunas.add_child(_rolar_col1)
		_colunas.move_child(_rolar_col1, 0)
	elif _rolar_col1 != null and _col1.get_parent() == _rolar_col1:
		_rolar_col1.remove_child(_col1)
		_colunas.remove_child(_rolar_col1)
		_col1.size_flags_horizontal = Control.SIZE_FILL
		_colunas.add_child(_col1)
		_colunas.move_child(_col1, 0)


## ORDEM PAISAGEM: a margem à direita da coluna 1 quando ela rola (a da barra de rolar, `_margem_rolagem_retrato`).
func _margem_rolar_col1() -> float:
	if _rolar_col1 == null or _col1.get_parent() != _rolar_col1 or not _rolar_col1.has_theme_stylebox_override("panel"):
		return 0.0
	return _rolar_col1.get_theme_stylebox("panel").content_margin_right


## FU-2: a margem interior da folha em retrato (4 px CSS de cada lado); desligada, o painel do tema de sempre.
func _margem_folha_retrato(ligar: bool) -> void:
	if not ligar:
		if _folha.has_theme_stylebox_override("panel"):
			_folha.remove_theme_stylebox_override("panel")
		return
	var lado := 4.0 / _px_css if _px_css > 0.0 else 0.0
	if _folha.has_theme_stylebox_override("panel"):
		var atual := _folha.get_theme_stylebox("panel")
		if atual.get_meta("lado", -1.0) == lado and atual.get_meta("reserva", -1.0) == _reserva_caixa:
			return
		_folha.remove_theme_stylebox_override("panel")
	var sb := _folha.get_theme_stylebox("panel")
	var com: StyleBox = sb.duplicate() if sb != null else StyleBoxEmpty.new()
	com.content_margin_left = maxf(com.content_margin_left, lado)
	com.content_margin_right = maxf(com.content_margin_right, lado)
	# FU-1 volta 2: a faixa da caixa da ordem no topo da folha (o conteúdo da folha começa por baixo dela).
	com.content_margin_top = maxf(com.content_margin_top, 0.0) + _reserva_caixa
	com.set_meta("lado", lado)
	com.set_meta("reserva", _reserva_caixa)
	_folha.add_theme_stylebox_override("panel", com)


## FU-2: o conteúdo das listas que rolam na folha (as abas, o «Escolher outra») acaba 6 px CSS antes da borda
## direita, onde a barra de rolar se desenha; desligada, o painel do tema de sempre.
func _margem_rolagem_retrato(ligar: bool) -> void:
	var lado := 6.0 / _px_css if (ligar and _px_css > 0.0) else 0.0
	for no in _folha.find_children("*", "ScrollContainer", true, false):
		var sc := no as ScrollContainer
		# R1 (FU-1 volta 2): rolar uma lista volta a imprimir a medida na web (com a rolagem), para a prova no navegador.
		if not sc.has_meta("r1_ligada"):
			sc.set_meta("r1_ligada", true)
			sc.get_v_scroll_bar().value_changed.connect(func(_v: float): _ao_mudar_aba(-1))
		for b in sc.find_children("*", "BaseButton", true, false):
			_dedo_rola(b as Control, lado > 0.0)
		if lado <= 0.0:
			if sc.has_theme_stylebox_override("panel"):
				sc.remove_theme_stylebox_override("panel")
			continue
		if sc.has_theme_stylebox_override("panel") and is_equal_approx(sc.get_theme_stylebox("panel").content_margin_right, lado):
			continue
		var sb := StyleBoxEmpty.new()
		sb.content_margin_right = lado
		sc.add_theme_stylebox_override("panel", sb)


## R1 (FU-1 volta 2): numa lista que rola (as abas: a Sala é quase só botões), o dedo que arrasta em cima de um botão
## não rolava — o botão (mouse_filter STOP) ficava com o toque e a lista nunca o via (no navegador só rolava pela
## margem de 6 px à direita, onde não há botão). Em retrato na web, os botões dentro das listas deixam o toque passar
## para a lista (PASS): arrastar rola, tocar sem arrastar continua a carregar no botão. Fora do retrato, o de sempre.
func _dedo_rola(b: Control, ligar: bool) -> void:
	if b == null:
		return
	if ligar:
		if not b.has_meta("r1_filtro"):
			b.set_meta("r1_filtro", b.mouse_filter)
		b.mouse_filter = Control.MOUSE_FILTER_PASS
	elif b.has_meta("r1_filtro"):
		b.mouse_filter = b.get_meta("r1_filtro")
		b.remove_meta("r1_filtro")


## FU-2: mudar de aba em retrato na web volta a imprimir a medida (com a aba à vista).
func _ao_mudar_aba(_i: int) -> void:
	if web_css and OS.has_feature("web") and not _medida_agendada:
		_medida_agendada = true
		get_tree().create_timer(0.5).timeout.connect(_imprimir_medida)


## ORDEM-D-AUD-14-LARGURA: a barra das abas mudou de tamanho mínimo (a letra nova chegou-lhe, ou uma aba mudou de
## título). Se a folha foi medida com outro mínimo, mede-se outra vez — uma só, no fim do quadro. Sem isto a folha
## ficava com a largura da letra ANTERIOR até a janela voltar a mudar (abrir a 800×450 e passar a 1600×900 dava
## 712 px de tabuleiro em vez de 864).
func _ao_mudar_barra_abas() -> void:
	if _remedir_pendente or _folha == null:
		return
	if is_equal_approx(_abas.get_tab_bar().get_minimum_size().x, _abas_medidas):
		return
	_remedir_pendente = true
	_remedir_folha.call_deferred()


func _remedir_folha() -> void:
	_remedir_pendente = false
	if is_inside_tree():
		_ao_redimensionar()


# ---------------------------------------------------------------- Ordem HUD: a caixa da ordem de turnos

## O Mestre liga ou desliga a caixa (aba Sala). Desligada, o ecrã fica como antes; a ordem continua a formar-se
## por baixo, para aparecer certa quando ele a voltar a ligar.
func ligar_caixa(ligar: bool) -> void:
	_mostrar_caixa_ligada(ligar)
	_desenhar_ordem()
	_guardar_caixa()


func _mostrar_caixa_ligada(ligar: bool) -> void:
	caixa_ligada = ligar
	if _b_caixa != null:
		_b_caixa.text = CAIXA_LIGADA if ligar else CAIXA_DESLIGADA


## O botão «Modo iniciativa» da caixa. Ligado: a ordem é a de iniciativa que o servidor dá (`iniciativa` da vista —
## só a ordem; os valores vêm da configuração da sala, o cliente não rola nem inventa a fórmula). Desligado: manda o
## modo dinâmico, com a ordem formada pelas acções.
func definir_modo_iniciativa(ligar: bool) -> void:
	ordem_turnos.definir_modo(OrdemTurnos.INICIATIVA if ligar else OrdemTurnos.DINAMICO)
	_desenhar_ordem()
	_guardar_caixa()


## Ordem CAIXA-PERSISTENTE: a escolha da caixa (ligada, modo) vai para o servidor, que a guarda no estado da sala e a
## devolve em cada MASTER_VIEW — o Mestre que sai e volta a entrar a meio da batalha reconstrói a caixa com ela.
func _guardar_caixa() -> void:
	_caixa_cmd = _enviar("MASTER_SUPERVISOR", {"op": "caixa", "caixa": {"ligada": caixa_ligada, "modo": ordem_turnos.modo}})


## Ordem CAIXA-PERSISTENTE: a escolha da vista (`caixaMestre` {ligada, modo}) passa a ser a da caixa. Não mexe se a
## vista não a traz (servidor de antes desta ordem) nem enquanto a escolha que o Mestre acabou de fazer está em voo.
func _carregar_caixa_do_servidor(c) -> void:
	if _caixa_cmd != "" and _em_voo.has(_caixa_cmd):
		return
	_caixa_cmd = ""
	if not (c is Dictionary) or not (c.get("ligada") is bool):
		return
	_mostrar_caixa_ligada(c["ligada"])
	ordem_turnos.definir_modo(str(c.get("modo", "")))


## Ordem HUD: a caixa fica no canto de cima, à esquerda, mas POR BAIXO dos controlos de cima do tabuleiro — o
## «Entrar na câmera livre» e, dentro da câmara livre, o «Voltar à câmera do jogo» e a dica —, para nunca os tapar.
## Se, dentro da câmara livre, ainda assim tocar num controlo de andar (ecrãs baixos), sai de cena até o Mestre sair
## da câmara livre: nunca tapa um controlo.
func _posicionar_caixa() -> void:
	if _caixa == null or _livre == null:
		return
	var margem := float(_fonte) * 0.5
	if web_css:
		_posicionar_caixa_retrato(margem)
		return
	var y := margem * 2.0
	for n in [_livre.entrar_botao, _livre.sair_botao, _livre.dica]:
		var c := n as Control
		if c.visible:
			y = maxf(y, _livre.position.y + c.position.y + c.size.y + margem)
	_caixa.position = Vector2(margem * 2.0, y)
	# Ordem CAIXA-EXPANDE-VISTAS (D4): o tecto da largura que o HUD já tinha — a caixa (compacta ou expandida) nunca
	# passa do tabuleiro para a folha; a fila da compacta parte em linhas e os nomes da expandida cortam-se com «…».
	_caixa.limitar_largura(maxf(1.0, _tabuleiro.size.x - _caixa.position.x - margem))
	# Ordem CAIXA-EXPANDE: a vista expandida (rato por cima / toque) cresce para a direita e para baixo, por cima do
	# resto, até ao fundo do ecrã (depois a lista rola).
	var fundo := get_viewport_rect().size.y - margem
	if retrato_web:
		fundo = _tabuleiro.position.y + _tabuleiro.size.y - margem  # F1: em retrato a folha está por baixo
	_caixa.limitar_altura(maxf(1.0, fundo - y))
	_caixa.size = _caixa.get_combined_minimum_size()
	var de_andar := [_livre.manipulo, _livre.sobe_botao, _livre.desce_botao, _livre.vel_caixa]
	# Ordem CAIXA-EXPANDE-VISTAS (D4): a protecção dos controlos de andar usa o rectângulo da vista que está à vista —
	# o EXPANDIDO quando a caixa está aberta, não o da compacta. Aberta, a expandida pára acima do controlo que ia tapar
	# (a lista rola por dentro).
	if _caixa.expandida():
		var aberta := Rect2(_caixa.position, _caixa.size)
		var baixo := fundo
		for n in de_andar:
			var c := n as Control
			var rc := Rect2(_livre.position + c.position, c.size)
			if c.visible and aberta.intersects(rc):
				baixo = minf(baixo, rc.position.y - margem)
		if baixo < fundo:
			_caixa.limitar_altura(maxf(1.0, baixo - y))
			_caixa.size = _caixa.get_combined_minimum_size()
	var r := Rect2(_caixa.position, _caixa.size)
	for n in de_andar:
		var c := n as Control
		if c.visible and r.intersects(Rect2(_livre.position + c.position, c.size)):
			_caixa.visible = false
			return


## FU-1 volta 2 (29/11/2026): em retrato na web a caixa da ordem sai de cima do tabuleiro (tapava 271×109 dos 360×230
## px CSS do tabuleiro e escondia 2 dos 4 nomes da fixture) e fica numa faixa no topo da folha, a toda a largura menos
## as margens. A expandida cresce para baixo, por cima da folha, até ao fundo do ecrã (a lista rola por dentro).
## ORDEM PAISAGEM (29/11/2026): em paisagem na web também (a folha está à direita: a faixa é o topo dela).
func _posicionar_caixa_retrato(margem: float) -> void:
	var area := get_viewport_rect().size
	var topo := _folha.position.y + margem
	_caixa.position = Vector2(_folha.position.x + margem * 2.0, topo)
	_caixa.limitar_largura(maxf(1.0, _folha.size.x - margem * 4.0))
	_caixa.limitar_altura(maxf(1.0, area.y - margem - topo))
	_caixa.size = _caixa.get_combined_minimum_size()
	_reservar_faixa_caixa(_caixa.tamanho_compacto().y + margem * 2.0)


var _caixa_pendente := false


func _ao_mudar_tamanho_caixa() -> void:
	if not web_css or _caixa_pendente or not is_inside_tree():
		return
	_caixa_pendente = true
	_reposicionar_caixa.call_deferred()


func _reposicionar_caixa() -> void:
	_caixa_pendente = false
	if web_css and _caixa != null and _caixa.visible:
		_posicionar_caixa()


## FU-1 volta 2: a faixa da caixa no topo da folha muda de altura → a folha (e o tabuleiro) voltam a medir-se.
func _reservar_faixa_caixa(alto: float) -> void:
	if not web_css:
		alto = 0.0
	if is_equal_approx(alto, _reserva_caixa):
		return
	_reserva_caixa = alto
	if not _remedir_pendente:
		_remedir_pendente = true
		_remedir_folha.call_deferred()


func _desenhar_ordem() -> void:
	if _caixa == null:
		return
	var fase := str(vista.get("fase", ""))
	_caixa.visible = caixa_ligada and (fase == "combate" or fase == "pausa")
	if not _caixa.visible:
		_reservar_faixa_caixa(0.0)
		return
	var figs := {}
	var nomes := {}
	for f in Modelo.figuras(vista):
		if f is Dictionary and f.get("colocada") == true:
			var id := str(f.get("id", ""))
			figs[id] = f
			nomes[id] = Modelo.nome_mestre(f)
	var ini = vista.get("iniciativa")
	var ordem := ordem_turnos.ordem_visivel(ini if ini is Array else [], figs)
	var vez_id := str(vista.get("vezId")) if vista.get("vezId") is String else ""
	var retratos := {}
	for id in ordem:
		var f: Dictionary = figs[id]
		var chave := "%s|%s|%s|%s" % [f.get("marcador"), f.get("alturaM"), f.get("caido") == true, f.get("vivo") == false]
		_retratos.pedir(id, chave, _arena.modelo_da_figura(id))
		if _retratos.tem(id):
			retratos[id] = _retratos.textura(id)
	_retratos.esquecer_ausentes(figs)
	_caixa.mostrar(ordem, ordem_turnos.na_vez(vez_id), nomes, retratos, ordem_turnos.modo)
	_posicionar_caixa()
