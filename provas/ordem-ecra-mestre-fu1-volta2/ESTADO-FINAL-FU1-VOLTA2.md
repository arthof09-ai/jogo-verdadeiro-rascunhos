# ESTADO-FINAL — ECRÃ DO MESTRE: FU-1 VOLTA 2 + RESSALVAS R1–R10

Executor: conta 1 (Opus 5.5), PC do cunhado, linha `fable/integracao-50`. Fecho: 29/11/2026 (retoma às 20:30).
Origem: sentença `correccao-ecra-mestre-fu1-fu2/SENTENCA.md` (NÃO APROVADO 860). Sede:
`provas/ordem-ecra-mestre-fu1-volta2/`. Pormenor da corrida: `ESTADO.md`. **Nenhuma mecânica mudou:** zero toques
em `rede.gd`, `validar_entrada.gd` e no servidor de jogo (só a ferramenta de prova `aparelhos/prova-web.mjs`, o CI,
o ecrã do Mestre, os testes e as provas).

## Errata dos números antigos (ESTADO-FINAL-FU1FU2)

| Dizia | Medido / correcto |
|---|---|
| FU-1 «0 nomes sobre caixas … esconder as abas ou desligar a caixa mostra-os todos» | Com a cura da 1.ª volta (`6468f20`), no export: **2 de 4 nomes por omissão** (abas visíveis); **3 de 4 com as abas escondidas** (no máximo). Os outros eram escondidos **em silêncio** (`visible = false` sem marca). O `0/2`, `0/3` e `0/0` da consola contavam só os nomes à vista; a guarda do CI pedia só `nNomes > 0`. |
| «medir_mestre 0 falhas (largura 864/864)» (R8) | A largura é **864 px = 864 px**; o resultado do `medir_mestre` é **«0 falhas, 0 sem medida»**. |
| `11b-aba-sala-rolada.jpg` (R7) | A foto mostra a lista **não** rolada: renomeada `11b-aba-sala-depois-da-roda-nao-rolou.jpg` (passos e roteiro.json da sede antiga actualizados). |
| `fora` 0,00 (R4) | A 1.ª volta tolerava **0,5 px CSS** sem o declarar. Agora é **0,0 exactos** no teste, em `prova-web.mjs` e em `f2-aparelhos.yml`. |
| «a aba Sala não rolou no navegador» | Era do jogo, não da emulação: os botões da lista (STOP) ficavam com o toque. Ver R1. |

## Parte A — F1: a FU-1 refeita

**As três curas medidas antes de escolher** (`medidas/sonda-tres-curas-no-6468f20.txt`, código `6468f20`, 4
figuras da fixture, 360×640 DPR 3):

| Cura | Abas visíveis (omissão) | Abas escondidas |
|---|---|---|
| (a) caixa opaca | 2 de 4 | 1 de 4 |
| (b) caixa noutro canto **do tabuleiro** | 2–3 de 4 | 1–4 de 4 |
| (c) só reenquadrar a câmara (v_offset 0–6 m) | 2 de 4, 0 colados | 4 de 4, 1 colado |

Nenhuma, sozinha, mostrava os 4 com as abas visíveis (a caixa tapava 271×109 de 360×230 px CSS). **Escolha:** (b) com
a caixa **fora** do tabuleiro (numa faixa no topo da folha) + (c) a câmara do jogo olha para o meio das figuras e
centra figuras+nomes na zona livre. O desvio continua nos outros enquadramentos; o que não cabe esconde-se **com
indicador à vista** («+N nomes ocultos»), e o indicador conta também os nomes das figuras que a câmara não apanha.

**Teste sem cabeça** (`ecra_mestre_retrato.gd`, **293/293**, fixture de 4 figuras, denominador = total da cena):

| Enquadramento | Abas visíveis: à vista / colados | Abas escondidas: à vista / colados |
|---|---|---|
| câmara do jogo (**omissão**) | **4/4 · 4/4** | **4/4 · 4/4** |
| fixa, zoom 1,0 | 4/4 · 4/4 | 4/4 · 4/4 |
| fixa, zoom 2,0 | 4/4 · 3/4 | 4/4 · 2/4 |
| fixa, zoom 3,0 | 3/4 · 0/4 (Lobo fora da câmara, **indicador**) | 4/4 · 0/4 |
| 360° rodada | 4/4 · 3/4 | 4/4 · 2/4 |
| panorama | 4/4 · 1/4 | 4/4 · 3/4 |
| câmara livre | 1/4 (3 ocultos, **indicador**) | 3/4 (1 oculto, **indicador**) |

Em todos os 14: 0 nomes sobre caixas, `fora` 0,00, 0 glifos em falta, `vistos + ocultos + fora da câmara = total`,
e o indicador à vista **se e só se** houver um nome fora da vista. Na câmara livre, ≥ o que a 1.ª volta mostrava
(0 e 3).

**No navegador** (export final `index.pck` SHA-256 `aef9c5276bd90e204f7af931a8a83fc0c887590b298de16874414f9c5369166a`,
mesa de prova com **3 figuras**, 360×640 DPR 3, toque do CDP; cada foto tem no `roteiro.json` a medida da consola que
valia nela, campo `medida`). `prova-final/mestre-retrato/`:

