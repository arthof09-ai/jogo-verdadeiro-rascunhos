# ESTADO — ORDEM ECRÃ DO MESTRE: FU-1 + FU-2 (antes do ensaio) e fecho da sentença F1/F2

Executor: conta 1 (Opus 5.5), PC do cunhado, linha `fable/integracao-50`. Início: 28/11/2026 19:35 (1.ª corrida,
parou no limite de 5 h da conta aos ~12 min, árvore por guardar); retoma 22:34 a partir da árvore deixada.
Origem: sentença da conferência F1+F2 (APROVADO COM RESSALVAS 870). Sede: `provas/ordem-ecra-mestre-fu1-fu2/`;
casa: `correccao-entrada\ecra-mestre-fu1-fu2\` (espelho). Resumo: `ESTADO-FINAL-FU1FU2.md`.

## Minuto zero da retoma

- Uma só sessão desta ordem no clone (a da retoma, lançada 22:34).
- A 1.ª corrida deixou 7 ficheiros modificados (FU-1, FU-2, FU-8, FU-9 e FU-11 começados). O teste do retrato, nessa
  árvore, dava **114/150** — o desvio dos nomes não funcionava (passo A1). `nomes_sem_sobrepor.gd` tinha ficado com
  CRLF; reposto em LF.

| Passo | Estado | Commits |
|---|---|---|
| A1 FU-1 nomes 3D × caixas + cabeça da caixa | **FEITO** | `6e83bc1`, `5378568` |
| A2 FU-2 fila da aba Mesa + `fora` nos glifos | **FEITO** | `6e83bc1`, `5378568` |
| B3 FU-6 números e frases do ESTADO-FINAL F1/F2 | **FEITO** (errata à cabeça) | `7c51ace` |
| B4 FU-7 roteiros (campo `video`, legenda da folha) | **FEITO** | `7c51ace` |
| B5 FU-8 guarda com 2 casas e limiares exactos | **FEITO** | `6e83bc1` |
| B6 FU-9 menu «Gráficos», aviso, borda de baixo, folha encolhida no export | **FEITO** (+ achado do aviso corrigido) | `6e83bc1`, `ced5eb1` |
| B7 FU-11 arestas | **FEITO** | `6e83bc1`, `5378568` |
| Provas, export guardado, CI | **FEITO** — CI verde em `ff35be5` | listas `7671cb2`, `ff35be5` |

---

## A1 — FU-1: nomes 3D × caixas por cima do tabuleiro, e a cabeça da caixa

**Cura escolhida:** os nomes desviam-se das caixas **no ecrã** (nem caixa opaca, nem câmara reenquadrada): a caixa da
ordem tem 271×109 px CSS num tabuleiro de 360×230 — opaca, tapava as figuras; fora da zona das figuras não há sítio.

**Causa do 114/150 da árvore deixada:** o desvio contra as caixas mexia o nome na **altura do mundo** (`position.y`),
com a conta linear «px por metro para cima». Com a câmara inclinada isso não é linear: para «descer» 100 px no ecrã o
nome ia a −13,7 m (debaixo do chão) e no ecrã ficava quase onde estava, **por cima da caixa da ordem**; e, mais longe
da câmara, a letra mínima já não batia (5,5–8 px CSS no panorama e no zoom 2). Sonda: o «Lobo Teste 1» com
`position.y = −13,75` e a caixa no ecrã `[553, 752, 773×117]` u, dentro da caixa da ordem `[80, 349, 1445×580]` u.

**Correcção:**
- `cenas/comum/nomes_sem_sobrepor.gd`: com caixas (só o ecrã do Mestre em retrato na web as dá), o arranjo todo —
  afastar dos outros nomes, encostar para dentro dos lados, descer para baixo das caixas — faz-se no ecrã pelo
  `offset` do Label3D (px da letra, no plano virado para a câmara: linear no ecrã); a altura no mundo fica a de base.
  O que não cabe fora das caixas e dentro do tabuleiro esconde-se nesse quadro (mede-se outra vez a cada quadro).
  Sem caixas (arena da jogadora, paisagem, Windows, Android) o código de sempre.
- `cenas/mestre/mestre.gd`: dá à arena, a cada quadro, as caixas que estão à vista por cima do tabuleiro (a caixa da
  ordem, «Entrar na câmera livre», os controlos da câmara livre, o aviso, o bloco dos avisos) em px do SubViewport.
- A cabeça da caixa: «Ordem de turnos» e «Modo iniciativa» com intervalo de 0,6 letra (era 0: «turnosModo»); o texto
  do botão dentro do botão e tudo dentro da caixa.
- `controlos_camara_livre.gd`: o 1×/2×/4× tinha só a altura do texto (**18,75 px CSS**); agora 44 px reais. Num
  tabuleiro apertado (retrato: 360×230 px CSS) a dica inteira (2 linhas) já tocava no manípulo e no ▲ (anterior a esta
  ordem); aí a dica encurta-se para «Arraste na tela para olhar» e o 1×/2×/4× desce para a esquerda do ▼.

**Teste sem cabeça** (`testes/ecra_mestre_retrato.gd`, **153/153**): em 2 estados (abas visíveis / escondidas) × 7
enquadramentos (câmara do jogo, fixa zoom 1/2/3, 360° rodada, panorama, câmara livre) e em todas as situações do F1:
**0 nomes 3D sobre caixas**, letra mín. **14,0014** px CSS, toque mín. **44,0043** px CSS, `fora` **0,00**; nenhum
controlo da câmara livre por cima de outro; a cabeça com intervalo e tudo dentro da caixa. Nomes à vista: 2 de 4 com
as abas visíveis (o resto não cabe fora da caixa nesse tabuleiro e esconde-se), 3–4 de 4 com as abas escondidas.

**No navegador** (export final, 360×640 DPR 3, toque do CDP; `prova-final/mestre-retrato/`): 04a (abas visíveis,
câmara do jogo), 04b–04e (depois de mostrar as abas, arrastada, pinça a aproximar e a afastar), 04f (câmara livre),
08a (abas escondidas, câmara do jogo), 08b (pinça), 08c (arrastada). A consola do export, em cada aba e estado:
`nomes_sobre_caixas=0/2` (abas visíveis) e `0/3` (escondidas), `fora_css=0.00`.

## A2 — FU-2: a fila da aba Mesa e o `fora` nos glifos

- `aba_mesa.gd`: o «Procurar» ganha meia letra de folga de cada lado em retrato na web (o campo, que estica, encolhe).
- `mestre.gd`, `medir_ecra()`: o `fora` mede, além do rectângulo de cada controlo, o **fim do glifo** (texto numa
  linha, com a letra e o alinhamento do controlo), contra as **quatro bordas** do ecrã, o contentor que corta (a aba
  que rola: por baixo rola-se, não conta) e a **barra de rolar** à vista (desenhada por cima da borda direita); o fim
  do glifo tem de ficar a ≥ 2 px CSS da borda (o «r» da captura 06 da F1 acabava exactamente nela). Os nomes 3D
  contam pelo rectângulo do texto contra o tabuleiro. Em retrato na web, a folha ganha 4 px CSS por dentro de cada lado
  e as listas que rolam 6 px CSS à direita (onde a barra se desenha) — apanhado pela medida nova: o «Escolher outra»
  começava em x = 0 e o «limpo» do Ambiente acabava a 0,75 px CSS da borda.
- A consola imprime a medida também ao mudar de aba (`aba=…`) e o centro de cada aba (`mestre: abas_css …`); a prova
  web do CI toca na «Mesa» por aí e chumba com texto fora nela (`prova-web.mjs` + passo do `f2-aparelhos.yml`).

**«Procurar» no teste:** folga **7,50 / 7,50 px CSS**, acaba 7,6 px CSS antes da borda à vista. **No navegador:**
`prova-final/mestre-retrato/06-aba-mesa.jpg` e `f2-guarda/final-web-06-mestre-aba-mesa.jpg`.

## Os guardas disparam (mutações)

No teste sem cabeça (`mutacoes/mutacoes.sh`, registos em `mutacoes/registos/`, cada uma na cópia de trabalho, sem
commit, ficheiros repostos — «cópia de trabalho do cliente igual ao commit»):

| Mutação | Resultado |
|---|---|
| `fu1-sem-caixas` — o ecrã não dá as caixas aos nomes | **49 falhas** (nomes sobre a caixa; glifos dos nomes 18,72 px CSS fora do tabuleiro) |
| `fu1-altura-do-mundo` — o desvio da árvore deixada | **30 falhas** |
| `fu1-cabeca-colada` — sem intervalo na cabeça | **2 falhas** (0 u, ≥ 48) |
| `fu2-procurar-sem-folga` | **3 falhas** (`fora` 1,25 px CSS no «Procurar»; folga 0,75) |
| `fu2-defeito-original` — sem folga e sem as margens novas | **3 falhas** (idem) |
| `fu2-defeito-original-so-rectangulos` — idem, com o `fora` só pelos rectângulos | **1 falha** (só a da folga): o `fora` por rectângulos **não** o vê — os glifos é que o apanham |
| `fu9-aviso-por-cima` — o aviso de volta ao canto | **1 falha** |

**No navegador, o defeito original** (`f2-guarda/mutacao-defeito-original.diff`, export à parte, pck `43355bf2…`):
**PROVA WEB FALHOU (1)** — «Mestre em retrato, aba Mesa: nenhum texto (glifos) passa da borda, do contentor ou da
barra de rolar (1.25 px CSS fora)»; os dois passos do CI aplicados ao relatório: **exit 1** e **exit 1**. Com o
export final: **PROVA WEB OK**, os dois passos **exit 0** (`f2-guarda/passos-do-ci.txt`).

## B3/B4 — FU-6 e FU-7 (na sede da F1/F2)

- `ordem-ecra-mestre-f1-f2/ESTADO-FINAL.md` e `ESTADO.md`: errata à cabeça e frases corrigidas — mínimo exacto
  **13,9964 px CSS** (folha encolhida); retirado o «o resto ≥ 14,4» (tabela por texto não publicada); o que desceu foi
  o «· dinâmica (pelas acções)»; o cruzamento também com as abas visíveis; a folha do vídeo é montagem.
- `f2/prova-web-pc-{completa,normal,pin-mutado}.json`: campo `export` com o `index.pck` `9c891f15…` (no mutado, o
  mesmo pck — a mutação é na porta HTML, fora do pck).
- Roteiros: `prova-final/mestre-retrato/roteiro.json` com `video` do mp4 entregue (**1301 quadros / 44,93 s**, sha
  `c6fb3277…`; os quadros do screencast ficam em `video.screencast`: 1632 / 42,48 s); `mestre-paisagem/roteiro.json`
  com o campo a dizer que não houve vídeo. Ferramenta: `ferramentas/video-no-roteiro.py` (o mesmo nesta ordem).

## B5 — FU-8: a guarda

- Consola: mínimos com **2 casas arredondadas para baixo** (13,9964 sai «13.99», nunca «14.0»), `fora` para cima.
- Teste e CI: toque **≥ 44,00** exactos (antes 44 − 0,01; medido 44,0043), letra ≥ 13,00; a folha **≥ 95 % de 360
  (342 px CSS)** fica declarada como critério (é a tolerância, como o teste já fazia).

## B6 — FU-9: o que faltava medir

- **Menu «Gráficos»** (aba Sala) aberto e medido no teste: 3 linhas de **44,07 px CSS**, letra **15,00 px CSS**, dentro
  do ecrã. No navegador não o fotografei: nem o arrasto por toque nem a roda rolaram a aba Sala no Chromium com toque
  emulado (o «Gráficos» fica abaixo da dobra) — ver observação 2 do ESTADO-FINAL.
- **Aviso da 1.ª entrada** fotografado (`mestre-aviso-e-sala/10-…`, mesa sem combate). **Achado:** estava por cima do
  «Entrar na câmera livre» (texto sobre texto, foto da 1.ª passagem); **corrigido** (`ced5eb1`): desce para debaixo do
  botão; verificação nova no teste e mutação `fu9-aviso-por-cima` (1 falha).
- **Borda de baixo**: o `fora` conta as 4 bordas (dentro de uma lista que rola, em cima e em baixo não conta — rola-se).
- **Folha encolhida no export**: a consola dá `folha=[0, 440, 360, 200] tabuleiro=[0, 0, 360, 440]`, `fora_css=0.00`,
  `nomes_sobre_caixas=0/3`.

## B7 — FU-11: arestas

- Rotação **retrato → paisagem → retrato**: o mesmo arranjo (títulos, letra, folha, tabuleiro, mínimos, a cabeça) —
  no teste.
- `_ao_no_novo` exclui os nós de `_retratos` (como `_ajustar_toques`).
- O título de aba guardado em meta já não repõe um título mudado durante o jogo («Sala nova» fica; voltar a «Sala»
  também) — no teste (o teste da 1.ª corrida tirava espaços normais em vez do enchimento NBSP; corrigido).
- Corpo do `tocar()` na sede: citado no ESTADO-FINAL.
- Chrome órfão: `navegador.mjs` mata a **árvore** do Chrome no retry e no fecho (`taskkill /T /F` no Windows; grupo de
  processos no Linux). Depois de todas as corridas desta ordem: 0 processos do perfil `f2-chromium-*` por fechar.

## Suites no PC (`suites/`, sobre o código final)

rodar_testes 333/333, abrir_mestre 67/67, pecas_mestre 337/337, medir_mestre 0 falhas (largura 864/864), hud_acoes
70/70, caixa_jogadora 70/70, caixa_janela 123/123, camera_segue 22/22, canário 10/10, aparelhos_f2 46/46,
abrir_scripts 115/0, servidor 459/459, **ecra_mestre_retrato 153/153**. 0 erros de script.
