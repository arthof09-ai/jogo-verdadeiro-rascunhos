# ESTADO — ECRÃ DO MESTRE: FU-1 VOLTA 4 (pormenor, passo a passo)

Conta 1 (Opus 5.5), PC do cunhado, `fable/integracao-50`, 30/11/2026, início às 07:57. Uma só sessão neste clone: só
houve um lançador (`lanca-fu1v4.cmd`, 07:56), e nenhum ficheiro mudou enquanto eu só lia. Base: `HEAD = d456bec`,
conferido com `git rev-parse HEAD` e `git ls-remote`, e a ponta não tinha andado.

## Passo 1 — código (`c781eb3`, listas `0e60aff`)

**D-col (follow-up 1): «colar» ou «declarar»?** Medi primeiro. Com o desvio na medida, o teste sem cabeça dá nomes
descolados em **21 dos 30** estados que não são a câmara do jogo por omissão: zoom 1/2/3, 360°, panorama, câmara livre
e cartão aberto. São **43** nomes somados, e o maior desvio é **179,71 px CSS** (o Orc, zoom 3,0 com as abas
escondidas: 161,10 para a direita e 79,63 para baixo). É o próprio arranjo (`nomes_sem_sobrepor.gd`). Quando o nome
não cabe por cima da figura (a borda, uma caixa por cima, uma pilha mais alta do que o tabuleiro), o arranjo
empurra-o para dentro, ou para baixo da caixa, em vez de o cortar ou esconder. Colá-lo sempre obrigava a cortar ou a
esconder nomes, ou a mudar o enquadramento da câmara com cartão (a causa da F5 era precisamente enquadrar pela caixa
arrumada). Não é uma volta curta. **Decisão: declarar a cedência**, com o desvio medido, e apertar a guarda em todo o
resto. Fica assim:

- `mestre.gd` (`medir_ecra`, `_desvio_css`): cada nome à vista descolado leva o desvio em px CSS. É o `offset` do
  Label3D levado ao ecrã como em `caixa_no_ecra` (x para a direita, y para baixo). A linha da consola traz
  `descolados=nenhum` ou `«nome»(dx,dy)…`. A subida por cima do nome da figura da frente continua a não ser desvio:
  é o arranjo de sempre, e a definição de «colado» não mudou.
- Teste (`ecra_mestre_retrato.gd`, `_descolados_medidos`): em cada estado com nomes (os 6 enquadramentos e a câmara
  livre, × 2 estados de abas × 2 geometrias, e o cartão aberto × 2), *colados + descolados = à vista*, com cada
  desvio medido e diferente de zero. São +30 verificações: 795 → **825**. Por omissão continua a exigir-se *todos
  colados*.
- Guarda web (`prova-web.mjs`): em **todos** os estados medidos, cada nome à vista colado (`colados = à vista`).
  A excepção é a cedência declarada `CEDENCIA_COLADOS`, os 3 estados de cartão em retrato: o tabuleiro tem 159 px
  CSS e os 4 nomes empilhados não cabem entre as figuras e o «Entrar na câmera livre». Aí exige-se o desvio medido,
  e as contas fecham sempre. Os 4 estados de cartão em paisagem passam a exigir **todos à vista e todos colados**,
  como a entrada (`todos=true`).
- Passo do CI (`f2-aparelhos.yml`): a mesma regra (`confereNomes`), fail-closed. Sem o campo `descolados`, chumba.
  Corrido sobre o relatório da paisagem volta 2, que não tinha o campo, dá exit=1.

**D-ci (follow-up 3):** `assente=sim` exigido no `criterio` da prova web e no `confereNomes` do CI, que corre na
entrada e em todos os estados.

