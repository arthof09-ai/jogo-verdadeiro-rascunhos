extends RefCounted
## Palavras visíveis do ecrã do Mestre (emenda 1 da revisão do Muse ao desenho JV3.1, 08/11/2026).
##
## Seguem as palavras da superfície do Mestre do site (jogo-t1/jogo.js vivo, REF_25, lido por sonda
## no CI): o Mestre autoriza com «Confirmar»; «Voltar» desiste; «Registo da batalha», «Exportar
## registo», «Voltar ao último estado bom», «Modo automático». E a regra de linguagem da casa:
## «aperta», «quebrar», «atualiza»; nada de «prime» nem «carregar» em texto visível.
##
## Tratamento: até à resposta do Mestre à pergunta 13 (tu ou você), os textos do Mestre ficam em
## forma neutra, sem verbo dirigido a ninguém.

# ---------------------------------------------------------------- botões dos cartões
const CONFIRMAR := "Confirmar"
const ESCOLHER_OUTRA := "Escolher outra"
const JOGO_EU := "Jogo eu"
const ENCERRAR_A_VEZ := "Encerrar a vez"
const CONTINUAR := "Continuar"
## L6 (D4 do Plano A): numa proposta de marcha pura (andar ou encerrar), o Mestre deixa as marchas puras
## desta rodada seguir sem cartão. Os ataques continuam a pedir cartão.
const CONTINUAR_RODADA := "Continuar a rodada"
const NAO_ACEITAR := "Não aceitar"
const VOLTAR := "Voltar"
## Segundo toque (Escolher outra e Sem desgraça pedem confirmação).
const DE_NOVO_PARA := "De novo: %s"
const A_ENVIAR := "A enviar..."

# ---------------------------------------------------------------- títulos dos cartões
const TITULO := {
	"desgraca": "Falha crítica · desgraça por decidir",
	"ia": "Proposta da criatura",
	"progresso": "Duas recusas nesta vez",
	"dados": "Dados físicos por confirmar",
}
## Ordem 15 (palavra do Mestre, 2026-11-10): o cartão da falha crítica de um ataque de oportunidade diz-o no título,
## para o Mestre saber sempre que golpe está a confirmar. Só apresentação; a mecânica é a mesma.
const TITULO_OPORTUNIDADE := "Ataque de oportunidade · falha crítica"
const SEM_CARTAO := "Nada por decidir."
const FILA := "+%d por decidir"
const A_PARTY_VAI_LER := "A Party vai ler: «%s»"
const PROPOSTA := "Proposta: %s"
const RAZAO := "Razão: %s"
const FACES := "Faces declaradas: %s"
const ENCERRAR_PERGUNTA := "Encerrar a vez de %s?"
const ESCOLHER_TITULO := "Escolher outra desgraça"
## Q12 (BANCADA-DESGRACA-JULGAMENTO.md): com mais de um amigo ao alcance, o Mestre declara qual é atingido.
const ESCOLHER_AMIGO := "Que amigo é atingido?"

## Nomes das desgraças no «Escolher outra» (os ids são do motor e não se traduzem).
const NOME_DESGRACA := {
	"cai": "Cai ao chão",
	"arma-cai": "A arma cai",
	"arma-quebra": "A arma quebra",
	"acerta-se": "Atinge-se a si",
	"quebra-corpo": "Quebra algo no corpo",
	"acerta-amigo": "Atinge um aliado",
}

