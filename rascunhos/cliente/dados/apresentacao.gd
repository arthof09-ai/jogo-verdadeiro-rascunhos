extends RefCounted
## apresentacao.gd — ORDEM DADOS DE APRESENTAÇÃO: a TABELA ÚNICA dos dados de APRESENTAÇÃO do cliente.
##
## Um ficheiro, todos os números e cores de apresentação com nome (padrão: o `dados.gd` do jogo do ViktorKav).
## Os consumidores lêem DAQUI (`const Apresentacao := preload("res://dados/apresentacao.gd")`).
##
## Esta tabela ORGANIZA, não afina: cada valor é o que já estava no código no dia da consolidação
## (fable/integracao-50 @ cbe7729), copiado tal e qual — o mesmo literal, para o ecrã ficar igual pixel a pixel.
## Valor que pareça errado NÃO se corrige aqui: regista-se como pendência (ver PENDENCIAS, no fim).
##
## FRONTEIRA DURA: nada de COMBATE (vida, ataque, defesa, PA, custos) — isso é do servidor e do cânone (fichas).
##
## A PALETA DO AMBIENTE (luz do sol, sombra, contorno, neblina, céu × 4 horas) NÃO se copia para aqui: a fonte
## única é o color_script fechado na Ordem 65 (res://arte/ambiente/color_script.gd). A tabela só aponta para ele.

# ================================================================ ambiente (fonte: Ordem 65)

## O color script das 4 horas — fonte única da paleta do ambiente (fechado na Ordem 65).
const COLOR_SCRIPT := "res://arte/ambiente/color_script.gd"

# ================================================================ paleta da interface (papéis)
# Os papéis com valor são os que o cliente já usa. Os 6 papéis (bronze, ouro, sangue, lendário, raro, mágico) têm
# o valor da paleta C — Noite e Brasa, palavra do Mestre (21/11/2026, Ordem PALETA-C), escritos abaixo tal e qual.

## Os 6 papéis da paleta C — Noite e Brasa (palavra do Mestre, 21/11/2026).
const COR_BRONZE := Color("CD7F32")
const COR_OURO := Color("FFC93C")
const COR_SANGUE := Color("C1121F")
const COR_LENDARIO := Color("FF5E00")
const COR_RARO := Color("4361EE")
const COR_MAGICO := Color("9D4EDD")

## As cores da caixa da ordem e do retrato — TESTE VISUAL da Ordem CAIXA-TESTE-ESTETICA (21/11/2026): a linguagem do
## protótipo (jogo.css dos mockups aprovados), «pergaminho e dourado sobre painéis escuros». Constantes PRÓPRIAS da
## caixa: já não lêem dos papéis da paleta C (a tabela da paleta C acima não muda; os papéis ficam como acentos).
## Painel da caixa da ordem (hud/caixa_ordem.gd COR_PAINEL): castanho quase preto rgba(16,12,8,.55).
const COR_CAIXA_PAINEL := Color(Color8(16, 12, 8), 0.55)
## Moldura das figuras da caixa da ordem (hud/caixa_ordem.gd COR_MOLDURA): ouro #c9a227 a .85.
const COR_CAIXA_MOLDURA := Color(Color("c9a227"), 0.85)
## Letras da caixa da ordem (título, modo, nomes, «na vez»): pergaminho #f3e9d2.
const COR_CAIXA_TEXTO := Color("f3e9d2")
## Fundo do retrato (hud/retratos.gd COR_FUNDO_PADRAO e o fundo da moldura em hud/caixa_ordem.gd): rgba(10,8,5,.82).
const COR_RETRATO_FUNDO := Color(Color8(10, 8, 5), 0.82)