**D-pinca (follow-up 2):** `f.pinca` na guarda. Dois dedos na horizontal, no meio do tabuleiro, afastam-se de 60 a
110 px CSS em 15 passos. Esperam 2,5 s afastados, e é aí que o ecrã imprime as medidas a meio. Depois aproximam-se
de volta a 60, sem levantar os dedos. O relatório guarda as medidas a meio, o maior `fora` a meio e o rasto até ao
ecrã assente. Duas correcções no caminho, ambas medidas:
1. A 1.ª versão afastava de 60 a 150 (×2,5). O zoom por omissão é **1,5** (`Apresentacao.ZOOM_PADRAO`), e 1,5 × 2,5
   bate no tecto 3,0. Ao aproximar, o zoom voltava a 1,2 e não a 1,5. Passou a 110 (1,5 × 110/60 = 2,75).
2. Com a pinça a meio da bateria (depois de «abas visíveis outra vez»), o zoom e o sítio da câmara já não voltavam
   *exactamente* ao de antes. Em paisagem, o «afastar para os nomes» só corre com o zoom por omissão exacto
   (`mestre.gd` `_afastar_para_os_nomes`), e deixou de correr nos estados seguintes: a corrida 2 (`--gpu`) deu a
   «Arqueira de Bancada» descolada 4,02 px já na entrada da paisagem, e 21 FALHAs. A pinça passou a ser o
   **último** gesto da guarda, em retrato com o cartão de desgraça aberto, e o resto da corrida mede o mesmo de
   antes. O estado depois dela (`retrato: pinça com o cartão de desgraça`) é do mesmo tabuleiro de 159 px e entra
   na cedência. A guarda mede-o com o critério dos outros: fora 0, assente, contas, indicador.

Export do código final (cliente de `c781eb3`): `<casa>/fable-mapa/build-ecra-mestre-fu1v4-final/web`,
`index.pck` `f61a754a8cace17a0964cac252b363e8f655475cd829ba472bab87220a0d4819`. O `prova-web.mjs` e o passo do
CI não vão no export.

## Passo 2 — erratas da volta 3 e origem do NUL (`b0447dc`)

- **D-relato.** Pela API, os runs dos 9 commits `49bd5df..e423d5c` (`ci/volta3-runs-em-falha.txt`): **3 runs em
  falha**, não 1. São o `989436e` Aparelhos `46365980101` (a guarda parou nos cartões em retrato, «nem
  «VoltarEscolha» nem «TituloEscolha» à vista»: era a ferramenta, corrigida em `e6b8079`) e, no `4f78345`, o Testes
  `46367396429` (a m8, as duas R1) **e** o Aparelhos `46367396558` (com a m8 a lista não rola: «a consola não deu o
  centro de «VoltarEscolha»»). A sentença viu os dois do `4f78345`; o do `989436e` não estava em documento nenhum,
  só na mensagem do `e6b8079`. *(Errata, FU-1 volta 5: não. A mensagem do `e6b8079` descreve a correcção da
  ferramenta — «no SwiftShader o título saía da vista antes de o «Voltar» aparecer» — mas nunca cita o run `46365980101`
  nem o commit `989436e`. O do `989436e` não estava em documento nenhum.)*
- **D-ci (volta 3).** A secção «## CI» do ESTADO-FINAL da volta 3 ficou preenchida com a tabela dos runs (errata
  marcada).
- **D-m13.** O parêntese passa a dizer que a m13 é **731 de 733**.
- **D-ffprobe.** O `ffprobe.txt` passa a dizer «código d6eb512». Não me fiei na afirmação da volta 3 e refi o
  export: pus o cliente de `d6eb512` na cópia de trabalho (`git checkout d6eb512 -- rascunhos/cliente`), exportei
  para `<casa>/fable-mapa/build-fu1v4-reconfere-d6eb512/web` e repus o HEAD. O pck saiu
  `92454e02e4c7d1fce60ffd0749de17efa91d8e4a675d7850269cd8041d171c21`, igual ao do vídeo (`-fu1v3-final`) e ao do
  `-intermedio-6-e6b8079`.