# ---------------------------------------------------------------- abas e secções
const ABA_FIGURAS := "Figuras"
const ABA_AMBIENTE := "Ambiente"
const ABA_REGISTO := "Registo da batalha"
## Nome curto na barra das abas (o título inteiro aparece dentro da aba): a barra nunca se corta.
const ABA_REGISTO_CURTA := "Registo"
const ABA_SALA := "Sala"
## ORDEM CORRECÇÃO DO ECRÃ DO MESTRE NA WEB (F1): o botão que encolhe a folha, em retrato na web (os glifos ◂ ▸ não
## existem na letra do jogo e saíam como um quadrado).
const FOLHA_ESCONDER := "Esconder as abas"
const FOLHA_MOSTRAR := "Mostrar as abas"
const EXPORTAR_REGISTO := "Exportar registo"
const REGISTO_EXPORTADO := "Registo exportado: %s"
const PAUSAR := "Pausar"
const ATUALIZAR := "Atualizar"
const SOM_LIGADO := "Aviso de cartão: ligado"
const SOM_DESLIGADO := "Aviso de cartão: desligado"
## Ordem 52: a linha do perfil gráfico, com a palavra da ⚙ da jogadora (hud.gd «Gráficos»).
const GRAFICOS := "Gráficos"
const PARTY_VE := "A Party vê: %s"
const HORA := "Hora: %s"
const CLIMA := "Clima: %s"
const FUTURO := "A seguir: %s"

# ---------------------------------------------------------------- ambiente: raio e fogo (ordem 13, dívida E1)
## O painel do site (jogo.js, «Ambiente»): a chuva e os raios são do Mestre; a Party só vê o efeito e o fogo.
const CHUVA := "Chuva: %s"
const CHUVA_NIVEL := ["sem chuva", "pouca", "forte"]
const RAIOS := "Raios: %s"
const RAIOS_LIGADOS := "ligados"
const RAIOS_DESLIGADOS := "desligados"
const RAIOS_SEM_CHUVA := "ligados, mas sem chuva não caem"
## R3 (FU-1 volta 2): sem o «⚡» (a letra do jogo não o tem: saía um quadrado na web).
const RAIO_PENDENTE := "Raio à espera: cai no começo da rodada seguinte."
const CASAS_A_ARDER := "Casas a arder: %s"
const CASA_COMBUSTIVEL := "(%d,%d) mais %d"
const A_ARDER := "A arder: %s"
const NINGUEM := "ninguém"
const CLIMA_BOTOES := ["limpo", "nublado", "chuva", "tempestade", "nevoeiro", "neve"]
const NOME_CLIMA := {"limpo": "Limpo", "nublado": "Nublado", "chuva": "Chuva (pouca)", "tempestade": "Tempestade (chuva forte)",
	"nevoeiro": "Nevoeiro", "neve": "Neve"}
const HORA_MENOS := "−1 h"
const HORA_MAIS := "+1 h"
const LIGAR_RAIOS := "Ligar os raios"
const DESLIGAR_RAIOS := "Desligar os raios"
const RAIO_AGORA := "Raio agora"  # R3 (FU-1 volta 2): sem o «⚡»
## A frase do site ao pedir o raio (ambPedirRaioManual): só no ecrã do Mestre.
const RAIO_PEDIDO := "A tempestade junta-se — o raio cai no começo da rodada seguinte."
const RAIO_CANCELADO := "Sem chuva ou sem raios: o raio pedido já não cai."
## As linhas do registo (o supRegistar do site: origem, dano, rd 0, combustível).
const REGISTO_RAIO := "Raio (%s) na casa (%d,%d): a casa arde por %d rodadas e a cruz acende %d vizinhas."
const REGISTO_RAIO_DANO := " %s leva %d (raio, fixo, sem RD)."
const REGISTO_FOGO := "Fogo: %s leva %d (1d8 = %d, sem RD)%s."
const REGISTO_FOGO_PEGOU := "; pegou fogo ao começar a vez na casa a arder"
const REGISTO_APAGADO := "Fogo apagado: %s (%s)."
const REGISTO_EXTINTA := "A casa (%d,%d) deixou de arder (%s)."
const ORIGEM_RAIO := {"pedido": "pedido pelo Mestre", "automatico": "da tempestade"}
const PORQUE_APAGADO := {"chuva-casa": "a chuva apagou a casa", "chuva": "a chuva, fora do fogo", "saiu": "saiu do fogo para a chuva", "seco": "sem chuva, gastou o movimento a apagar-se"}
const PORQUE_EXTINTA := {"chuva": "a chuva", "combustivel": "acabou o combustível"}
const SEM_VALOR := "—"
const JOURNAL := "Ponto actual do registo: %d"