## Fundo do ecrã de entrada (lobby).
const COR_FUNDO := Color(0.10, 0.13, 0.18)
## Opacidade dos painéis e dos botões em repouso.
const OPACIDADE_PAINEL := 0.55
## Painel (PanelContainer) do HUD e do lobby.
const COR_PAINEL := Color(0.06, 0.07, 0.10, OPACIDADE_PAINEL)
## Botões do HUD: repouso, por cima, carregado, desligado.
const COR_BOTAO := Color(0.10, 0.12, 0.16, OPACIDADE_PAINEL)
const COR_BOTAO_POR_CIMA := Color(0.16, 0.19, 0.25, OPACIDADE_PAINEL + 0.1)
const COR_BOTAO_CARREGADO := Color(0.20, 0.40, 0.65, 0.85)
const COR_BOTAO_DESLIGADO := Color(0.10, 0.12, 0.16, 0.35)
## O miolo da engrenagem ⚙ (a cor do botão em repouso, opaca).
const COR_BOTAO_OPACO := Color(0.10, 0.12, 0.16, 1.0)
## Moldura do foco (teclado/comando) nos botões.
const COR_FOCO := Color(1.0, 0.9, 0.4)
## Texto, texto fraco (botão desligado) e o contorno escuro das faixas.
const COR_TEXTO := Color.WHITE
const COR_TEXTO_FRACO := Color(1, 1, 1, 0.45)
const COR_CONTORNO_TEXTO := Color(0, 0, 0, 0.9)
## Aviso do lobby (texto amarelo).
const COR_AVISO := Color(1.0, 0.85, 0.45)
## Campo do lobby fora dos limites: a borda/dica e o fundo.
const COR_FORA := Color(1.0, 0.55, 0.45)
const COR_FUNDO_FORA := Color(0.20, 0.09, 0.08, 0.9)
## Contorno dos números de dano: quando o golpe é em mim (vermelho escuro) e quando não é (preto).
const COR_CONTORNO_DANO_EM_MIM := Color(0.55, 0.0, 0.0)
const COR_CONTORNO_DANO := Color(0.0, 0.0, 0.0)
const COR_HALO_DANO := Color(0.0, 0.0, 0.0, 0.75)  # HUD-MESA-PROTÓTIPO bloco D: o halo por trás do número de dano
## F3-LEGIBILIDADE (opção A do Mestre, 2026-12-14): o traço dos números de dano engrossa (FontVariation.variation_embolden
## sobre a mesma letra). Medido na bateria canónica (CONFIG-OCR v2, captura inteira 1920×1080): sem negrito o detector do
## leitor perde números de dois algarismos sobre água e sombra.
const NEGRITO_DANO := 1.0

## Cores dos números de dano por tipo (PROVISÓRIO desde o HUD: a paleta final é da V1.2, Plano B).
## As chaves "cortante" e "perfurante" são as das fichas de exemplo do servidor.
const CORES_DANO := {
	"fisico": Color(1.0, 0.96, 0.88),
	"corte": Color(1.0, 0.85, 0.80),
	"cortante": Color(1.0, 0.85, 0.80),
	"perfuracao": Color(1.0, 0.90, 0.75),
	"perfurante": Color(1.0, 0.90, 0.75),
	"impacto": Color(0.95, 0.90, 0.80),
	"contundente": Color(0.95, 0.90, 0.80),
	"agua": Color(0.40, 0.75, 1.0),
	"fogo": Color(1.0, 0.55, 0.15),
	"eletrico": Color(1.0, 0.95, 0.30),
	"gelo": Color(0.75, 0.95, 1.0),
	"veneno": Color(0.55, 0.95, 0.35),
	"cura": Color(0.45, 1.0, 0.60),
}
## Tipo de dano sem cor na tabela.
const COR_DANO_SEM_TIPO := Color.WHITE

# ================================================================ contador de Vantagem/Desvantagem (Plano 2, F3)
# DESENHO-CONTADOR-VD-v2.md (na raiz do repo): os tons dele (§1.3), o fundo DENSO (EM-VD-10: alfa ≥ .95), a moldura e o
# pergaminho da caixa da ordem (a gramática da casa). Valores do desenho, tal e qual.

