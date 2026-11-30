# ESTADO — ECRÃ DO MESTRE: PAISAGEM ≥ 13 px (ORDEM-PAISAGEM, decisão do Mestre 28/11 19:45)

Executor: conta 1 (Opus 5.5), linha `fable/integracao-50`. Início: 29/11/2026, 21:40. A ordem FU-1 volta 2 fechou às
21:32 (`6344c00`); só uma sessão neste clone (`corrida-paisagem.log` é desta). **Nenhuma mecânica muda.**

## Passo 1 — o código e o teste sem cabeça (feito)

**Arranjo.** Na web, a letra e o toque passam a contar-se em px CSS **nas duas orientações** (`web_css`, novo). Antes
só valia em retrato (`retrato_web`): em paisagem (640×360 px CSS) o ecrã tinha o arranjo de fora da web e a menor
letra dava 7,3 px CSS. Só a geometria depende da orientação:

- **Retrato** (360×640): igual ao da FU-1 volta 2. A folha fica por baixo, a toda a largura, com a faixa da caixa da
  ordem no topo.
- **Paisagem** (640×360): a folha fica à direita, a toda a altura, com as colunas uma por cima da outra (como no
  retrato). Tem a largura das 6 abas (364 px CSS); encolhida, a da coluna 1 ou a da caixa (304). A caixa da ordem fica
  na **faixa no topo da folha**, como no retrato, e o tabuleiro fica só com o «Entrar na câmera livre» por cima.
  Com um cartão aberto, a coluna 1 pede 364–409 px CSS de altura num ecrã de 360. Por isso, **só em paisagem na web**,
  a coluna 1 fica dentro de uma lista que rola (`RolarColuna1`). As abas ficam sempre com a barra e 2 linhas à vista.
- **Fora da web** (Windows/Android/testes, dpr 0): não muda nada (o teste confere a letra, a folha à direita com as
  colunas lado a lado e os títulos de sempre; `medir_mestre` «0 falha(s), 0 sem medida»).

**Correcções que a paisagem trouxe à vista:**

1. A faixa da caixa reservada no retrato ficava reservada depois de rodar para paisagem: a folha ficava com 432 px
   CSS num ecrã de 360.
2. Câmara livre num tabuleiro estreito e baixo: o «1×/2×/4×» caía em cima do manípulo
   (`controlos_camara_livre.gd`). Agora vai para o primeiro sítio livre. No retrato o sítio de sempre já está livre,
   e fica.
3. Nomes descolados por omissão (2 de 4): num tabuleiro de 276 px CSS, as figuras e os nomes no sítio natural não
   cabiam, e os nomes das pontas eram empurrados para dentro. Com o **zoom por omissão** (e só com ele, em paisagem
   na web), a câmara afasta-se um pouco até caberem (`afastar_ecra`, máx. 2×; `camera_mesa.gd`). O zoom do Mestre
   não muda, e com outro zoom (pinça) a câmara não mexe. Primeiro tentei centrar o conjunto pelos nomes no sítio
   natural, mas isso desestabilizou o retrato com zoom 3 (Lobo 58 px fora) e desfiz a tentativa.

**Teste sem cabeça** (`ecra_mestre_retrato.gd`): a bateria do retrato passou a função (`_bateria`) e corre também em
paisagem, 1920×1080 com DPR 3 (= 640×360 px CSS). Cobre as 6 abas, os 3 cartões, o «Escolher outra», a caixa ligada,
os enquadramentos com as abas visíveis e escondidas, a câmara livre, as margens R10/R1, a fila do «Procurar», o menu
«Gráficos» e a folha encolhida. No fim, `_minimos_por_geometria` dá os mínimos de cada geometria e falha se qualquer
um cair, ou se o retrato ficar abaixo dos 14,0013 / 44,0043 que a FU-1 volta 2 mediu neste teste.

