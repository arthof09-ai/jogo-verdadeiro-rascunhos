# ESTADO-FINAL — ECRÃ DO MESTRE: FU-1 VOLTA 3 (ORDEM-FU1-VOLTA3)

Executor: conta 1 (Opus 5.5), PC do cunhado, linha `fable/integracao-50`. 30/11/2026, início 02:38. Uma só sessão
neste clone. Sede: `provas/ordem-ecra-mestre-fu1-volta3/`. Pormenor da Parte A: `ESTADO.md`.
Responde à sentença da volta 2 (NÃO APROVADO 910/1000) e a esta ordem. **Nenhuma mecânica mudou:** zero toques em
`rede.gd`, `validar_entrada.gd` e no servidor de jogo (`nucleo/`, `adaptadores/`). Mudaram o ecrã do Mestre
(`mestre.gd`, `arena_mestre.gd`, `nomes_sem_sobrepor.gd`), o teste dele, duas sondas novas, a prova web
(`aparelhos/prova-web.mjs`) e o passo do CI que a lê (`f2-aparelhos.yml`).

**Código final: `d6eb512`** (listas em `2252356`). Export final: `build-ecra-mestre-fu1v3-final/web`, `index.pck`
SHA-256 `92454e02e4c7d1fce60ffd0749de17efa91d8e4a675d7850269cd8041d171c21`.

## Um erro meu nesta volta, e o que fiz com ele

Para mexer no código parei, a meio, as rondas da Parte A (o ciclo que aplica a m8 e a repõe). A ferramenta parou o
shell de fora, mas o ciclo continuou vivo e continuou a mutar o `mestre.gd`. Por isso o commit `e6b8079` levou a m8
(`pass` no lugar do `MOUSE_FILTER_PASS` do R1). O CI apanhou-o: «Testes dos rascunhos» de `4f78345` **failure**,
731/733, só as duas verificações R1. **ERRATA (FU-1 volta 4, 30/11/2026, D-relato):** o relato estava incompleto. No
`4f78345` falharam **dois** workflows, não um: «Testes dos rascunhos» `46367396429` (o job `cliente`, as duas R1, 731/733)
**e** «Aparelhos (F2)» `46367396558` (o job `web-chromium`: com a m8 a lista do «Escolher outra» não rola, e a guarda
parou nos cartões em retrato, «a consola não deu o centro de «VoltarEscolha»»). Antes, no `989436e` (as listas de
`ce64522`), falhou também o «Aparelhos (F2)» `46365980101`: a guarda parou nos cartões em retrato («nem «VoltarEscolha»
nem «TituloEscolha» (por onde se arrasta) à vista»). Isso era a ferramenta e não o jogo, e foi corrigido no `e6b8079`,
onde a guarda passou a rolar a lista pela parte dela que está à vista. Todos os runs dos commits desta volta, com as
linhas FALHA de cada job em falha: `../ordem-ecra-mestre-fu1-volta4/ci/volta3-runs-em-falha.txt`. Matei os dois ciclos, repus a linha em `d6eb512` e conferi que o `mestre.gd` só
difere de `49bd5df` no que escrevi. O export do código corrigido deu o **mesmo** `index.pck` byte a byte
(`92454e02…`): o export, as fotos, o vídeo e a prova web em SwiftShader eram já do código certo, só o commit estava
errado. As rondas foram todas repetidas em `2252356`. O `rondas.sh` passou a usar uma cópia única por processo, a
repor o ficheiro se for parado e a conferir, antes de cada ronda limpa, que o `mestre.gd` é o do commit.

## Parte A — F5: o intermitente dos 2,78–2,79 px

