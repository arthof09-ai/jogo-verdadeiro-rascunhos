# ESTADO-FINAL — ECRÃ DO MESTRE: FU-1 VOLTA 4 (volta curta)

Executor: conta 1 (Opus 5.5), PC do cunhado, `fable/integracao-50`, 30/11/2026, das 07:57 às ~09:25 (hora do PC). Uma só sessão
neste clone. Responde à sentença CORRECCAO-ECRA-MESTRE-FU1-VOLTA3 (APROVADO COM RESSALVAS 939/1000), follow-ups 1–5.
O FU6 da sentença não foi tocado: é da PAISAGEM-VOLTA2. Pormenor de cada passo: `ESTADO.md`.

**Base:** `d456bec`, conferido (`git rev-parse HEAD`); a ponta não tinha andado. **Código final: `ecb5ece`**
(listas em `bf25e57`). O cliente é o de `c781eb3`; `ecb5ece` só muda a guarda web e o CI. Export final:
`<casa>/fable-mapa/build-ecra-mestre-fu1v4-final/web`, `index.pck`
`f61a754a8cace17a0964cac252b363e8f655475cd829ba472bab87220a0d4819`.

**Nenhuma mecânica mudou.** Mudaram a medida do ecrã do Mestre (`mestre.gd`: o desvio de cada nome descolado), o
teste dele, a prova web e o passo do CI.

## O que a sentença pedia, e o que está feito

| # | Pedido | Feito | Prova |
|---|---|---|---|
| 1 | D-col: exigir `colados == total` com cartão e na câmara livre, **ou** declarar a cedência (nome empurrado + desvio medido) | **Declarada, e a guarda apertada em todo o resto.** Ver «A cedência», abaixo | `suites/cedencia-no-teste.txt`, `f2-guarda/final-*/nomes-por-estado.txt`, `prova-final/` |
| 2 | D-pinca: pinça na guarda web e re-executar o 6,11 | A guarda faz uma pinça (60 → 110 → 60 px CSS, 2,5 s com os dedos afastados) e mede a meio. SwiftShader: **16** medidas a meio; `--gpu`: **7**; CI: **14**. O maior `fora` a meio é **0** em todas. A pinça da volta 2 foi corrida à letra (o roteiro até lá, `[300,300,40,140,14]`, abas escondidas): o maior `fora` nas janelas dos 5 gestos é **0,0** *(errata, FU-1 volta 5: 4 janelas com medidas + 1 sem medidas — a 45,1–48,7 s tem 0; a foto 04d a seguir dá fora 0,0)*. O 6,11 não se reproduziu | `f2-guarda/final-*/`, `pinca-6-11/mestre-retrato/gestos.txt` |
| 3 | D-ci: `assente=sim` no `confereEstado`/`confere` do CI (e no `criterio`) | Feito nos três. **Mordeu logo no CI:** `0e60aff` chumbou 6 medidas lidas no tecto de 45 s com `assente=nao`. O ecrã assentava depois (48 a 61 s nesse runner). O CI **verde** de `d456bec` já tinha passado uma destas sem a ver. O tecto passou a 120 s; o critério não mudou | `ci/ci-assente-tecto.txt`; adulterado `assente-nao` → exit=1 |
| 4 | D-ci/D-exit/D-suites: secção «## CI»; o exit nos txt; o hash nos logs das suites | Secção abaixo, e também na volta 3 (errata). `exit=` em todos os `passo-ci-mestre-*.txt` desta volta e nos 2 da volta 3: corri o passo dela outra vez e deu a mesma saída byte a byte, exit=0. Cada log de suite tem o `git rev-parse HEAD` na 1.ª linha e o `exit=` na última | `f2-guarda/`, `../ordem-ecra-mestre-fu1-volta3/f2-guarda/final-*/passo-ci-mestre.txt`, `suites/` |
| 5 | Arrumação | **Comentário stale:** já corrigido pela PAISAGEM-VOLTA2 (`9a6ef8c`), hoje l.1954 «canto de cima, à direita»; não lhe toquei. **m13:** errata, 731 de 733. **Vídeo:** o `ffprobe.txt` diz agora «código d6eb512». Refiz o export do cliente de `d6eb512`, que deu o mesmo `92454e02…` byte a byte. **Acidentes de CI:** **3** runs em falha na volta 3, não 1: o `989436e` Aparelhos (a ferramenta, corrigida em `e6b8079`, e não estava em documento nenhum), e no `4f78345` o Testes **e** o Aparelhos. **NUL:** origem achada e reproduzida, sem efeito em nenhuma medida (abaixo) | `../ordem-ecra-mestre-fu1-volta3/ESTADO-FINAL-FU1-VOLTA3.md` (erratas), `ci/volta3-runs-em-falha.txt`, `origem-do-nul/` |

## A cedência dos nomes colados (follow-up 1), com os desvios medidos