| Geometria | Medidas | Menor letra (px CSS) | Menor toque (px CSS) | fora máx | nomes sobre caixas |
|---|---|---|---|---|---|
| retrato 360×640 | 30 | **14,0013** (nome 3D «Lobo…», cartão «ia») | **44,0043** («Entrar») | 0,00 | 0 |
| paisagem 640×360 | 28 | **14,0000** (nome 3D «Heroína Teste») | **44,0000** («Entrar»: 132 u ÷ 3, exactos; a consola dá «44.00») | 0,00 | 0 |

Geometria em paisagem: folha `[276, 0, 364, 360]`, tabuleiro `[0, 0, 276, 360]`; encolhida, folha
`[336, 0, 304, 360]`, tabuleiro `[0, 0, 336, 360]`. Retrato: folha `[0, 230, 360, 410]` (360/360), igual a antes.

Nomes por omissão (câmara do jogo), fixture de 4 figuras: retrato **4/4 à vista, 4/4 colados** nos dois estados (como
antes); paisagem **4/4 à vista, 4/4 colados** nos dois estados. Em todos os enquadramentos das duas geometrias: 0 nomes
sobre caixas, fora 0,00, e indicador à vista se e só se houver um nome fora da vista.

**Suites no PC** (`suites/`, código do passo 1): ecra_mestre_retrato **564/564** (nessa altura), rodar_testes 333/333, pecas_mestre
337/337, abrir_mestre 67/67, medir_mestre «0 falha(s), 0 sem medida», aparelhos_f2 46/46, hud_acoes 70/70,
caixa_jogadora 70/70, caixa_janela 123/123, camera_segue 22/22, canário 10/10, abrir_scripts 116 scripts 0 falhas,
medir_painel_config «0 falha(s)», abrir_clareira 22/22, servidor **459/459**. (`e2e_mestre` precisa do servidor a
correr: corre no CI, no passo ponta a ponta.)

## Passo 2 — a guarda do CI nas duas geometrias (feito)

**Prova web** (`aparelhos/prova-web.mjs`): a bateria do Mestre passou a função (`bateria(geo, …)`) e corre duas vezes no
mesmo celular emulado. Primeiro em retrato (360×640, DPR 3, como antes). Depois o aparelho roda para paisagem
(`Emulation.setDeviceMetricsOverride` 640×360, `landscapePrimary`): o ecrã volta a arranjar-se e mede-se outra vez. Em
cada geometria mede a entrada e mais 10 estados (6 abas, abas escondidas, abas visíveis outra vez, câmara livre, de
volta). Cada estado tem de ter letra ≥ 13, toque ≥ 44, fora 0,0, 0 nomes sobre caixas, 0 glifos em falta, nenhum nome
fora da vista sem indicador e **0 textos debaixo da caixa da ordem** (novo, ver abaixo). Ao entrar e com as abas
escondidas: todos os nomes à vista e colados. A consola imprime «mestre: ecra retrato …» ou «mestre: ecra paisagem …».
**Passo do CI** (`f2-aparelhos.yml`): a mesma conferência para `m` (retrato) e para `m.paisagem`. Sem a paisagem no
relatório, chumba (fail-closed). A medida é a de glifos da FU-2.

**Achado da 1.ª corrida no navegador** (`f2-guarda/intermedio-web-09-caixa-tapa-nada-por-decidir.jpg`): em paisagem
com as abas visíveis, a caixa da ordem tapava o «Nada por decidir.», e a guarda passava. A causa: o texto da caixa vazia
(«A ordem forma-se à medida que as figuras agem.») só parte em 2 linhas um quadro depois de a largura mudar. Depois de
rodar, a faixa ficava com 106 px CSS e a caixa media 112 + margens. **Cura:** quando o tamanho mínimo da caixa muda, a
faixa volta a medir-se (`_ao_mudar_tamanho_caixa`). **Guarda nova:** `textos_sob_caixa` conta os textos da folha (os
glifos) debaixo da caixa compacta. Mede-se no teste, na consola, na prova web e no CI. O teste tem a sequência que o
apanhou: cena nova, retrato, caixa vazia, abas escondidas e mostradas, e depois rodar.