| Pedido | Feito | Prova |
|---|---|---|
| 1. Reproduzir, medir o quadro, os px e o que muda | **Reproduzido:** com a cura da paisagem tirada (m9), 12 corridas → a 11.ª dá **2,78 px CSS fora** («Aliada Teste», abas escondidas, zoom 3,0). A sonda regista os 40 quadros antes da medida: o `h_offset` da câmara anda num **ciclo de 6 quadros** (1,52 → 1,87 → 1,92 → 2,03 → 2,07 → 1,62 → 1,52); no quadro da medida a câmara do arranjo dos nomes ≠ a do desenho, desfasamento **3,5351 px CSS** na âncora do nome, `fora` **2,7851** = 3,54 − a folga do nome (0,75). Contraprova no mesmo quadro: arrumados com a câmara da medida, **0,0000**. O que muda entre a que passa e a que falha: nas 11 que passam a câmara está **parada** nos 40 quadros (desfasamento 0,0000) e o Lobo dentro da câmara (4/4); na que falha, a câmara nunca pára e o Lobo está fora (3/4). | `ESTADO.md` §1; `parte-a/sem-a-cura-da-paisagem/corrida-1…12.log`, `m9-sem-a-cura.diff` |
| 1. A causa raiz | O enquadramento das figuras (`mestre.gd`) centrava o conjunto pelas caixas dos nomes **arrumadas** (empurradas para dentro, sumidas se não cabem). A câmara anda, um nome sai da conta, o centro salta, a câmara volta: um ciclo sem ponto fixo. Com o atraso de um quadro (a arena arrumava antes da câmara), o ciclo dava `fora` > 0. **É intermitente** porque o ciclo só começa a partir de certos desvios, que dependem dos quadros de antes (a câmara suaviza pelo relógio). A sonda determinista (`sonda_zoom3_varrer.gd`, 52 desvios de partida fixos, 90 quadros sem saltos) mostra-o **no código de partida, com a cura da paisagem: 8 de 52 partidas não param** (ciclo de 3 quadros, 1↔2 nomes a sair da câmara). A cura da paisagem só tirava o sintoma do teste: o ecrã tremia e um nome piscava. | `parte-a/varrer/antes-da-correccao-com-a-cura-da-paisagem.log` |
| 2. Corrigir a causa, não a tolerância | `NomesSemSobrepor.caixa_natural`: o enquadramento conta cada nome no sítio natural (sem o empurrão, visível ou não). O arranjo dos nomes não muda. A ordem do `_process` da paisagem fica. Critério **0,0 exactos**, sem tolerância nem arredondamento novo. Depois: **52 de 52 partidas param**, todas no mesmo sítio. **Guarda nova no teste** (`_camara_para`): nos 4 enquadramentos de zoom 3, a câmara parte de 12 desvios (incluindo os que davam ciclo) e tem de parar, com `fora` 0 e as contas a fechar. **m10** (voltar à caixa arrumada): **664/665**, chumba sempre. | `parte-a/varrer/depois-da-correccao.log`; `parte-a/mutacoes/m10-*` |
| 3. N corridas completas, com a m8 em cada uma | **10 rondas** no código final (`2252356`), cada uma com o teste completo limpo e com a m8: limpo **733/733 em 10 de 10**; m8 **731/733 em 10 de 10**, as 2 falhas só do R1 (os botões em STOP, em retrato e em paisagem), **0 falhas de `fora`** em 20 de 20 corridas. A suite cresceu de 293 (volta 2) para 657 (paisagem: a bateria corre nas duas geometrias) e agora 733 (+8 «a câmara pára», +62 «o indicador não cobre controlos», +4 «nomes por cima dos anéis», +2 «a lista do Escolher outra tapa»). | `parte-a/rondas/ronda-1…10-{limpo,m8}.log`, `rondas.txt` |
| 4. Artefactos em falta ou números corrigidos | Ver a errata abaixo. | |
| Contraprova no código final | A sonda de varrimento no código final: **52 de 52 param** (`parte-a/varrer/codigo-final.log`). Com a cura da paisagem **tirada** (m9) e a correcção nova: **52 de 52 param** e o teste completo dá **733/733**. Ou seja, a correcção nova chega sozinha. A ordem do `_process` fica como segunda defesa (o arranjo e o desenho usam a mesma câmara). | `mutacoes-no-codigo-final/m9-final-*` |

### Errata (F4): só números com artefacto

| A volta 2 dizia | O que há |
|---|---|
| «2,78–2,79 px … em **2 de 7** corridas» | **Retirado.** Não há log dos «2,78» da volta 2 nem das 7 corridas. Com artefacto: **2,79** (m8 da volta 2, `ordem-ecra-mestre-fu1-volta2/mutacoes/m8-…txt`), **0,98 em 1 de 6** (paisagem, `ordem-ecra-mestre-paisagem/intermitente/antes/`) e **2,78 em 1 de 12** (esta volta, `parte-a/sem-a-cura-da-paisagem/corrida-11.log`). E a medida determinista: **8 de 52** partidas em ciclo com a cura da paisagem, **0 de 52** agora. |
| «o texto mais comprido do indicador empurrava a Aliada 2,78 px para fora» (a explicação dos 2,78) | **Sem artefacto, e o mecanismo medido agora é outro** (o ciclo do enquadramento). Fica retirado como explicação. |
| `fora_css=19.72` (transitória do SwiftShader, volta 2) | **Sem artefacto** (procurei nas provas e nas pastas de trabalho do PC). Com artefacto, do mesmo fenómeno: **19,81** px no CI de `a3dac82` (`ordem-ecra-mestre-paisagem/f2-guarda/ci-a3dac82/prova-web.json`). O **19,71** «reproduzido no PC» da paisagem também não tem artefacto e fica retirado. |