| Foto | Estado | À vista | Colados | Ocultos + fora da câmara | Indicador | `fora_css` |
|---|---|---|---|---|---|---|
| **04a** | abas visíveis, câmara do jogo | **3/3** | **3/3** | 0 + 0 | não | 0.00 |
| 04b | abas visíveis outra vez (câmara arrastada antes) | 2/3 | 0/3 | 0 + 1 | **sim** | 0.00 |
| 04c | arrastada | 3/3 | 0/3 | 0 + 0 | não | 0.00 |
| 04d | pinça a aproximar | 3/3 | 0/3 | 0 + 0 | não | 0.00 |
| 04e | pinça a afastar | 3/3 | 1/3 | 0 + 0 | não | 0.00 |
| 04f | câmara livre | 0/3 | 0/3 | 3 + 0 | **sim** | 0.00 |
| **08a** | abas escondidas, câmara do jogo | **3/3** | **3/3** | 0 + 0 | não | 0.00 |
| 08b | pinça a aproximar | 3/3 | 1/3 | 0 + 0 | não | 0.00 |
| 08c | arrastada (2 figuras fora do tabuleiro) | 1/3 | 0/3 | 0 + 2 | **sim** («+2 nomes ocultos») | 0.00 |
| 05/06/07/09 | abas Sala/Mesa/Agir/Figuras | 3/3 | 1/3 | 0 + 0 | não | 0.00 |

Em todas: `nomes_sobre_caixas=0`, `glifos_em_falta=0`, letra ≥ 13,99 px CSS, toque ≥ 44,00.

**Vídeo novo** (mesmo roteiro, `ferramentas/passos-video-mestre-retrato.json`):
`prova-final/ecra-mestre-retrato-fu1v2.mp4`, SHA-256 `9fa40ca13866392e5aa4999c799f7c736a79ef4e9cd8cafe6b9441cdf4111922`,
h264 **720×1400**, **2064 quadros, 70,97 s** (ffprobe; `ftyp moov …`, 0 erros ao descodificar; `prova-final/ffprobe.txt`).
720×1280 do ecrã + uma faixa de 120 px por baixo com a consola (`consola.srt`, 20 legendas tiradas das linhas
«mestre: ecra retrato»: «nomes à vista v/t · colados c/t · ocultos n + fora da câmara n · indicador · fora_css»). A
faixa fica fora da imagem do jogo. `folha-video-retrato-fu1v2.jpg` é uma **montagem** de 10 miniaturas, não um
fotograma. `roteiro-video.json` tem o campo `video` vindo do mp4.

**Guarda do CI** (`f2-aparelhos.yml` + `prova-web.mjs`): `nNomes === total` e `colados === total` ao entrar (nunca só
`> 0`), escondidos 0, `fora === 0`, glifos 0; e 10 estados medidos (6 abas, abas escondidas, abas visíveis outra vez,
câmara livre, de volta), cada um com fora 0, 0 nomes sobre caixas, 0 glifos e **nenhum nome fora da vista sem
indicador**; nas abas escondidas, todos à vista. A medida de cada estado é a do **ecrã assente** (3,5 s depois do
toque; a transitória do reenquadramento fica no relatório, ver `ESTADO.md`). No PC, com o export final:
**PROVA WEB OK** e `f2-guarda/passo-ci-mestre.js` (cópia literal do passo do CI) **exit 0**
(`f2-guarda/prova-web-pc-final.json`, `passo-ci-mestre-final.txt`, fotos `final-web-05…08`). **Com a mutação m1 no
export** (a caixa de volta ao tabuleiro; `f2-guarda/mutacao-m1-caixa-de-volta-ao-tabuleiro.diff`, pck `8d977de1…`):
**PROVA WEB FALHOU (7)** — ao entrar «2 de 3» à vista, «0 de 3» colados, 1 nome sobre a caixa — e o passo do CI
**exit 1** (`prova-web-pc-mutado-m1.json`, `passo-ci-mestre-mutado-m1.txt`).

**Os guardas disparam** (`mutacoes/`, teste sem cabeça contra o código final, cada uma reposta depois):

| Mutação | Resultado |
|---|---|
| m1 caixa de volta ao tabuleiro | **277/293** — por omissão 2 de 4 à vista, 0 colados; nomes escondidos por caixa em 6 enquadramentos |
| m2 câmara sem enquadrar as figuras | **291/293** — por omissão os nomes não ficam colados |
| m3 esconder em silêncio (sem o meta) | **266/293** |
| m4 folha sem a margem de 4 px (R10) | **292/293** |
| m5 listas sem a margem de 6 px (R10) | **291/293** |
| m6 o «▲» de volta (R3) | **291/293** — glifo em falta, nos dois estados da câmara livre |
| m7 indicador sem os nomes fora da câmara | **292/293** — zoom 3, Lobo fora, indicador apagado |
| m8 botões das listas a parar o dedo (R1) | **291/293** — os 48 botões em STOP |

## Parte B — ressalvas

