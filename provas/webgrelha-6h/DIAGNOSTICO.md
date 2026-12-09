# Web-grelha cancelada às 6 h — diagnóstico medido (09/12/2026)

Resto da conferência dos Aparelhos (805). Workflow «Aparelhos (F2)» (`.github/workflows/f2-aparelhos.yml`), job
`web-grelha`. Tudo lido pela API (`gh api …/actions/runs/<id>/jobs` e `…/jobs/<id>/logs`) e pelos artefactos
`prova-web-grelha`.

## 1. O desfecho e a duração de cada `web-grelha` (os últimos 59 runs do workflow, até à ponta `2b0f7fb`)

- **28 success**, de **2 h 47 a 5 h 59** (mediana 4 h 25).
- **8 cancelled no tecto** (360 min = o `timeout-minutes: 360`, que é também o máximo de um job): 48015690530,
  48022339273, 48110455957, 48134469383, 48134697061, 48198880017, 48202819044 (`3a6f75a`), 48203566341 (`8ecf951`).
  Os runs da entrega dos Aparelhos Follow-ups são estes dois últimos (os IDs 48202819038/48203566342 da ordem são os
  dos «Testes dos rascunhos» dos mesmos commits). O run inteiro fica `cancelled` com todos os outros jobs verdes.
- 11 cancelled à mão (22 a 41 min, os runs de diagnóstico do ramo `diag/aparelhos-webchromium`): não contam.
- 12 em curso quando se leu (14:40Z).

| run | commit | desfecho do `web-grelha` | duração |
| --- | --- | --- | --- |
| 48322541487 | `2b0f7fb` | em curso às 14:40Z (início 14:22Z) | — |
| 48321259339 | `7ec6439` | em curso às 14:40Z (início 14:15Z) | — |
| 48318705414 | `3055bc7` | em curso às 14:40Z (início 14:03Z) | — |
| 48317349616 | `14abbf7` | em curso às 14:40Z (início 13:55Z) | — |
| 48311801581 | `b6cc5a5` | em curso às 14:40Z (início 13:25Z) | — |
| 48310597333 | `44b2552` | em curso às 14:40Z (início 13:18Z) | — |
| 48309747725 | `4abb95a` | em curso às 14:40Z (início 13:15Z) | — |
| 48309264709 | `a5dd30a` | em curso às 14:40Z (início 13:12Z) | — |
| 48307123971 | `483ac1a` | em curso às 14:40Z (início 12:59Z) | — |
| 48303856017 | `78a692b` | em curso às 14:40Z (início 12:41Z) | — |
| 48283577720 | `5b052bd` | em curso às 14:40Z (início 10:43Z) | — |
| 48281189341 | `99fe93b` | em curso às 14:40Z (início 10:29Z) | — |
| 48213962643 | `667d002` | success | 5 h 51 |
| 48211361613 | `09bd2f2` | success | 3 h 23 |
| 48210767956 | `f684b02` | success | 2 h 50 |
| 48203566341 | `8ecf951` | cancelled (tecto) | 6 h 00 |
| 48202819044 | `3a6f75a` | cancelled (tecto) | 6 h 00 |
| 48198880017 | `745ac39` | cancelled (tecto) | 6 h 00 |
| 48196462467 | `819e20a` | cancelled (à mão) | 0 h 28 |
| 48196458103 | `819e20a` | cancelled (à mão) | 0 h 35 |
| 48196453717 | `819e20a` | cancelled (à mão) | 0 h 41 |
| 48196449570 | `819e20a` | cancelled (à mão) | 0 h 39 |
| 48196445434 | `819e20a` | cancelled (à mão) | 0 h 40 |
| 48196441305 | `819e20a` | cancelled (à mão) | 0 h 40 |
| 48196436803 | `819e20a` | cancelled (à mão) | 0 h 40 |
| 48196431906 | `819e20a` | cancelled (à mão) | 0 h 22 |
| 48186419089 | `819e20a` | cancelled (à mão) | 0 h 36 |
| 48186414190 | `819e20a` | cancelled (à mão) | 0 h 35 |
| 48186345909 | `819e20a` | cancelled (à mão) | 0 h 36 |
| 48152815124 | `e07083e` | success | 3 h 21 |
| 48152671392 | `6f4b0fd` | success | 2 h 47 |
| 48152484331 | `03ed1d1` | success | 5 h 51 |
| 48152471877 | `9b97cf8` | success | 2 h 52 |
| 48152051431 | `6b340e7` | success | 5 h 47 |
| 48144337548 | `414cceb` | success | 3 h 22 |
| 48139795338 | `919e6bc` | success | 4 h 58 |
| 48139667318 | `40b246e` | success | 4 h 25 |
| 48136552920 | `229b960` | success | 4 h 59 |
| 48136038419 | `3323a4c` | success | 3 h 24 |
| 48134697061 | `97d344e` | cancelled (tecto) | 6 h 00 |
| 48134469383 | `655bc4d` | cancelled (tecto) | 6 h 00 |
| 48126042927 | `1f0f878` | success | 4 h 31 |
| 48121701063 | `3cc135e` | success | 5 h 51 |
| 48121593772 | `ea2303e` | success | 4 h 28 |
| 48121183221 | `d79e411` | success | 2 h 56 |
| 48121131244 | `076c30c` | success | 4 h 30 |
| 48120847483 | `a76a97b` | success | 4 h 26 |
| 48120524873 | `8e3a865` | success | 3 h 23 |
| 48110455957 | `b0e68ab` | cancelled (tecto) | 6 h 00 |
| 48097734458 | `c0c75e6` | success | 2 h 56 |
| 48091954792 | `d2e7091` | success | 4 h 35 |
| 48090703732 | `abde032` | success | 4 h 30 |
| 48029542848 | `7a69fc9` | success | 5 h 59 |
| 48025817990 | `ad649a4` | success | 3 h 22 |
| 48023305432 | `731d85f` | success | 3 h 21 |
| 48023267068 | `b8b29b0` | success | 3 h 00 |
| 48022339273 | `b13b841` | cancelled (tecto) | 6 h 00 |
| 48020451996 | `fd1949f` | success | 3 h 25 |
| 48015690530 | `d3ba88f` | cancelled (tecto) | 6 h 00 |