## Verde da Vantagem (§1.3): #46C96A.
const COR_VD_VANTAGEM := Color("46C96A")
## Vermelho da Desvantagem (§1.3): #FF5347.
const COR_VD_DESVANTAGEM := Color("FF5347")
## O neutro é pergaminho sem cor (§1.2): a mesma letra da caixa da ordem.
const COR_VD_NEUTRO := COR_CAIXA_TEXTO
## O fundo da caixa e do painel: `--painel-denso` (EM-VD-10), o castanho da caixa da ordem a .96.
const COR_VD_FUNDO := Color(Color8(16, 12, 8), 0.96)
## A borda de 1 px de ouro (`--linha`): a moldura da caixa da ordem.
const COR_VD_MOLDURA := COR_CAIXA_MOLDURA
## As palavras do mundo de cada fonte (§5.2), na voz da HUD («você»). As chaves são as do servidor (contador-vd.js).
const TEXTO_FONTES_VD := {
	"caida": "caída",
	"fraca": "fraca",
	"corpoPartido": "corpo partido",
	"elevado": "você está por cima dele",
	"flanco": "flanco",
	"oportunidade": "golpe de oportunidade",
}

## Controlos da câmara livre do Mestre: fundo 1e2830 a 30% (a dica usa-o a 45%), borda e o «nub» do manípulo.
const COR_CAMARA_LIVRE_FUNDO := Color(30.0 / 255.0, 40.0 / 255.0, 48.0 / 255.0, 0.30)
const COR_CAMARA_LIVRE_BORDA := Color(1.0, 1.0, 1.0, 0.55)
const COR_CAMARA_LIVRE_NUB := Color(1.0, 1.0, 1.0, 0.85)

# ================================================================ HUD-MESA-PROTÓTIPO (a cara do protótipo, 17/12/2026)
# Os valores são os do protótipo de referência (jogo-t1, gh-pages 410dd02: jogo.css :root e as regras citadas), tal e
# qual; nada inventado. A faixa de baixo (#faixa), o indicador da vez (.turn), o chip da ficha (#fichachip), os números
# de dano (.dano) e a prévia do ataque.