**Intermitente da FU-1 volta 2** *(errata da PAISAGEM VOLTA 2, 30/11: o título dizia «resolvido» com 8 corridas contra uma
base de 1 de 6, o que não chega; as corridas pós-cura no código final estão em `../ordem-ecra-mestre-paisagem-volta2/`)*: «abas escondidas, fixa nas
figuras, zoom 3,0» saía fora da borda. *(errata: o texto dizia «0,48–2,8 px CSS … em ~2 de 8 corridas (2 de 7 na volta
2). Aqui: 2 de 8». Com artefacto há só isto: **1 de 6** corridas, **0,98 px CSS** (`intermitente/antes/corrida-1.log`,
655/657; as corridas 2 a 6 dão 657/657). O «0,48», o «2 de 8» e o «2 de 7» não têm log.)* A causa: a arena (pai) arrumava os nomes ANTES de a câmara (filha) se mexer no mesmo quadro, por isso cada quadro
desenhava os nomes arrumados para a câmara do quadro anterior. **Cura:** `arena_mestre.gd`, `process_priority` da arena
= o da câmara + 1. Os nomes arrumam-se depois de a câmara se mexer. Depois: **8 de 8 corridas 657/657**, fora 0,00 nos
4 enquadramentos de zoom 3 em todas (`intermitente/depois/`). Não muda nenhuma mecânica (só a ordem do `_process`).

**Teste sem cabeça final:** **657/657** (retrato 31 medidas, paisagem **31** — *errata da volta 2: dizia 32; o log
`suites/ecra_mestre_retrato.log` tem 31 linhas «MEDIDA paisagem …» do critério e uma 32.ª que é só a contagem dos nomes
com um cartão aberto, não uma medida do critério*). Mínimos: retrato **14,0013 / 44,0043**
(iguais aos da FU-1 volta 2), paisagem **14,0000 / 44,0000**, fora 0,00, 0 nomes sobre caixas, 0 textos sob a caixa.

**No navegador** (export final `build-ecra-mestre-paisagem-final/web`, `index.pck` SHA-256
`89c4175b5b3f0172bdd0d91c9e96d1eab6d1a81b8b9351c9f635d353e4064f75` — o do fim do passo 3, que só acrescenta à medida o
`assente=`; mesa de prova com 3 figuras, `--gpu`):
**PROVA WEB OK**. Retrato: entrada 14,00 / 44,00, folha `[0, 230, 360, 410]`, 3/3 à vista e colados. Paisagem: entrada
**13,99 / 44,00** (a consola arredonda para baixo; *errata da volta 2: o «13,9966» que aqui estava não tem fonte — o
teste sem cabeça mede 14,0000 nos nomes 3D em paisagem e o navegador só dá 2 casas; fica retirado*), folha
`[276, 0, 364, 360]`, 3/3 à vista e colados. Nos 20 estados: fora 0, 0 nomes sobre caixas, 0 textos sob a caixa. O
passo do CI copiado à letra (`f2-guarda/passo-ci-mestre.js`) dá **exit 0** (`passo-ci-mestre-final.txt`). Fotos:
`f2-guarda/final-web-04…12`.

**As guardas disparam:**

| Mutação | Onde | Resultado |
|---|---|---|
| p1 a paisagem sem px CSS (como antes da ordem), export `b71860cf…` | navegador + passo do CI | **PROVA WEB FALHOU (1)**: a consola não dá «ecra paisagem» → passo do CI **exit 1** («paisagem: sem a medida no relatório») |
| p2 a letra de base da paisagem fora dos px CSS, export `ae6ab90b…` | navegador + passo do CI | **PROVA WEB FALHOU (11)**: «letra 7.33» → passo do CI **exit 1**; teste sem cabeça **623/657** (7,3333 px CSS) |
| p3 a caixa de volta ao tabuleiro em paisagem | teste | **655/657** |
| p4 a coluna 1 sem rolar | teste | **620/657** (a folha passa do ecrã, texto 46,67 px fora) |
| p5 a faixa sem voltar a medir-se | teste | **656/657** («TituloCartao × caixa») |
| p6 a câmara sem se afastar | teste | **655/657** (2 de 4 e 3 de 4 colados) |
| p7 o 1×/2×/4× sem procurar sítio | teste | **656/657** (manípulo × 1×/2×/4×) |
| p8 o toque da paisagem fora dos px CSS | teste | **621/657** (23,67 px CSS) |