# ---------------------------------------------------------------- aba Agir (§12 do desenho)
const ABA_AGIR := "Agir"
const AGIR_SEM_VEZ := "Nada para jogar: não é a vez de uma criatura."
const AGIR_VEZ := "Vez de %s"
const AGIR_MODO := "Modo:"
const AGIR_EDITAR := "Escolher outra acção para a proposta da criatura (o cartão continua aberto até escolher)."
const AGIR_MARCHA_LIVRE := "Marchas puras livres nesta rodada («Continuar a rodada»)."
const AGIR_SEM_OPCOES := "As opções chegam do servidor quando a criatura está «À mão» (ou depois de «Jogo eu»)."
const MOVER := "Mover"
const MOVER_ESCOLHER := "Mover: escolher a casa no tabuleiro (%d casas)."
## D-AUD-01-CORRECCOES-4 (B1): as opções novas da mesma vez já não trazem «Mover» — o «Mover» armado desarmou.
const MOVER_SEM_CASAS := "Mover: o servidor já não dá casas para mover nesta vez."
const ATACAR := "Atacar %s (%s)"
const CANCELAR := "Cancelar"
const NOME_ACAO := {
	"encerrar": "Encerrar a vez",
	"correr": "Correr",
	"defender": "Defender",
	"desvincular": "Sair com segurança",
	"transformar": "Transformação",
	"apanhar_arma": "Apanhar a arma",
	"apagar_fogo": "Apagar o fogo",
}

# ---------------------------------------------------------------- aba Mesa (Lobby/Colocar)
const ABA_MESA := "Mesa"
const PROCURAR := "Procurar"
const PROCURAR_DICA := "Nome da criatura ou do NPC"
## Ordem 34 (N26-1): o contador do campo de pesquisa (escritos / máximo).
const CONTADOR_PROCURA := "%d/%d"
const NA_MESA := "Na mesa"
const GUARDAR_MESA := "Guardar a mesa"
const COMECAR := "Começar a batalha"
const COLOCAR := "Colocar %s"
const COLOCAR_ESCOLHER := "%s: escolher a casa no tabuleiro. Aparece à Party logo que for colocada."
const PARAR_COLOCAR := "Parar de colocar"
const RESULTADO := "%s · %s · %s"
const SEM_RESULTADOS := "Sem resultados."
const PAPEL_FICHA := {"criatura": "criatura", "npc": "NPC"}

# ---------------------------------------------------------------- esquema de colocação (L5, D5)
const MONTAR_ESQUEMA := "Montar esquema"
const ESQUEMA_LIGADO := "Esquema: cada casa tocada junta-se à lista (nada vai ao servidor até «Colocar o esquema»)."
const ESQUEMA := "Esquema: %d por colocar"
const COLOCAR_ESQUEMA := "Colocar o esquema"
const LIMPAR_ESQUEMA := "Limpar o esquema"
const ESQUEMA_PAROU := "O esquema parou: o servidor não aceitou uma colocação."

# ---------------------------------------------------------------- selo e estatísticas (L9, C-28)
const SELO := "[%s] "
const ESTATISTICAS := "Estatísticas (só o Mestre)"
const ESTAT_FIGURA := "%s: %d ataque(s) · dano causado %s · sofrido %s"
const ESTAT_CARTOES := "Cartões: %s"
const ESTAT_SEM := "Ainda sem ataques nem cartões."
const NOME_DECISAO := {"aprovar": "confirmados", "recusar": "recusados", "editar": "trocados", "aceitar": "dados aceites",
	"revertido": "desfeitos pelo voltar"}