## `--ouro-claro` #ffe9a8: o nome de quem tem a vez (.turn .tn) e o nome no chip (#fichachip .fname); o total do dano.
const COR_OURO_CLARO := Color("ffe9a8")
## `--ouro` #c9a227: o distintivo da rodada (.turn .rd) e a linha de separação do indicador.
const COR_OURO_PROTOTIPO := Color("c9a227")
## `--ouro-vivo` #ffd94d: a parcela de bónus do dano (.dano.t-bonus) e a borda do botão principal.
const COR_OURO_VIVO := Color("ffd94d")
## Letra escura do distintivo da rodada (#1c1508).
const COR_RODADA_TEXTO := Color("1c1508")
## `--pergaminho-fraco` #cbbd93: «VEZ DE», a linha de mensagem e os rótulos do chip.
const COR_PERGAMINHO_FRACO := Color("cbbd93")
## `#mensagem b` #fff3d0: a letra clara da mensagem e do botão principal.
const COR_PERGAMINHO_CLARO := Color("fff3d0")
## `--painel` rgba(16,12,8,.55): o fundo da faixa e do chip.
const COR_FAIXA_FUNDO := Color(Color8(16, 12, 8), 0.55)
## `--linha` rgba(201,162,39,.85): a borda de cima da faixa e a do chip.
const COR_FAIXA_LINHA := Color(Color8(201, 162, 39), 0.85)
## `.btn.primary`: linear-gradient(#8a6a1c,#6d5313) — o meio do gradiente, num só tom (o Confirmar, o Atacar).
const COR_BOTAO_PRINCIPAL := Color("7c5f18")
## `.bar` (o fundo das barras do chip): rgba(255,255,255,.16).
const COR_BARRA_FUNDO := Color(1.0, 1.0, 1.0, 0.16)
## `.bar.vida i`: linear-gradient(90deg,#a83226,#d05545) — as duas pontas.
const COR_BARRA_VIDA_A := Color("a83226")
const COR_BARRA_VIDA_B := Color("d05545")
## `.bar.alma i`: linear-gradient(90deg,#5b4a9e,#8a76c9) — as duas pontas.
const COR_BARRA_ALMA_A := Color("5b4a9e")
const COR_BARRA_ALMA_B := Color("8a76c9")
## `.dano.t-total` (o total maior, depois das parcelas): 26 px as parcelas, 34 px o total — a razão 34/26.
const RAZAO_TOTAL_DANO := 34.0 / 26.0
## A prévia do ataque (cena.js showPrevia: caminho aceso, contorno do obstáculo, marca do alvo). PROVISÓRIO: estes três
## tons são escolha desta ordem (o protótipo desenha-os em three.js, sem uma cor única copiável); o alvo usa o vermelho
## do alvo da mesa. A palavra é do Mestre.
const COR_PREVIA_CAMINHO := Color(1.0, 0.93, 0.60, 0.45)
const COR_PREVIA_OBSTACULO := Color(1.0, 0.55, 0.15, 0.70)
const COR_PREVIA_ALVO := Color(1.0, 0.30, 0.25, 0.70)
## Zoom do protótipo (jogo.js zoom-mais/menos e cena.js zoomRange): passo 0,25; o mais aberto 0,45×; o mais fechado é
## a largura visível de 3 m. A largura de base (zoom 1) é a do campo × 1,25 (cena.js baseWidthPadrao).
const ZOOM_PASSO := 0.25
const ZOOM_MIN_PROTOTIPO := 0.45
const LARGURA_VISIVEL_MIN_M := 3.0
const LARGURA_BASE_FATOR := 1.25
const INCLINACAO_BASE_RAD := 1.12  # cena.js baseWidthPadrao: o termo das linhas usa sin(1,12)
const FAIXA_BASE_PX := 110.0  # cena.js baseWidthPadrao: a altura útil é a do ecrã menos 110 px (a faixa)

# ================================================================ paleta da mesa (arena da jogadora)

const COR_MESA_CHAO := Color(0.30, 0.42, 0.26)
const COR_MESA_LINHAS := Color(0.0, 0.0, 0.0, 0.35)
const COR_MESA_MOVER := Color(0.30, 0.75, 1.0, 0.45)
const COR_MESA_ALVO := Color(1.0, 0.30, 0.25, 0.50)
const COR_MESA_CURSOR := Color(1.0, 0.90, 0.30, 0.65)
## Figuras: a minha, das outras jogadoras, das criaturas, mortas.
const COR_FIGURA_PROPRIA := Color(0.35, 0.60, 1.0)
const COR_FIGURA_JOGADORA := Color(0.40, 0.85, 0.50)
const COR_FIGURA_CRIATURA := Color(0.85, 0.35, 0.30)
const COR_FIGURA_MORTA := Color(0.35, 0.35, 0.35)
## Casa a arder (a mesma na arena da jogadora e na do Mestre).
const COR_FOGO := Color(1.0, 0.45, 0.10, 0.55)
## A marca da casa recusada ao pé (Ordem 60) e o rótulo dela.
const COR_RECUSA := Color(0.80, 0.10, 0.36, 0.60)
const COR_RECUSA_ROTULO := Color(1.0, 0.78, 0.84)

# ================================================================ paleta da mesa do Mestre