Os diffs e registos estão em `mutacoes/` (p3–p8) e `f2-guarda/` (p1, p2). Cada mutação foi reposta (0 marcas
`MUTACAO` no código).

**Suites no PC** (código final do passo 2, `suites/`): ecra_mestre_retrato **657/657**, rodar_testes 333/333,
pecas_mestre 337/337, abrir_mestre 67/67, medir_mestre «0 falha(s), 0 sem medida», aparelhos_f2 46/46, hud_acoes 70/70,
caixa_jogadora 70/70, caixa_janela 123/123, camera_segue 22/22, canário 10/10, abrir_scripts 116 scripts 0 falhas,
medir_painel_config «0 falha(s)», abrir_clareira 22/22, servidor **459/459**.

**Exports** (ao lado dos anteriores, nenhum apagado): `build-ecra-mestre-paisagem-final/web` (`89c4175b…`, o final),
`-mutado-p1` (`b71860cf…`), `-mutado-p2` (`ae6ab90b…`), e dois intermédios que nenhuma prova final cita:
`-intermedio-a5ebeebb` (o da 1.ª corrida, com a caixa a tapar), `-intermedio-3b562f53` (antes da cura do intermitente),
`-intermedio-7e781f3f` (antes do `assente=`) e `-intermedio-907a696f` (o `assente=` só com a câmara: ver abaixo).

**Retoque da guarda web: medir no ecrã ASSENTE, que o próprio ecrã declara.** Os CI de `0a3e846`, `a3dac82` e
`7d90671` (Aparelhos) chumbaram no **retrato**, «abas escondidas»: 19,7–19,8 px fora, 2/3 nomes, um nome com a figura
fora da câmara sem indicador. *(Nota da volta 3, sobre a porta HTML: o chumbo do `0a3e846` (Aparelhos `46332018349`)
não foi só este. Teve também «na arena, a porta HTML saiu da frente (o toque é do jogo)». É **outra** verificação, não
a transitória do Mestre: a prova espera 4 s fixos depois do `ROOM_SNAPSHOT` (19,5 s) e a porta só se escondeu a 29,3 s.
Em **27** corridas dos Aparelhos deste ramo em que a verificação existe no log: **26 «ok» e 1 «FALHA»** (a do
`0a3e846`). Não voltou em `a3dac82` nem em `7d90671`. A espera de 4 s não foi mexida
(`../ordem-ecra-mestre-paisagem-volta2/ci/porta-html-serie.txt`, `…/ci/aparelhos-46332018349-0a3e846-porta.txt`;
ESTADO-FINAL, secção da porta).)* `4b28fa1` passou com o mesmo código. Pelo relatório do CI de `a3dac82`
(`f2-guarda/ci-a3dac82/prova-web.json`) é uma **transitória**: às 342,7 s a medida é má, e a seguinte, às 350,3 s, dá
3/3 e 0,00. No SwiftShader do CI um quadro pode levar segundos, por isso nenhuma espera por tempo chega (a da volta 2
eram 3,5 s fixos; uma regra «2,5 s sem medida nova» que tentei também não chegava). **Cura:** o ecrã declara quando
está assente. A linha da consola leva `assente=sim` quando, há 10 quadros, nada do que a medida dos nomes usa mexe: a
câmara (posição, rotação, `h_offset`/`v_offset`), o tamanho do tabuleiro e a posição, o desvio e a visibilidade de
cada nome. A 1.ª versão olhava só para a posição da câmara e marcava `sim` a meio do reenquadramento, porque esconder
as abas muda o tabuleiro e o `v_offset` sem mover a câmara (reproduzido no PC com SwiftShader: 19,71 px fora com
`assente=sim`); foi alargada. A prova espera pela medida do estado com `assente=sim` (mínimo 1,5 s, tecto 45 s) e
regista a espera (`esperouMs`) e o `assente` de cada estado. **O critério não ganhou tolerância nenhuma.** No PC **sem
`--gpu`** (SwiftShader, como o CI): **PROVA WEB OK**, passo do CI **exit 0**
(`f2-guarda/prova-web-pc-swiftshader-assente.json`). As esperas foram até 14,3 s (abas escondidas), e todos os estados
foram lidos com `assente=sim`. Com `--gpu`: PROVA WEB OK, ~1,5 s por estado.