**As mutações no código final** (`mutacoes-no-codigo-final/`, cada uma reposta e conferida contra o commit): m10
**732/733**, m11 **730/733**, m12 **729/733**, m13 **731/733**, m9 **733/733** (esta não devia chumbar: a correcção
nova chega sem ela). Os números das tabelas abaixo (`parte-a/`, `parte-b/`) são os das primeiras corridas de cada uma,
contra o código desse momento (665 e 731 verificações). **ERRATA (FU-1 volta 4, D-m13):** a m13 não entra nesse
parêntese. O log dela (`parte-b/mutacoes/m13-*`) dá **731 de 733**, porque correu já contra o código de 733
verificações.

## Parte B — os outros follow-ups

| | Feito | Prova |
|---|---|---|
| **F2** o indicador cobria o «+» | Se o sítio preferido do indicador toca num controlo do tabuleiro, procura o sítio livre mais perto (grelha de meia margem; só refaz quando o tabuleiro ou os controlos mudam). `medir_ecra` dá `aviso_sobre`, e a consola dá `aviso_sobre=`. O teste exige «nenhum» em todas as medidas; a guarda web e o CI também, em todos os estados. **m11** (sem procurar sítio): **728/731**. Apanha o «+» em retrato e **mais dois casos que ninguém tinha visto**: em paisagem, o indicador sobre o «Entrar na câmera livre» (zoom 3) e sobre o «1×/2×/4×» (câmara livre). | `prova-final/mestre-retrato/04f-…jpg`; `parte-b/mutacoes/m11-*` |
| **F3** anéis por cima das letras | Os nomes desenham-se com prioridade 10 (o contorno 9), acima de todas as camadas do tabuleiro (0–4: anéis, contacto, anel da vez, destaques, contornos, fogo, marcas). O teste confere a ordem de desenho contra todos os materiais da arena (sem cabeça não há imagem). **m12**: **727/731**. | `prova-final/mestre-retrato/08a-…jpg`, `04a`; `parte-b/mutacoes/m12-*` |
| **F5 (R5)** cartões e «Escolher outra» na guarda web; totais em todos os estados | Na prova web, pelo caminho de verdade da mesa (o servidor não mudou; só o motor falso desta prova dá falha crítica à face 1): o Mestre-bot põe o Lobo, a Arqueira-bot ataca-o com **dados físicos** → **cartão de dados**; o Mestre-bot confirma → **cartão de desgraça**; a prova rola a coluna como o dedo do Mestre e toca em **«Escolher outra»**; o celular volta ao retrato com a lista aberta; rola a lista e toca em «Voltar». **6 estados com cartão** (paisagem: Lobo posto, dados, desgraça, lista aberta; retrato: lista aberta, desgraça). Cada um com o critério todo. **Totais em todos os 26 estados** (10 + 10 + 6): à vista + escondidos + fora da câmara = total, no `criterio` da prova e no passo do CI (fail-closed). | `f2-guarda/final-*/prova-web.json`, fotos `web-13…17` |
| **F5 — achado** | A guarda nova encontrou um defeito: a lista do «Escolher outra» desenhava-se por cima das abas com o painel translúcido do tema (**texto sobre texto**, em retrato e em paisagem: `f2-guarda/achado-texto-sobre-texto/antes-*.jpg`). Agora tem fundo opaco, da cor da folha. O teste confere que tapa a coluna inteira. **m13**: **731/733**. Também: em paisagem o centro do «Escolher outra» (fora da parte à vista da coluna que rola) caía na barra das abas. O ecrã agora só dá o centro do que está à vista, e a prova rola antes de tocar. | `parte-b/mutacoes/m13-*`; `achado-texto-sobre-texto/1a-corrida-…txt` |
| **F6** a transitória como rasto | `transitoria` é agora a lista de **todas** as medidas impressas entre o toque e a medida assente que vale (tempo, `fora`, nomes, `assente`, cartão). Para o rasto ter amostras, o ecrã imprime a cada 0,25 s enquanto não assenta (assente, 1 s como antes). SwiftShader: 11 dos 26 estados com rasto, 33 amostras, até 5 por estado; o maior `fora` a meio de uma transição foi **64,72** px (paisagem, a entrar na câmara livre). A medida que vale tinha `assente=sim` e `fora` 0. | `f2-guarda/final-swiftshader/prova-web.json` |

## Provas no navegador (export final `92454e02…`)

**Guarda web** (`aparelhos/prova-web.mjs`, mesa de prova, 3 figuras + o Lobo na fase dos cartões):