const COR_MESTRE_LINHAS := Color(0.788, 0.761, 0.655, 0.5)  # c9c2a7
const COR_MESTRE_DESTAQUE := Color(0.792, 0.710, 0.467, 0.5)  # cab577 a 50%
const COR_MESTRE_CONTORNO_DESTAQUE := Color("f5d59b")
const COR_MESTRE_ANEL := Color("ffd28b")
## O ambiente de recurso da arena do Mestre (fundo e luz ambiente).
const COR_MESTRE_FUNDO_AMBIENTE := Color(0.52, 0.66, 0.8)
const COR_MESTRE_LUZ_AMBIENTE := Color(0.85, 0.88, 0.92)

# ================================================================ marcador de figura (o do site, cena.js r3)

## Anel de identificação, pela ordem de entrada (`units.size % 5`).
const PALETA_ANEIS := [Color("87b4b0"), Color("e5bb74"), Color("b98b9d"), Color("b5c3ce"), Color("b7b77c")]
const COR_PEDRA := Color("817c73")
const COR_PEDRA_LOBO := Color("777b79")
## Sombra de contacto / mancha da base: 080c12, opacidade 0,35.
const COR_CONTACTO := Color(0.031, 0.047, 0.071, 0.35)
const RAIO_ANEL := 0.56
const RAIO_CONTACTO := 0.5

# ================================================================ alturas das figuras (m)
# A altura-alvo de cada TIPO de figura. A ficha manda quando traz `visual.alturaM` (as figuras do site já vêm
# ×1,25: a Ong 2,625 m); sem ela, vale a do tipo. Hoje o cliente só desenha marcadores (não há passo de
# importação de GLB a escalar modelos) e os dois tipos usam a mesma altura por omissão.

## A escala das figuras: regra do Mestre, figuras ×1,25.
const ESCALA_FIGURA := 1.25
## Humano de 1,80 m × 1,25 (Plano B §B1).
const ALTURA_PADRAO := 2.25
const ALTURAS_POR_TIPO := {
	"marcador": ALTURA_PADRAO,
	"marcador-lobo": ALTURA_PADRAO,
}

# ================================================================ tamanhos da mesa (m)

## A ESCALA DO MUNDO (Ordem ESCALA; palavra do Mestre, 20/11/2026, como no protótipo `hudt1-escala`): o lado de uma
## casa NÃO é fixo — o Mestre escolhe-o (1 · 1,5 · 2 m por casa) no selector dele (mestre.gd, «Mudar a escala»), e o
## servidor guarda a escala viva no mundo (`mapa.casaM`, ROOM_SNAPSHOT / MASTER_VIEW). Esta tabela é a fonte única,
## no cliente, das escalas que valem e da PRÉ-DEFINIDA (1,5 m: a escala com que a sala nasce e a que vale enquanto o
## servidor não disse outra). No servidor, a mesma lista é `ESCALAS_CASA_M`/`CASA_M` de servidor/nucleo/sala.js; o
## teste do cliente (rodar_testes, _teste_escala_do_mundo) confere que as duas dizem o mesmo.
## Toda a conta em metros é casas × escala viva (nunca × esta constante quando o servidor mandou a escala).
## O MAPA (grelha_floresta.CASA_M, relevo_floresta.CASA_M) guarda o seu próprio 1,5 m — é a malha do relevo, não a
## escala do mundo: esses ficheiros são fontes do terreno do servidor, conferidas por SHA (ver PENDENCIAS).
const ESCALAS_CASA_M := [1.0, 1.5, 2.0]
## A escala pré-definida (m por casa): a da sala que nasce.
const CASA_M := 1.5
## A grelha por omissão da arena da jogadora (o ROOM_SNAPSHOT.mapa manda).
const GRELHA_LARGURA_PADRAO := 20
const GRELHA_ALTURA_PADRAO := 20
## A altura do rótulo da recusa acima da casa.
const ALTURA_ROTULO_RECUSA := 1.6

# ================================================================ ecrã e letra

