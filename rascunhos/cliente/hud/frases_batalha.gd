extends RefCounted
## Frases de batalha IGUAIS às do site vivo (jogo-t1/jogo.js, REF_25, SHA d022aae4…):
## `vlabFraseDesgraca` (linha 1020), o relógio de morte (linhas 1083, 1090) e o fim (2162–2165).
## Enviadas pelo Muse (CM-000009) e conferidas pelo I0004 contra o jogo.js servido (08/11/2026).
##
## O cliente nunca calcula regra: só escolhe a frase a partir do que o servidor projetou
## (`desgraca` {figuraId, efeito, perdeQuarto?}, `teste_morte` {figuraId}, `estado` com o
## `estadoMorte` DELA, `fim` {desfecho}). Sem números de ninguém.
##
## Tratamento: «você» (decisão 9 do Mestre, ordem 6 do CM-000009; o site passou a «você» na REF_30: «Aperte»).
## Estabilizada (decisão 4; site REF_31): já não é fim — volta com 1 de Vida e fica caída até uma cura.

## Cabeçalho que o site põe antes da frase da desgraça.
const CABECALHO_DESGRACA := "Falha crítica · "

## O site acaba as frases de fim com «Aperte Recomeçar para jogar outra vez.» (REF_30). Com a resposta N4 do Mestre
## (08/11: «Claro que quero») o jogo tem o «Recomeçar» (no ecrã do Mestre) e, pela regra-mãe (vale o site),
## a frase completa do site volta a valer.
const CLAUSULA_RECOMECAR := " Aperte Recomeçar para jogar outra vez."
const HA_BOTAO_RECOMECAR := true


## Nome como o site o escreve dentro da frase: a jogadora com artigo («a Ong»), a criatura só com
## o nome da cena («Lobo»).
static func nome_em_frase(nome: String, e_jogadora: bool) -> String:
	return ("a " + nome) if e_jogadora else nome


## Frase da desgraça (sem cabeçalho). `arma` é o nome legível da arma de quem falhou.
static func desgraca(efeito: String, nome: String, e_jogadora: bool, arma: String, perde_quarto: bool) -> String:
	var n := nome_em_frase(nome, e_jogadora)
	match efeito:
		"cai":
			return "%s foi ao chão com o golpe falhado." % n
		"arma-cai":
			return "A arma (%s) caiu-lhe da mão." % arma
		"arma-quebra":
			return "A arma (%s) quebrou — fica inutilizável até ser consertada." % arma
		"acerta-se":
			return "%s atingiu-se a si %s com o próprio golpe." % [n, "própria" if e_jogadora else "próprio"]
		"quebra-corpo":
			var frase := "%s quebrou algo no corpo — os golpes %s ficam prejudicados e anda metade até ao fim do combate." % [
				n, "dela" if e_jogadora else "dele"]
			if perde_quarto:
				frase += " Perde um quarto da vida que tem agora."
			return frase
		"acerta-amigo":
			return "O golpe atingiu um aliado sem querer."
		_:
			return "O golpe correu mal."


## Apanhar a arma caída (jogo.js linha 2360, botão de ataque com a arma no chão): gasta o movimento desta vez.
static func apanhou_arma(nome: String, arma: String) -> String:
	return "A %s apanha o %s do chão — isso gasta o movimento desta vez." % [nome, arma]


## F4 (palavra do Mestre, 2026-12-14): usou um consumível da ficha. A própria vê o item e quantos restam; as outras
## vêem só que foi um consumível (o inventário é da régua da Vida). A ficha não define efeito: a frase não promete nenhum.
static func usou_consumivel(nome: String, item: String, restante: int) -> String:
	if item == "":
		return "%s usou um consumível." % nome
	if restante < 0:
		return "%s usou %s." % [nome, item]
	return "%s usou %s — %s." % [nome, item, "não resta nenhum" if restante == 0 else ("resta 1" if restante == 1 else "restam %d" % restante)]


static func com_cabecalho(frase: String) -> String:
	return CABECALHO_DESGRACA + frase


# ---------------------------------------------------------------- relógio de morte (só DELA)

static func caiu(nome: String) -> String:
	return "A %s caiu — a batalha continua à volta dela." % nome


static func aguenta(nome: String) -> String:
	return "A %s, caída, aguenta-se — continua a respirar." % nome


static func piora(nome: String) -> String:
	return "A %s, caída, piora visivelmente." % nome