# ---------------------------------------------------------------- «Voltar até aqui» (L8)
const PONTO := "Rodada %d · vez de %s · %s"
const PONTO_INICIO := "Início da sala"
const VOLTAR_PERGUNTA := "Voltar até aqui? Todos vão ver a batalha voltar a este ponto."
const VOLTAR_ATE_AQUI := "Voltar até aqui"
const SEM_PONTOS := "Ainda não há pontos para voltar."

# ---------------------------------------------------------------- narração ao Mestre (ordem 12)
## Caída atingida (site REF_35, jogo.js: ramo 'falhaDeMorte' da vez da IA e do golpe de oportunidade). O site partilha
## só o núcleo «piora visivelmente.»; aqui a frase nomeia a heroína porque a mesa pode ter mais de uma.
## Ordem 13 (parte C; site jogo.js FRASES_IA): o verbo é o da ficha do monstro (verbos.acerto); sem ele, «acerta».
const CAIDA_PIORA := "%s %s a %s caída — ela piora visivelmente."
const VERBO_ACERTO_PADRAO := "acerta"
const CAIDA_PIORA_OPORTUNIDADE := "%s golpeia a %s de oportunidade — ela, caída, piora visivelmente."
## A linha do registo (site: supRegistar 'falha-de-morte-por-golpe' com os contadores).
const REGISTO_CAIDA := "Falha de morte por golpe: %s, por %s%s — sucessos %d, falhas %d."
const REGISTO_CAIDA_OPORTUNIDADE := " (de oportunidade)"

# ---------------------------------------------------------------- falha do monstro (ordem 14)
## Site jogo.js: a vez da IA (atacarIA, ramos 'erra' e 'falhaCritica') diz «<Lobo> tentou dar uma patada a Ong e
## falhou.» (+ a frase da desgraça na falha crítica); o golpe de oportunidade diz «… tenta golpeá-la de oportunidade e
## falha.»; o cartão de desgraça do monstro abre com «… tentou golpeá-la de oportunidade ao sair e falhou.» ou com a
## frase da vez. O verbo é o da ficha (verbos.falha); sem ele, o do site para quem não tem verbos: «tentou atacar».
const FALHA_MONSTRO := "%s %s a %s e falhou."
const VERBO_FALHA_PADRAO := "tentou atacar"
const FALHA_OPORTUNIDADE := "%s tenta golpeá-la de oportunidade e falha."
const CARTAO_FALHA_OPORTUNIDADE := "%s tentou golpeá-la de oportunidade ao sair e falhou."
## A linha do registo (site: supRegistar 'accao' {acao:'ataque', acerto:false, oportunidade?, falhaCritica}).
const REGISTO_FALHA := "Ataque falhado: %s contra %s%s%s."
const REGISTO_FALHA_CRITICA := " — falha crítica: %s"
const REGISTO_FALHA_SEM_DESGRACA := "nenhuma desgraça"
const NARRACAO := "Narração (só o Mestre)"
const SEM_NARRACAO := "Ainda nada narrado."
const ALGUEM := "Alguém"
const NOME_EVENTO := {
	"inicio": "início", "colocacao": "colocação", "turno": "vez nova", "movimento": "movimento",
	"ataque": "ataque", "dano": "dano", "desgraca": "desgraça", "cartao": "cartão", "cartao_fechado": "cartão decidido",
	"ambiente": "ambiente", "ambiente_mestre": "ambiente", "estado": "estado", "entrada": "entrada",
	"revertido": "voltar", "modo": "modo", "lobby": "mesa", "fim": "fim", "teste_morte": "teste de morte",
	"recusa": "recusa", "reacao": "reacção", "consumivel": "consumível", "pausa": "pausa", "retomada": "continuar",
	"raio": "raio", "dano_ambiente": "dano do ambiente", "fogo": "fogo", "aviso_motor": "aviso do motor",
	# Ordem 27 (N25-2, palavra do Mestre 11/11/2026): os seis tipos que apareciam crus na lista do «voltar».
	"cura": "Cura", "acao": "Ação", "ia": "Ação do monstro", "erro_motor": "Erro do motor",
	"escala": "Escalada", "recomeco": "Recomeço",
}