## 2. Onde vai o tempo

A grelha **não** é hora × resolução × mapa: é **geometria × entrada × variação** = 2 (retrato 360×640, paisagem
640×360) × 2 (abas visíveis, abas escondidas) × 33 variações (a entrada sem gesto; arrastos de 5/15/30 px nos 4
sentidos; 12 diagonais; 2 pinças; 2 manípulos; 4 arrasto + «+/−») = **132 medidas**. Cada uma parte da câmara de
entrada: tocar «Entrar», esperar a medida da câmara livre, fazer o gesto (cada evento de toque espera um quadro), esperar
uma linha nova (até 8 s) e o **ecrã assente** (10 quadros sem a câmara mexer), tocar «Voltar» e esperar a câmara do jogo.
Antes da grelha, o job faz o caminho todo do `web-chromium` (a entrada, o Mestre pelo PIN, as baterias de retrato e de
paisagem) e, depois dela, a fase dos cartões — e o veredicto dessa parte é ignorado (`|| true`).

Medido nos logs (o relógio `[t s]` da própria prova) e no `esperouMs` dos artefactos:

| run (runner) | total da prova | por variação (mediana) | espera pelo assente (média por variação: R-vis / R-esc / P-vis / P-esc) | antes da 1.ª variação |
| --- | --- | --- | --- | --- |
| 48210767956 (rápido) | 2 h 50 (10 178 s) | 67,6 s | 23 / 28 / 10 / 16 s | ~8 min |
| 48121183221 (rápido) | 2 h 55 (10 530 s) | 63,9 s | — | ~8 min |
| 48213962643 (lento) | 5 h 50 (21 002 s) | 137,4 s | 46 / 57 / 23 / 30 s | ~15 min |
| 48203566341 (lento, cancelado) | > 5 h 56 (cortado aos 21 387 s, na fase dos cartões, já com as 132 medidas) | 139,3 s | — | ~16 min |

- As 132 variações são **~89–90 %** do tempo da prova (≈ 9 050 de 10 178 s no rápido; ≈ 18 820 de 21 002 s no lento; da 1.ª à última variação, tirada a bateria de paisagem que fica pelo meio).
- Nenhuma espera bateu no tecto de 120 s do assente (0 de 132 nos dois artefactos). Não há uma espera presa: tudo escala
  com o **tempo de quadro do SwiftShader**, que varia ~2× de runner para runner (retrato com as abas escondidas é o bloco
  mais pesado: 93 s por variação no rápido, 201 s no lento).
- 132 × 140 s ≈ 5 h 08 só de grelha num runner lento; com o resto, passa das 6 h.

Conclusão: com 132 medidas em série num só runner, o job não cabe com folga em 6 h, e muito menos em 3 h, no pior
runner. A medida em si não tem trabalho repetido que se possa tirar sem mudar o que se mede (cada variação parte da
mesma entrada por desenho). O que é duplicado é o resto: a bateria de paisagem e a fase dos cartões, que o
`web-chromium` já guarda e cujo veredicto a grelha ignora.

## 3. A correcção (sem mudar o critério)

- `prova-web.mjs --grelha-parte=<retrato|paisagem>:<visiveis|escondidas>:<de>-<ate>`: corre só essas variações, pelo
  mesmo caminho até à grelha; salta a bateria de paisagem (nas partes de retrato) e a fase dos cartões. `--grelha`
  (a grelha inteira, no PC) fica como estava.
- No CI, **8 partes paralelas** (`web-grelha-parte`, matriz 2 × 2 × {0-16, 17-32}) e o job `web-grelha` junta-as
  (`grelha-juntar.mjs`) e corre **o mesmo passo de sempre**, sem mudar uma linha («A grelha ficou medida toda»: as 33
  variações em cada geometria e entrada, cada uma com medida e sem erro). A junção é mais estrita, não menos: chumba se
  uma variação faltar ou vier em duas partes.
- Equivalência conferida no PC: o artefacto do run 48210767956 cortado em 8 partes e junto outra vez dá, no passo do
  critério, uma saída **byte a byte igual** à do relatório inteiro; sem uma das partes, chumba com «17 de 33 variações
  medidas»; com uma parte em dobro, a junção chumba.
- Estimativa por parte, a partir dos logs acima: **25 a 36 min** num runner rápido e **50 a 75 min** no mais lento
  visto (retrato com as abas escondidas, 0-16, é a pior parte).

## 4. Tectos (adenda B) e conclusão do run (adenda C)

- Parte: `timeout -k 30s 100m` no passo (≈ 1,33 × os 75 min da pior parte medida); ao passar, sai com o código 124
  e o passo chumba com `failure`. Job: `timeout-minutes: 110` só como rede (o passo acaba primeiro). Junção: 10 min.
- `continue-on-error: true` em `web-grelha-parte` e `web-grelha` (com `fail-fast: false` e `if: !cancelled()`): o
  desfecho da grelha fica nos próprios jobs, no log e no artefacto `prova-web-grelha` (o relatório junto), e não decide
  a conclusão do run «Aparelhos (F2)». Um workflow à parte com `workflow_run` não serve aqui: o `workflow_run` só corre
  o ficheiro do ramo por omissão (`main`), que esta ordem não toca.
