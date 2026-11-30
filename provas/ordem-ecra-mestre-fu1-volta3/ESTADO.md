# ESTADO — ECRÃ DO MESTRE: FU-1 VOLTA 3 (ORDEM-FU1-VOLTA3, sentença da volta 2: NÃO APROVADO 910)

Executor: conta 1 (Opus 5.5), PC do cunhado, linha `fable/integracao-50`. Início: 30/11/2026, 02:38. Uma só sessão
neste clone (o único `corrida-fu1v3.log` é o desta sessão). Ponto de partida: `49bd5df` (a ORDEM PAISAGEM já tinha
mudado a ordem do `_process` da arena como cura do intermitente, provada só por contagem: 8 de 8).

## Parte A — F5: o intermitente dos 2,78–2,79 px

### 1. Reproduzido, sem a cura da paisagem (`parte-a/sem-a-cura-da-paisagem/`)

A sonda `rascunhos/cliente/testes/sonda_intermitente_zoom3.gd` corre o teste do ecrã TAL QUAL e, por cima, regista
a geometria quadro a quadro, sem tocar no jogo: um nó filho da arena com a mesma prioridade de `_process` guarda a
câmara com que os nomes foram arrumados; no início de cada quadro (o momento em que o teste mede) a sonda compara-a
com a câmara que desenha e mede o ecrã (`fora`). Com a cura da paisagem tirada (`m9-sem-a-cura.diff`, a arena volta a
arrumar ANTES da câmara), **12 corridas: 11 a 657/657 e a corrida 11 a 655/657 — «abas escondidas, fixa nas
figuras, zoom 3,0»: 2,78 px CSS fora, nome 3D «Aliada Teste»** (`corrida-11.log`). É o mesmo fenómeno da m8 da volta 2
(2,79, a mesma célula, o mesmo nome). Os últimos 40 quadros antes da medida (`RASTO`, `corrida-11.log`):

| quadro | `h_offset` arranjo → desenho | desfasamento da âncora (px CSS) | `fora` medido | nomes à vista |
|---|---|---|---|---|
| 1443 | 1,871605 → 1,924886 | 1,7267 | 0,9766 (Aliada) | 3/4 |
| **1444** | 1,924886 → 2,033968 | **3,5351** | **2,7851 (Aliada)** | 3/4 |
| 1445 | 2,033968 → 2,072601 | 1,2351 | 0,4850 (Orc) | 3/4 |
| 1446 | 2,072601 → 1,621294 | 14,4281 | 0,0000 | **2/4** |
| 1447 | 1,621294 → 1,523130 | 3,1812 | 0,0000 | 3/4 |
| 1448 | 1,523130 → 1,871605 | 11,2931 | 10,5430 (Aliada) | 3/4 |
| 1449 = 1443 … | (repete-se a cada 6 quadros até à medida) | | | |

Contraprova no mesmo quadro: os nomes arrumados outra vez com a câmara da medida dão **fora 0,0000**.
Nas 11 corridas que passam, nos 40 quadros antes de cada medida de zoom 3, a câmara do arranjo é **igual** à do desenho
(desfasamento 0,0000 em todos) e o Lobo fica dentro da câmara (4/4); na que falha, o Lobo está fora (3/4, indicador
aceso) — era também o caso da única falha da paisagem (`ordem-ecra-mestre-paisagem/intermitente/antes/corrida-1.log`,
0,98 px, 3 de 4).

### 2. A causa raiz

Duas coisas juntas, medidas acima:

1. **O enquadramento das figuras (`mestre.gd`, `_enquadrar_figuras_retrato`) não tinha um ponto fixo em todo o lado.**
   Centrava o conjunto «figuras + nomes» pelas caixas dos nomes **como estavam arrumadas** (empurradas para dentro da
   borda, ou sumidas quando um nome não cabe ou a figura sai da câmara). A câmara anda metade da falta por quadro; no
   zoom 3,0 isso tira um nome da conta (o do Orc, 3/4 → 2/4), a caixa dele some, o centro do conjunto salta e a câmara
   volta para trás: um **ciclo** de 6 quadros (3 com a cura da paisagem), que nunca pára.