- **D-exit (volta 3).** Corri outra vez o passo da volta 3 (`f2-guarda/passo-ci-mestre.js`, igual byte a byte ao
  do CI de `e423d5c`) sobre os dois `prova-web.json` dela. Deu a mesma saída byte a byte que os
  `passo-ci-mestre.txt` guardados, com exit=0, e acrescentei `exit=0` aos dois.
- **D-nul.** Origem achada e reproduzida (`origem-do-nul/nul-origem.txt`, `ferramentas/nul-origem.gd`). A chave dos
  recibos é `seatId + '\u0000' + id` (`servidor/nucleo/sala.js` l.164). A vista do Mestre leva-a em cada cartão
  pendente (`origemCartao`, l.2126–2128). O `JSON.parse_string` do Godot descodifica o escape, o `String` não
  guarda o NUL e põe U+FFFD com este aviso. A fixture `mesa-mestre.json` tem um escape destes, e é o aviso ao
  arranque das suites do Mestre. Na prova web saem 4 em cada modo: 2 quando chega o cartão de dados e 2 quando
  chega o de desgraça. O cliente nunca lê `origem.chave`, e nenhuma medida muda. Não se corrige aqui: é a chave do
  journal do servidor, fora do ecrã do Mestre.
- **D-stale.** Já estava corrigido antes desta volta: a PAISAGEM VOLTA 2 (`9a6ef8c`, item 9) mudou o comentário,
  hoje `mestre.gd` l.1954, «o indicador no canto de cima, à direita». Não lhe toquei.

## Passo 3 — provas no código final

- **Teste sem cabeça:** **825/825** (suite, HEAD `0e60aff`). A cedência no teste, estado a estado, está em
  `suites/cedencia-no-teste.txt`.
- **Guarda web, export `f61a754a…`, guarda final (`ecb5ece`, tecto de 120 s — ver o passo 4; as corridas com o tecto de
  45 s deram o mesmo, e foram substituídas):** SwiftShader **PROVA WEB OK**, exit=0; `--gpu` **PROVA WEB OK**, exit=0. São
  **29 medidas que valem**: 11 em retrato, 11 em paisagem e 7 com cartão. Todas têm `assente=sim` e `fora` 0, e
  só 3 têm nomes descolados, todas na cedência (`f2-guarda/final-*/nomes-por-estado.txt`). Os desvios na cedência:
  a «Arqueira de Bancada», (0,00; 42,36) a (0,00; 42,37) px CSS para baixo, nos dois modos. Nas corridas
  intermédias foi de 35,55 a 42,37 px, e numa delas o descolado era o Lobo. *(Errata, FU-1 volta 5: em duas — t1, o Lobo
  (0; 35,55), e t2, o Lobo (0; 39,02); as corridas estão guardadas em `../ordem-ecra-mestre-fu1-volta5/volta4-intermedias/`.)*
- **Pinça na guarda:** SwiftShader com **16** medidas a meio (dedos afastados) e maior `fora` **0**; `--gpu` com 7
  medidas e 0. O `fora` do rasto inteiro também é 0. As corridas com o tecto de 45 s deram 18 e 8 medidas *(guardadas na FU-1 volta 5:
  `../ordem-ecra-mestre-fu1-volta5/volta4-intermedias/prova-web-final-swiftshader` e `-final-gpu`)*, também
  com 0.