| Modo | Resultado | Passo do CI copiado à letra (`f2-guarda/passo-ci-mestre.js`) |
|---|---|---|
| SwiftShader (como o CI) | **PROVA WEB OK**, falhas `[]`, 26 estados, todos `assente=sim`, `fora` 0, `aviso_sobre=nenhum` | **exit 0** — «falhas do Mestre: []», «cartões: 6 estados medidos» |
| `--gpu` | **PROVA WEB OK**, idem | **exit 0** |

**Fotos** (`prova-final/mestre-retrato/`, `mestre-paisagem/`, 14 cada, cada uma com a medida da consola no
`roteiro.json`). **Vídeo** `prova-final/ecra-mestre-retrato-fu1v3.mp4`: SHA-256
`f5a4f9a0dcd611621d6acb0236d14b8dc7f95ca01f3a58f730b9ea74a4923ee7`, h264 **720×1400**, **2265 quadros, 80,80 s**
(ffprobe), caixas `ftyp moov …`, **0 erros** ao descodificar (`ffprobe.txt`). 720×1280 do ecrã + uma faixa de 120 px
com as legendas da consola (`consola.srt`, 44). A letra da legenda foi reduzida para caber na faixa (na 1.ª montagem
saía para cima da imagem do jogo). `folha-video-retrato-fu1v3.jpg` é uma MONTAGEM de 10 miniaturas.

## Suites no PC (código final `2252356`, corridas depois das rondas, `suites/`)

ecra_mestre_retrato **733/733**, rodar_testes **333/333**, pecas_mestre **337/337**, abrir_mestre **67/67**, medir_mestre
**«0 falha(s), 0 sem medida»**, aparelhos_f2 **46/46**, hud_acoes 70/70, caixa_jogadora 70/70, caixa_janela 123/123,
camera_segue 22/22, canário 10/10, abrir_scripts **118 scripts, 0 falhas** (116 + as duas sondas novas),
medir_painel_config «0 falha(s)», abrir_clareira 22/22, servidor **459/459**. Todas com exit 0
(`suites/resumo-cliente.txt`).

## CI (`arthof09-ai/jogo-verdadeiro-rascunhos`, `fable/integracao-50`)

**ERRATA (FU-1 volta 4, 30/11/2026, D-ci):** esta secção ficou vazia, porque à hora do documento o CI de `e423d5c` não
tinha acabado. Os runs, lidos pela API (lista inteira em `../ordem-ecra-mestre-fu1-volta4/ci/volta3-runs-em-falha.txt`):

| Commit | Testes dos rascunhos | Aparelhos (F2) | Sonda de privacidade |
|---|---|---|---|
| `9b33ebe` (listas de `bb0c9dd`, Parte A) | `46363307258` success | `46363307297` success | `46363307344` success |
| `989436e` (listas de `ce64522`, Parte B) | `46365979875` success | `46365980101` **failure** (a guarda parou nos cartões em retrato) | `46365979876` success |
| `4f78345` (listas de `e6b8079`, com a m8) | `46367396429` **failure** (R1, 731/733) | `46367396558` **failure** (cartões em retrato) | `46367396540` success |
| `2252356` (listas de `d6eb512`, o código final) | `46368356493` success | `46368356365` success | `46368356475` success |
| `e423d5c` (provas) | `46371703225` success | `46371703223` success | `46371703374` success |

Os commits `bb0c9dd`, `ce64522`, `e6b8079` e `d6eb512` têm 0 runs próprios: foram no mesmo push que as listas a
seguir, e o CI corre na ponta do push. O código final `d6eb512` está coberto pelo `2252356`: a árvore só difere em
`MANIFESTO-SHA256.txt` e `retoma-i0004/depois.txt`.

## Ensaio no celular real

**Não feito nesta volta.** Continua por fazer (follow-up 7 da sentença), e é preciso o Mestre com o celular na mão.
O que esta volta muda para o ensaio: o intermitente era do jogo (o enquadramento em ciclo), não só do teste sem
cabeça. No celular, antes desta volta, podia ver-se a câmara a tremer e um nome a piscar no zoom 3 com as abas
escondidas. A conferir no ensaio: zoom 3,0 com as abas escondidas (a câmara pára?), o «+N nomes ocultos» na câmara
livre (não cobre o «+»), e um cartão de desgraça com o «Escolher outra» aberto (a lista tapa as abas).

## Exports guardados (nenhum apagado)

`<casa>/fable-mapa/build-ecra-mestre-fu1v3-final/web` (`92454e02…`, o das provas). Intermédios:
`-intermedio-1` (`618888c9…`, 1.ª prova dos cartões), `-intermedio-2` (`e1200b1f…`), `-intermedio-3` (`5c73d391…`),
`-intermedio-4` (`74350eb8…`), `-intermedio-5` (`046b3029…`) e `-intermedio-6-e6b8079` (= o final, `92454e02…`).