# ---------------------------------------------------------------- estado da sala e alertas
const FASE := {"lobby": "Sala: à espera de começar", "combate": "Sala: em combate", "fim": "Sala: batalha acabada",
	"pausa": "Sala: em pausa"}
const RODADA_VEZ := "Rodada %d · vez de %s"
const ALERTAS := "Alertas: %d"
## ORDEM-D-AUD-16-SEGUIMENTO: o estado da ligação até ao primeiro WELCOME (mestre.gd `_mostrar_ligacao`).
const LIGACAO := {
	"a_ligar": "A ligar à mesa…",
	"a_esperar": "A ligar à mesa… o servidor não responde; a tentar de novo.",
	# ORDEM-D-AUD-16-SEGUIMENTO-B (B-1): a PARADA por versão (o servidor não aceita esta versão do jogo). Não se tenta
	# de novo: o rótulo fica, com ou sem o Mestre já ter estado na mesa.
	"versao": "Ligação parada: há uma versão nova do jogo. Atualize a página.",
}
## Ordem 60: na folha (aba Figuras), a figura que o mapa não deixa pôr de pé (a recusa do pé, Ordem 58).
## R3 (FU-1 volta 2): sem o «✕» (a letra do jogo não o tem).
const NAO_DE_PE := " · não está de pé: %s (o mapa bloqueia a casa)"
const ALERTA := {
	"bloqueio_join": "Muitas entradas erradas (%s).",
	"segunda_ligacao": "%s abriu outra ligação.",
	"ligacao": "A ligação caiu; a tentar de novo.",
	"pausa": "Sala em pausa.",
	"recusa": "O servidor não aceitou: %s",
	# Ordem 62: a escala (ou o «Recomeçar») deixava figuras em casas que o mapa bloqueia (a regra da colocação).
	"escala_bloqueada": "A escala não mudou — o mapa bloqueia, na escala nova, a casa de: %s. Primeiro, tire do caminho quem lá está.",
	"recomeco_bloqueado": "«Recomeçar» não se fez — nesta escala o mapa bloqueia a casa de colocação de: %s.",
	"sem_envio": "Sem ligação: o comando não saiu.",
	# Ordem 21 (N18-2): servidor restaurado no fim com um motor de outra versão.
	"aviso_motor": "Sala restaurada com outra versão do motor: «Recomeçar» não vai funcionar.",
	# Ordem 34 (N27-2): o mesmo aviso, a dizer qual versão mudou (as frases de MOTOR_MUDOU, juntas).
	"aviso_motor_qual": "Sala restaurada com outra versão do motor — %s. «Recomeçar» não vai funcionar.",
	# Ordem 49 (A): o pedido da vista não saiu até ao tecto (mestre.gd, TENTATIVAS_VISTA_MAX).
	"vista_sem_pedido": "A vista da mesa não se pediu (%d tentativas). Toque em «Atualizar».",
	# ORDEM-D-AUD-16-SEGUIMENTO-B (B-1): o servidor não aceita esta versão (ERRO «versao»), como no lobby e no HUD.
	"versao": "Há uma versão nova do jogo. Atualize a página.",
}

## Ordem 34 (N27-2, sentença da bancada): cada nome de `quaisDiferem` em palavra simples (o hash nunca vai ao ecrã).
const MOTOR_MUDOU := {
	"vlabSha": "o motor (VLAB) mudou",
	"dmgVersao": "a versão de dano mudou",
	"levelupSha": "a versão de subida de nível mudou",
}