## Passo 3 — re-prova no navegador (feito)

Export final (`89c4175b…`), mesa de prova (`ferramentas/servir-mesa.mjs --combate`, porta 8592, 3 figuras),
`ferramentas/roteiro-toque.mjs` com toque do CDP e `--gpu`. Agora lê «ecra retrato» ou «ecra paisagem», e cada foto tem
no `roteiro.json` a medida da consola que valia nela (campo `medida`; todas `assente=sim`). As fotos são JPG convertidos das capturas PNG.
Retrato 360×640 (`prova-final/mestre-retrato/`, repetida) e paisagem 640×360 (`prova-final/mestre-paisagem/`), os
mesmos passos (`passos-mestre-retrato.json` / `passos-mestre-paisagem.json`):

| Foto | Retrato: letra / toque · folha · nomes à vista / colados · indicador | Paisagem: letra / toque · folha · nomes à vista / colados · indicador |
|---|---|---|
| 04a abas visíveis, câmara do jogo | 14,01 / 44,00 · `[0,230,360,410]` · 3/3 / 3/3 · não | **13,99 / 44,00** · `[276,0,364,360]` · **3/3 / 3/3** · não |
| 08a abas escondidas (folha encolhida) | 14,00 / 44,00 · `[0,400,360,240]` · 3/3 / 3/3 · não | **14,00 / 44,00** · `[336,0,304,360]` · **3/3 / 3/3** · não |
| 08d abas escondidas, câmara livre | 14,00 / 44,00 · 2/3 / 1/3 · **sim** | 14,00 / 44,00 · 2/3 / 2/3 · **sim** |
| 04b abas visíveis outra vez | 14,00 / 44,00 · 3/3 / 3/3 · não | 13,99 / 44,00 · 3/3 / 3/3 · não |
| 04f abas visíveis, câmara livre | 14,43 / 44,00 · 0/3 / 0/3 · **sim** | 14,00 / 44,00 · 1/3 / 0/3 · **sim** |
| 05/06/07/07b/07c/09 Sala, Mesa, Agir, Ambiente, Registo, Figuras | 14,00 / 44,00 · 3/3 / 3/3 | 14,00 / 44,00 · 3/3 / 3/3 |

Em **todas** as fotos das duas geometrias: `fora_css=0.00`, `nomes_sobre_caixas=0` (o cruzamento nomes 3D × caixa da
FU-1 continua desfeito nas duas orientações), `textos_sob_caixa=0`, `glifos_em_falta=0`, e nenhum nome fora da vista
sem indicador. A prova web do passo 2 tem também as fotos da **rotação** retrato → paisagem no mesmo aparelho
(`f2-guarda/final-web-09…12`).

**Para a conferência (custo à vista):** em paisagem, com as abas à vista, a área da aba fica com cerca de 2 linhas: a
faixa da caixa da ordem (~127 px CSS) e a coluna 1 ficam com o resto dos 360 px. A aba Sala mostra o «Terminar batalha»
e rola para o resto (`05-aba-sala.jpg`). Com um cartão aberto, a coluna 1 rola por dentro. Esconder as abas devolve
largura ao tabuleiro (276 → 336 px CSS). Só emulação (Chromium): o ensaio no celular real fica para depois.

## Fecho (retoma de 30/11, 01:30)

O CI de `e55e656` (código final) ficou verde nos três: Testes `46339332479`, Aparelhos `46339332497`, Sonda
`46339332487`. As suites do PC voltaram a correr no código final (com o `assente=` do passo 3), todas verdes
(`suites/`). Resumo da ordem: `ESTADO-FINAL-PAISAGEM.md`.