## A resolução de referência da interface (a escala é min(janela / base)).
const LARGURA_BASE := 1920.0
const ALTURA_BASE := 1080.0
const FONTE_BASE := 22
const FONTE_MIN_PX_REAIS := 13.0  # acima dos 12 px pedidos
## V1.2 (Plano 2, F5 §4): os números de dano medem de 28 a 36 px REAIS no ecrã, em qualquer janela.
const NUMERO_DANO_MIN_PX := 28.0
const NUMERO_DANO_MAX_PX := 36.0
## VC7 item 2 (medição na janela, testes/medir_numero_dano.gd): o desenho perde 1–2 px face a font_size × escala. Por
## exemplo, a 1280×720, 42 un. × 0,6667 = 27,9999 e a fonte rasteriza a 27; com o contorno, o «7» lê-se como 26 px.
## Por isso o tamanho visa o MEIO da gama (31–34 px) e não as bordas, e a medida fica dentro dos 28–36.
## F3-LEGIBILIDADE: o teto do alvo sobe de 34 para 36 px (a borda de cima da gama V1.2): a bateria canónica mediu que a
## ALTURA do número é o que o detector do leitor precisa; a prova medida (testes/medir_numero_dano.gd) continua em 28–36.
const NUMERO_DANO_ALVO_MIN_PX := 31.0
const NUMERO_DANO_ALVO_MAX_PX := 36.0
const MARGEM_BASE := 24.0

# ================================================================ câmara da mesa

const ZOOM_PADRAO := 1.5  # palavra do Mestre

# ================================================================ pendências (valores por fechar ou a conferir)
# Registadas com o número; nenhuma se corrige nesta tabela.
const PENDENCIAS := [
	"Paleta: FECHADA pela Ordem PALETA-C (palavra do Mestre, 21/11/2026) — paleta C, Noite e Brasa: bronze CD7F32, ouro FFC93C, sangue C1121F, lendário FF5E00, raro 4361EE, mágico 9D4EDD (COR_BRONZE … COR_MAGICO acima).",
	"Cores da caixa/retrato: EM TESTE pela Ordem CAIXA-TESTE-ESTETICA (21/11/2026; antes: PALETA-C ponto 2, sangue 0.78 / ouro FFC93C 0.18 / raro opaco) — a linguagem do protótipo: painel rgba(16,12,8,.55), moldura ouro c9a227 a .85, letras pergaminho f3e9d2, fundo do retrato rgba(10,8,5,.82) (COR_CAIXA_PAINEL, COR_CAIXA_MOLDURA, COR_CAIXA_TEXTO, COR_RETRATO_FUNDO). Fecha-se com a palavra do Mestre sobre as fotos.",
	"Casa: FECHADA pela Ordem ESCALA (palavra do Mestre, 20/11/2026) — a casa é a escala do mundo, 1 · 1,5 · 2 m, escolhida pelo Mestre; pré-definida 1,5 m (ESCALAS_CASA_M / CASA_M acima). A malha do mapa (grelha_floresta, relevo_floresta) continua a 1,5 m: ver a linha seguinte.",
	"Casa no mapa: grelha_floresta.CASA_M e relevo_floresta.CASA_M (1,5 m) ficam no mapa, sem ler da tabela — os dois ficheiros são fontes do terreno do servidor (servidor/dados/terreno-floresta.json, conferido por SHA no rodar_testes); religá-los obriga a refazer o terreno com exportar_terreno.gd. Fica para quando o terreno se refizer por outra razão.",
	"Degrau: não há tamanho de apresentação de degrau no cliente; o degrau de uma casa é medido do relevo (grelha_floresta.degrau) e o limite de passagem é regra do servidor.",
	"Alturas: não há passo de importação de GLB que escale modelos; só a altura por omissão dos marcadores (2,25 m). Alturas-alvo por tipo de modelo ficam por definir quando a importação existir.",
	"CORES_DANO: marcadas PROVISÓRIO no HUD desde a V1.2 (Plano B).",
]