| | Feito | Prova |
|---|---|---|
| **R1** Sala rola | **Rola no navegador com o dedo.** A causa era do jogo: os botões da lista (STOP) ficavam com o toque; a lista só rolava pela margem de 6 px à direita. Em retrato na web os botões das listas ficam PASS (tocar sem arrastar continua a carregar). Um arrasto no meio: **0 → 344/344**; de volta: **→ 0/344**. Teste: os 48 botões PASS. | `f2-guarda/r1-sala-antes-do-pass.txt`; `prova-final/mestre-sala-e-graficos/11a–11d` |
| **R2** «Gráficos» | Aberto **no navegador** e medido: `css=[64.32, 498.24, 202.52, 133.70]`, **folga em baixo 8,06 px CSS** (era 0), 3 linhas. | `12-menu-graficos-aberto.jpg`, consola no `roteiro.json` |
| **R3** glifos | «⟲ ▲ ▼ ⚡ ✕» trocados por texto/glifos que a letra tem («+»/«−»); `glifos_em_falta` olha para os **glifos desenhados** (a letra do jogo tem o carácter?), no teste, na consola e no CI. | m6 chumba |
| **R4** tolerância | `fora` **0,0 exactos** no teste, `prova-web.mjs` e `f2-aparelhos.yml`. | |
| **R5** guarda web | todas as abas e estados (acima). Fora do alcance da guarda: os cartões e o «Escolher outra» (precisam de um cartão aberto pela mesa de prova); estão no teste sem cabeça («com um cartão aberto», «Escolher outra»). | |
| **R6** folha encolhida | A geometria é **a mesma** no teste e no export: `folha=[0, 400, 360, 240]` (a 1.ª volta tinha `[0, 440, 360, 200]`; a faixa da caixa da ordem passou para a folha). | log do teste, `08a` |
| **R7** 11b | renomeada (errata acima). | |
| **R8** 864 | errata acima. | |
| **R9** rotação | o arranjo retrato → paisagem → retrato compara as letras a ±0,01 px CSS. | |
| **R10** margens | guarda da folha (4 px) e das listas (6 px) na geometria; m4 e m5 chumbam. | |

## Suites e CI

**PC** (`suites/`, código `91a69fd`): servidor **459/459**, rodar_testes **333/333**, abrir_scripts 116 scripts 0
falhas, abrir_mestre **67/67**, pecas_mestre **337/337**, medir_mestre **«0 falha(s), 0 sem medida»**,
**ecra_mestre_retrato 293/293**, aparelhos_f2 **46/46**, hud_acoes 70/70, caixa_jogadora 70/70, caixa_janela 123/123,
camera_segue 22/22, canário 10/10. Prova web local: **PROVA WEB OK**.

**Intermitente (achado, não corrigido):** no teste sem cabeça, «abas escondidas, fixa nas figuras, zoom 3,0», o nome
«Aliada Teste» saiu **2,78–2,79 px CSS** fora da borda em **2 de 7** corridas com o código final ou quase (uma com o
texto mais comprido do indicador, que tirei; outra na mutação m8, que não mexe nos nomes); as outras 5 deram 0,00.
É o enquadramento mais apertado (zoom 3) e o critério é 0,0 exactos; se o CI o apanhar, chumba — não o escondi com
tolerância.

**CI:** ver a tabela no fim (o commit deste ESTADO-FINAL não se pode citar a si próprio).

## Para a conferência

1. **Só emulação**: Chromium com o ecrã de celular emulado. O ensaio no celular real fica para depois da conferência.
2. A mesa de prova do navegador tem 3 figuras; a fixture do teste tem 4. Os números do navegador são «de 3».
3. Depois de o Mestre arrastar ou fazer pinça, os nomes deixam de estar colados (sobem uns por cima dos outros para
   não se taparem); à vista ficam todos os que a câmara apanha, e os outros têm o indicador.

## CI (`arthof09-ai/jogo-verdadeiro-rascunhos`, `fable/integracao-50`)

| Commit | Testes dos rascunhos | Aparelhos (F2) | Sonda de privacidade |
|---|---|---|---|
| `c96cbec` (1.ª corrida, entre passos) | `46318702098` success | `46318702169` **failure** — o CI ainda com a guarda antiga a ler a consola nova («NaN de NaN»); corrigido no passo seguinte | `46318702087` success |
| `423689b` (1.ª corrida) | `46319362129` success | `46319362075` success | `46319362042` success |
| **`87a0d06` (código final desta ordem, `91a69fd` + listas)** | **`46327090378` success 10/10** — «293 de 293» | **`46327090427` success 6/6** — «a guarda web mediu 10 estados», «PROVA WEB OK» | **`46327090435` success** |

O commit das provas e deste ESTADO-FINAL (só documentos, fotos, vídeo e ferramentas de prova) vem depois e não se
pode citar a si próprio; o CI dele vai no relatório da corrida.

**Exports guardados** (ao lado dos anteriores, nenhum apagado): `<casa>/fable-mapa/build-ecra-mestre-fu1v2-final/web/`
(pck `aef9c527…`, o das provas e do vídeo) e `build-ecra-mestre-fu1v2-mutado-m1/web/` (pck `8d977de1…`).