- **A pinça do 6,11, à letra:** o roteiro da volta 2 até à pinça (`ferramentas/passos-pinca-6-11-retrato.json`, os
  53 primeiros passos do `roteiro.json` da volta 2), corrido em `--gpu` com o export final (`pinca-6-11/`). O
  6,11 da volta 2 saiu a 36,86 s, depois da pinça `[300,300,40,140,14]` com as abas escondidas. Agora, nas janelas
  dos 5 gestos (3 pinças e 2 arrastos), o maior `fora` é **0,0** (`pinca-6-11/mestre-retrato/gestos.txt`). *(Errata, FU-1
  volta 5: 4 janelas com medidas + 1 sem medidas — a da pinça `[300,150,40,150,16]`, 45,1–48,7 s, tem 0 medidas; a
  foto 04d, a seguir, dá fora 0,0.)* O
  roteiro mostra também a cedência na câmara que o Mestre mexeu. Depois da pinça, com as abas escondidas, ficam 2
  nomes descolados de lado, (−57,51; 0) e (115,28; 0). Depois do arrasto e das pinças com as abas visíveis, ficam
  até 3 descolados, o maior (0,00; 131,62) px CSS para baixo. Tudo com `fora` 0 e as contas a fechar.
- **Mutações:** `mutacoes/resumo.txt`. A c1 dá 813/825 no teste, PROVA WEB FALHOU (34) e exit=1 no passo do CI.
  Os relatórios adulterados dão `assente=nao` exit=1, descolado fora da cedência exit=1, sem desvio exit=1, e o
  descolado na cedência exit=0.
- **Fotos** (`--gpu`, mesa de prova na porta 8597, export final): `prova-final/mestre-retrato/` e
  `prova-final/mestre-paisagem/`, cada foto com a medida em `roteiro.json`. A **08d retrato** (câmara livre, abas
  escondidas) tem 2 de 3 à vista e 1 colado. O «Espadachim de Bancada» está descolado
  **(0,00; 51,10) px CSS** para baixo, por baixo do seu peão, como a sentença viu. Isto é a cedência na câmara
  livre. A 08d paisagem tem 2/3 à vista e 2/3 colados, sem descolados. Fotos dos cartões e da pinça na guarda:
  `f2-guarda/final-*/web-13…18`.
- **Suites** (`suites/`, `git rev-parse HEAD` na 1.ª linha de cada log, `exit=` na última): ecra_mestre_retrato
  825/825, rodar_testes 333/333, pecas_mestre 337/337, abrir_mestre 67/67, medir_mestre «0 falha(s), 0 sem
  medida», aparelhos_f2 46/46, hud_acoes 70/70, caixa_jogadora 70/70, caixa_janela 123/123, camera_segue 22/22,
  canário 10/10, abrir_scripts 118 scripts 0 falhas, medir_painel_config «0 falha(s)», abrir_clareira 22/22,
  servidor 459/459. Todas com exit 0.

## Passo 4 — o tecto da espera pelo ecrã assente (`ecb5ece`, listas `bf25e57`)

O CI de `0e60aff` (Aparelhos `46407491379`) **chumbou** no web-chromium com 6 FALHAs, todas «a medida é a do ecrã
assente (assente=nao)». Foi o follow-up 3 a morder. Os 6 estados foram lidos no tecto de 45 s, e o ecrã assentava
depois: na consola desse run, a entrada em retrato assenta 48 s depois da 1.ª medida, e as abas escondidas 61 s
depois. O runner dá poucos quadros por segundo (107 medidas em toda a corrida). O CI **verde** de `d456bec`, antes
desta volta, já tinha passado uma medida destas sem dar por ela («abas escondidas», retrato, lida aos 45,07 s com
`assente=nao`). Tudo em `ci/ci-assente-tecto.txt`. Correcção: o tecto passa de 45 s a **120 s**, e o job web-chromium
de 45 para 75 min. O critério não muda. Os Aparelhos de `b0447dc` e `c92d943` correram com o tecto velho.

## Um tropeço meu (sem efeito nas provas)

Guardei a prova do NUL numa pasta `nul/`. No Windows, `nul` é um nome reservado (o dispositivo nulo): o Git Bash
criou a pasta, mas o git não a conseguia abrir («could not open directory»), e ela não entrou em nenhum commit.
Lá dentro estava só a 1.ª saída do script, com as linhas fora de ordem. Refiz a saída em `origem-do-nul/` e apaguei
a pasta `nul/`.
