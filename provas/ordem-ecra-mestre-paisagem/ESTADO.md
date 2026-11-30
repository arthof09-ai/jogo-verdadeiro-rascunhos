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

**Suites no PC** (`suites/`, código do passo 1): ecra_mestre_retrato **564/564**, rodar_testes 333/333, pecas_mestre
337/337, abrir_mestre 67/67, medir_mestre «0 falha(s), 0 sem medida», aparelhos_f2 46/46, hud_acoes 70/70,
caixa_jogadora 70/70, caixa_janela 123/123, camera_segue 22/22, canário 10/10, abrir_scripts 116 scripts 0 falhas,
medir_painel_config «0 falha(s)», abrir_clareira 22/22, servidor **459/459**. (`e2e_mestre` precisa do servidor a
correr: corre no CI, no passo ponta a ponta.)

## Passo 2 — a guarda do CI nas duas geometrias (a seguir)

## Passo 3 — re-prova no navegador (a seguir)