# ---------------------------------------------------------------- figuras
const LADO := {"jogadora": "jogadora", "criatura": "criatura", "npc": "NPC"}
const MODO := {"manual": "À mão", "semi": "Com o meu Confirmar", "auto": "Automático"}
const VIDA := "vida %s/%s"
const PA := "PA %s/%s"
const CONSUMIVEIS := "consumíveis: %s"  # F4
const NAO_COLOCADA := "não colocada"
const OCULTA := "oculta"
const CAIDA := "caída"
const MORTA := "morta"
const ARMA_CAIDA := "arma caída"
const ARMA_QUEBRADA := "arma quebrada"
const CORPO := "corpo quebrado"

# ---------------------------------------------------------------- câmara livre (decisão 10, ordem 6; site REF_29)
# Os textos do site (jogo.js, na forma «você» da REF_30). Só no ecrã do Mestre.
const CAMARA_LIVRE_ENTRAR := "Entrar na câmera livre"
## R3 (FU-1 volta 2, 29/11/2026): a letra do jogo (Open Sans SemiBold, sem letras de recurso na web) não tem «⟲», «▲»
## nem «▼» — saíam quadrados no celular. Sem o «⟲»; subir e descer com «+» e «−» (a letra tem os dois). O teste mede os
## glifos desenhados (mestre.gd `_glifos_em_falta`).
const CAMARA_LIVRE_SAIR := "Voltar à câmera do jogo"
const CAMARA_LIVRE_DICA := "Arraste na tela para olhar · manípulo ou WASD para andar · + e − para subir e descer"
## FU-1 (28/11/2026): a dica num tabuleiro apertado (o retrato do celular), numa linha que não toca nos controlos.
const CAMARA_LIVRE_DICA_CURTA := "Arraste na tela para olhar"
const CAMARA_LIVRE_SUBIR := "+"
const CAMARA_LIVRE_DESCER := "−"

# ---------------------------------------------------------------- aviso da primeira entrada (emenda 2)
## Ordem 34 (N32-1, sentença da bancada): o bloco dos avisos que o Mestre perdeu (um bloco, um toque para fechar).
const PERDIDOS_LIMITE := "perdidos por limite: %d"
const AVISOS_FORA_1 := "1 aviso enquanto estavas fora:"
const AVISOS_FORA := "%d avisos enquanto estavas fora:"
const LINHA_AVISO := "%s — %s"
const FECHAR_AVISOS := "Fechar"
const AVISO_PRIMEIRA := "Este ecrã é só do Mestre."
const ENTENDIDO := "Entendido"

# ---------------------------------------------------------------- terminar e recomeçar (N4, 08/11)
# Resposta do Mestre à N4: «Claro que quero». Como no site (jogo.js terminarBatalha, M-014): «Terminar»
# pede «Sim, terminar»; «Recomeçar» é a mesma batalha do zero. Os dois pedem segundo toque.
const TERMINAR_BATALHA := "Terminar batalha"
const SIM_TERMINAR := "Sim, terminar"
const RECOMECAR := "Recomeçar"
const SIM_RECOMECAR := "Sim, recomeçar"

# ---------------------------------------------------------------- «Não acontece nada» (ordem 8, item 5; site REF_34)
## No fim da lista do «Escolher outra»: escolha só do Mestre, fora da tabela (o texto é o do site).
const NAO_ACONTECE_NADA := "Não acontece nada"

# ---------------------------------------------------------------- mudar a escala (ordem 8, item 8)
## Acção só do Mestre, sem custo: as posições ficam em casas; o já andado na volta conta em metros.
const ESCALA_ATUAL := "Escala: %s m por casa"
const ESCALA_NOVA := "Nova escala: %s m"
const ESCALA_MENOS := "−"
const ESCALA_MAIS := "+"
const MUDAR_ESCALA := "Mudar a escala"
const SIM_MUDAR_ESCALA := "Sim, mudar para %s m"