**Porque não colei.** Com o desvio na medida, o teste mostra que o descolamento não está só nos 3 estados que a
sentença viu. Aparece em **21 dos 30** estados fora da câmara do jogo por omissão: zoom 1/2/3, 360°, panorama,
câmara livre e cartão aberto. São **43** nomes somados, e o maior desvio é **179,71 px CSS** (o Orc no zoom 3,0 com
as abas escondidas: 161,10 para a direita e 79,63 para baixo). É o próprio arranjo. Quando o nome não cabe por cima
da figura (a borda, uma caixa por cima, uma pilha mais alta do que o tabuleiro), o arranjo empurra-o para dentro,
ou para baixo da caixa, em vez de o cortar ou esconder. Colar sempre obrigava a cortar ou esconder nomes, ou a mudar
o enquadramento com cartão, e enquadrar pela caixa arrumada foi a causa da F5. Por isso declarei a cedência.

**O que a cedência diz.** Fora da câmara do jogo por omissão, **um nome à vista pode estar descolado da sua figura**:
empurrado para dentro pela borda, ou para baixo de uma caixa. A cedência cobre a câmara mexida pelo Mestre (zoom,
pinça, arrasto, 360°, panorama), a câmara livre e o cartão aberto em retrato. Nunca é em silêncio: cada descolado
tem o desvio medido em px CSS (x para a direita, y para baixo), a consola dá `descolados=«nome»(dx,dy)`, e as contas
fecham (colados + descolados = à vista). O nome continua dentro do tabuleiro (`fora` 0), sem cruzar caixas, e
legível. A subida por cima do nome da figura da frente não é desvio: é o arranjo de sempre. *(Errata, FU-1 volta 5:
a frase estava incompleta. O arranjo tem um 3.º passo (`nomes_sem_sobrepor.gd`, `_subir`): quando em baixo da caixa
não cabe, o nome **sobe por cima das caixas** — e isso é desvio, para cima (dy negativo). Medido no teste sem cabeça:
dy até −32,77 px CSS, o Lobo em «abas escondidas, câmara livre» (`suites/cedencia-no-teste.txt`). A cedência é:
empurrado para dentro pela borda, para baixo de uma caixa, ou para cima das caixas.)*

**O que a guarda exige agora.**
- **Teste sem cabeça:** em todos os 30 estados, as contas fecham e cada desvio está medido (+30 verificações,
  **825/825**). Na câmara do jogo por omissão continua a exigir-se **todos colados**.
- **Guarda web e passo do CI:** em **todos** os 29 estados medidos, **cada nome à vista colado**. Antes, só se
  exigia em 4 dos 28. A excepção são os 3 estados da cedência `CEDENCIA_COLADOS`: «retrato: «Escolher outra»
  aberto», «retrato: cartão de desgraça» e «retrato: pinça com o cartão de desgraça». São o tabuleiro de 159 px CSS
  com o cartão aberto, onde os 4 nomes empilhados não cabem entre as figuras e o «Entrar na câmera livre». Os 4
  estados de cartão em **paisagem** passam a exigir **todos à vista e todos colados**.

**Os desvios medidos** (código final):

| Onde | Nome descolado | Desvio (px CSS) | Fonte |
|---|---|---|---|
| Web, retrato, «Escolher outra» aberto / cartão de desgraça / pinça (SwiftShader, `--gpu` e CI) | «Arqueira de Bancada» | (0,00; 42,36–42,37), para baixo | `f2-guarda/final-*/nomes-por-estado.txt`, `ci/ci-bf25e57/` |
| Web, retrato, os mesmos estados (corridas intermédias) | a Arqueira ou o Lobo | 35,55 a 42,37, para baixo | `ESTADO.md`; *errata, FU-1 volta 5: os ficheiros em `../ordem-ecra-mestre-fu1-volta5/volta4-intermedias/` (t1 e t2: o Lobo, 35,55 e 39,02)* |
| Foto 08d retrato (câmara livre, abas escondidas) | «Espadachim de Bancada» | (0,00; 51,10), por baixo do peão | `prova-final/mestre-retrato/roteiro.json` |
| Foto 08d paisagem | nenhum (2/3 à vista, 2/3 colados, 1 escondido com o indicador) | — | `prova-final/mestre-paisagem/roteiro.json` |
| Teste sem cabeça, 21 estados | 43 nomes | até 179,71 | `suites/cedencia-no-teste.txt` |
| Câmara mexida pelo Mestre na web (pinças e arrastos do roteiro da volta 2) | até 3 nomes | até (0,00; 131,62) | `pinca-6-11/mestre-retrato/gestos.txt` |

**Mordem:** a mutação c1 (cada nome empurrado 6 px sem precisar) dá **813/825** no teste, **PROVA WEB FALHOU (34)**
no navegador e passo do CI **exit=1**. Nos relatórios adulterados, o passo do CI dá exit=1 para um descolado fora
da cedência e para um descolado sem o desvio; para um descolado na cedência, com o desvio, dá exit=0
(`mutacoes/resumo.txt`).

## Guarda web (export final `f61a754a…`, guarda final `ecb5ece`)