2. **Atraso de um quadro** (já curado na paisagem): a arena arrumava os nomes antes de a câmara aplicar o desvio desse
   quadro, por isso, com a câmara a andar, o desenho usava nomes arrumados para a câmara anterior: `fora` =
   desfasamento − a folga do nome (3,54 − 0,75 = 2,79).

Porque é intermitente: o teste salta a câmara para o alvo (`_assentar`) e o ciclo só começa a partir de certos
desvios, que dependem dos quadros de antes (a câmara suaviza pelo `delta`, o relógio). A sonda determinista
`sonda_zoom3_varrer.gd` tira o relógio da conta: parte de 52 desvios fixos (o do teste ± uma grelha) e deixa a câmara
andar 90 quadros sozinha. **No código de partida (com a cura da paisagem): 44 pararam e 8 não pararam** — ciclo de
3 quadros, 1↔2 nomes com a figura fora da câmara, `fora` 0 só porque a cura arruma depois da câmara
(`parte-a/varrer/antes-da-correccao-com-a-cura-da-paisagem.log`). Ou seja: a cura da paisagem tirava o sintoma do
teste, mas o ecrã continuava a tremer e um nome a piscar, e no navegador nunca ficaria «assente».

### 3. A correcção (a causa, não a tolerância)

`nomes_sem_sobrepor.gd`: `caixa_natural(l, cam)` — a caixa do nome por cima da figura, à altura arrumada, **sem** o
empurrão para dentro e quer se veja quer não. `mestre.gd`: o enquadramento conta os nomes por ela (não muda o arranjo
dos nomes, só para onde a câmara olha). A ordem do `_process` da paisagem fica (é correcta: arranjo e desenho com a
mesma câmara). O critério continua **0,0 exactos**; nenhuma tolerância nem arredondamento novo.

Depois: **52 de 52 partidas param**, todas no mesmo sítio (desvio −0,3041…−0,3043 / 0,0515…0,0520, dentro da zona morta
de 0,5 px que já existia), `fora` 0,0000 (`parte-a/varrer/depois-da-correccao.log`).

**Guarda nova no teste** (`ecra_mestre_retrato.gd`, `_camara_para`): em cada um dos 4 enquadramentos de zoom 3 (retrato
e paisagem, abas visíveis e escondidas), a câmara parte de 12 desvios (o do teste ± uma grelha com os que davam ciclo),
anda 60 quadros sozinha e tem de estar parada nos últimos 10, com `fora` 0,00 e as contas dos nomes a fechar. 8
verificações novas: **665/665**. Mutação **m10** (o enquadramento volta à caixa arrumada,
`parte-a/mutacoes/m10-enquadrar-pela-caixa-arrumada.diff`): **664/665**, «não pararam: (0.0, 0.3), (−0.3, 0.25),
(−0.3, 0.3)…» — chumba sempre, não às vezes.

### 4. A cura provada (código final `d6eb512`, listas `2252356`)

- `parte-a/rondas/`: **10 rondas**, cada uma com o teste completo limpo (**733/733 nas 10**) e com a m8 da volta 2
  (**731/733 nas 10**, as 2 falhas só do R1; 0 falhas de `fora` nas 20 corridas). `rondas.txt` é o resumo, e os
  logs estão todos lá.
- `parte-a/varrer/codigo-final.log`: 52 de 52 partidas param. `mutacoes-no-codigo-final/m9-final-*`: sem a cura da
  paisagem, mas com a correcção nova, 52 de 52 param e o teste dá 733/733.
- Um erro meu: `e6b8079` levou a m8 por engano (um ciclo de rondas parado a meio continuou vivo). Corrigido em
  `d6eb512`; ver o ESTADO-FINAL. As rondas acima são todas posteriores e conferem o `mestre.gd` contra o commit antes
  de cada ronda limpa.

Parte B, provas, vídeo, suites e CI: `ESTADO-FINAL-FU1-VOLTA3.md`.