## Fim por vitória (jogo.js linha 2162). Sem nome (espectador), fica «vitória nesta batalha».
static func fim_vitoria(nome: String) -> String:
	var de := (" da " + nome) if nome != "" else ""
	return "Os inimigos caíram todos — vitória%s nesta batalha.%s" % [de, CLAUSULA_RECOMECAR if HA_BOTAO_RECOMECAR else ""]


## Q4 (site REF_31, jogo.js no teste de morte): estabilizar NÃO acaba a batalha. Frase do site, sem fim.
static func estabilizou(nome: String) -> String:
	return "A %s caiu, mas estabilizou — ela volta com 1 de Vida e fica caída, sem lutar, até receber uma cura. A cura soma por cima desse 1." % nome


## Q4 (site REF_31, passarVez): a vez dela salta enquanto estiver estabilizada.
static func continua_caida(nome: String) -> String:
	return "A %s continua caída — estabilizou, mas só uma cura a levanta." % nome


## Fim declarado pelo Mestre («Terminar batalha», N4), com a frase do site (jogo.js terminarBatalha, M-014).
static func fim_terminada() -> String:
	return "A batalha terminou — a mesa fechou este encontro.%s" % [CLAUSULA_RECOMECAR if HA_BOTAO_RECOMECAR else ""]


static func fim_morte(nome: String) -> String:
	return "A %s caiu — fim desta batalha.%s" % [nome, CLAUSULA_RECOMECAR if HA_BOTAO_RECOMECAR else ""]


# ---------------------------------------------------------------- raio e fogo (ordem 13; site jogo.js «RAIO E FOGO»)
# As frases do site (rfResolverImpacto, ambTickInicioTurno, ambienteMomentoRodada, moveend). O servidor diz o que
# aconteceu (eventos `raio`, `dano_ambiente`, `fogo`); aqui só se escolhe a frase. Sem números.

## Primeira letra em maiúscula (o site escreve «A Ong …» no começo da frase).
static func _maiuscula(t: String) -> String:
	return t.substr(0, 1).to_upper() + t.substr(1) if t != "" else t


## Do/da: «o fogo da Ong» (jogadora) / «o fogo de Lobo» (criatura).
static func _de(nome: String, e_jogadora: bool) -> String:
	return ("da " + nome) if e_jogadora else ("de " + nome)


## O raio que não atinge ninguém.
static func raio_na_arena() -> String:
	return "Um raio cai na arena — uma cruz de casas fica a arder."


## O raio que atinge alguém. `desfecho`: "arde", "caiu" (monstro morto), "aMorrer" (a heroína caiu: a frase da queda).
static func raio_atinge(nome: String, e_jogadora: bool, desfecho: String) -> String:
	var n := nome_em_frase(nome, e_jogadora)
	match desfecho:
		"caiu":
			return "Um raio atinge %s em cheio — e ele cai." % n
		"aMorrer":
			return caiu(nome)
		_:
			return ("Um raio atinge %s em cheio — ela fica a arder." if e_jogadora else "Um raio atinge %s em cheio — fica a arder.") % n


## O tick do fogo no início da vez.
static func fogo_morde(nome: String, e_jogadora: bool, desfecho: String) -> String:
	match desfecho:
		"caiu":
			return "%s cai, a arder." % _maiuscula(nome_em_frase(nome, e_jogadora))
		"aMorrer":
			return caiu(nome)
		_:
			return "%s está a arder — o fogo morde." % _maiuscula(nome_em_frase(nome, e_jogadora))


## Quem se apagou. `porque`: "chuva-casa" (a chuva apagou a casa), "chuva" (fora do fogo, no início da vez),
## "saiu" (saiu da casa em chamas para a chuva); ordem 15: "seco" (sem chuva, gastou o movimento a apagar-se).
static func fogo_apagado(nome: String, e_jogadora: bool, porque: String) -> String:
	match porque:
		"seco":
			# A frase do site (jogo.js, acção 'apagar-fogo').
			return "%s pára e apaga o fogo do corpo — isso gasta o movimento desta vez." % _maiuscula(nome_em_frase(nome, e_jogadora))
		"chuva-casa":
			return "A chuva apaga a casa — e o fogo %s." % _de(nome, e_jogadora)
		"saiu":
			if e_jogadora:
				return "%s sai da casa em chamas — a chuva apaga o fogo dela." % _maiuscula(nome_em_frase(nome, true))
			return "%s sai da casa em chamas — a chuva apaga o fogo." % nome
		_:
			return "A chuva apaga o fogo %s." % _de(nome, e_jogadora)