| Modo | Resultado | Passo do CI (`f2-guarda/passo-ci-mestre.js`, cópia do de `ecb5ece`) |
|---|---|---|
| SwiftShader | **PROVA WEB OK**: 29 medidas, todas `assente=sim` e `fora` 0, descolados só nos 3 da cedência | **exit=0** |
| `--gpu` | **PROVA WEB OK**, o mesmo | **exit=0** |
| `--gpu`, mutado c1 (`66a0f3cf…`) | **PROVA WEB FALHOU (34)** | **exit=1** |
| Relatórios adulterados (a partir do final SwiftShader) | `assente-nao` / `descolado-fora` / `sem-desvio` / `descolado-cedencia` | **exit=1 / 1 / 1 / 0** |

## O «Unexpected NUL character» (follow-up 5)

Vem do servidor. A chave dos recibos é `seatId + '\u0000' + id` (`servidor/nucleo/sala.js` l.164), e a vista do
Mestre leva-a na `origem` de cada cartão pendente (l.2126–2128). O `JSON.parse_string` do Godot descodifica o
escape, o `String` não guarda o NUL e põe U+FFFD no lugar, com este aviso. Está reproduzido em
`origem-do-nul/nul-origem.txt`: só o JSON com o escape dá o aviso, e a chave lida tem U+FFFD no 18.º carácter. A
fixture `mesa-mestre.json` tem uma ocorrência, e é o aviso ao arranque das suites do Mestre. Na prova web saem
**4** em cada modo: 2 quando chega o cartão de dados e 2 quando chega o de desgraça. O cliente nunca lê
`origem.chave`, por isso nenhuma medida é afectada. Não se corrige aqui: é a chave do journal do servidor, fora do
ecrã do Mestre.

## Suites no PC (HEAD `0e60aff` na 1.ª linha de cada log, `suites/`)

ecra_mestre_retrato **825/825**, rodar_testes 333/333, pecas_mestre 337/337, abrir_mestre 67/67, medir_mestre «0
falha(s), 0 sem medida», aparelhos_f2 46/46, hud_acoes 70/70, caixa_jogadora 70/70, caixa_janela 123/123,
camera_segue 22/22, canário 10/10, abrir_scripts 118 scripts 0 falhas, medir_painel_config «0 falha(s)»,
abrir_clareira 22/22, servidor **459/459**. Todas com `exit=0`. O cliente e o servidor de `0e60aff` são os do código
final: `ecb5ece` só muda o `prova-web.mjs`, que estas suites não correm, e o workflow.

## CI (`arthof09-ai/jogo-verdadeiro-rascunhos`, `fable/integracao-50`, pela API)

| Commit | Testes dos rascunhos | Aparelhos (F2) | Sonda de privacidade |
|---|---|---|---|
| `0e60aff` passo 1 + listas (levou `c781eb3`) | `46407491337` success | `46407491379` **failure**: 6× «assente=nao» no tecto de 45 s (o follow-up 3 a morder) | `46407491197` success |
| `b0447dc` passo 2 (erratas da volta 3) | `46410251913` success | `46410251628` **failure**: a mesma causa (6×) | `46410251705` success |
| `c92d943` passo 3 (provas) | `46410639881` success | `46410640040` **failure**: a mesma causa (5×) | `46410639986` success |
| **`bf25e57`** passo 4 + listas (levou `ecb5ece`, o código final) | **`46411952978` success** | **`46411952984` success**: web-chromium 31 min 35 s, «falhas do Mestre: []», 29 medidas todas `assente=sim` (a maior espera 78,1 s), pinça 14 medidas a meio com `fora` 0, descolados só nos 3 da cedência | **`46411953164` success** |

O relatório do CI verde está em `ci/ci-bf25e57/`. O commit que traz este ficheiro só acrescenta documentos e não se
pode citar a si próprio; o CI dele vai no relatório da corrida.

## Exports guardados (nenhum apagado)

`<casa>/fable-mapa/build-ecra-mestre-fu1v4-final/web` (`f61a754a…`, o das provas e das fotos),
`-fu1v4-mutado-c1/web` (`66a0f3cf…`) e `build-fu1v4-reconfere-d6eb512/web` (`92454e02…`, a reconferência do vídeo
da volta 3). Os anteriores estão todos lá.

## Para a conferência

1. **Só emulação** (Chromium com o celular emulado). O ensaio no celular real continua por fazer (follow-up 7 da
   sentença). A ver lá: o nome que desce no retrato com o cartão aberto (a cedência).
2. **A cedência é uma escolha de desenho que o Mestre pode recusar.** Se ele preferir o nome cortado ou escondido
   (com o indicador) a um nome deslocado, é outra ordem.
3. A mesa de prova desta volta (`servir-mesa.mjs`, porta 8597) foi parada no fim. As das voltas anteriores (8591 e
   8593) continuam vivas no PC; não lhes toquei.
4. `provas/ordem-ecra-mestre-fu1-volta3/ci/` é da volta 3 e continua por seguir no git. Não lhe toquei.
