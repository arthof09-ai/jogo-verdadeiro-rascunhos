# ESTADO — ORDEM CORRECÇÃO DO ECRÃ DO MESTRE NA WEB (F1) + CI DO PIN (F2)

> **Errata (FU-6/FU-7, 28/11/2026, ordem FU-1+FU-2, sentença 870):** (1) o menor texto medido foi **13,9964 px CSS**
> (nome 3D «Orc Verdadeiro Teste 1 (Orc 1)», folha encolhida — `medidas-retrato.json`), não 14,0: a consola dava 1 casa
> arredondada; continua acima dos 13 do critério. (2) Retirado o «o resto ≥ 14,4»: a tabela por texto não foi
> publicada. (3) O que desceu para a linha de baixo da cabeça da caixa foi o «· dinâmica (pelas acções)», não o botão
> «Modo iniciativa» (esse ficou colado a «Ordem de turnos»: «turnosModo»). (4) Os nomes cruzavam a caixa também com as
> abas **visíveis** (o estado por omissão), não só com elas escondidas. (5) `folha-video-retrato.jpg` é uma **montagem de
> 10 miniaturas** tiradas do mp4, não um fotograma. (6) Os JSONs de `f2/` citam agora o `index.pck` (`9c891f15…`); o
> campo `video` dos roteiros vem do mp4 entregue (1301 quadros / 44,93 s), e o da paisagem diz que não houve vídeo.
> Correcções desses defeitos e provas: `../ordem-ecra-mestre-fu1-fu2/`.

Executor: conta 1 (Opus 5.5), PC do cunhado, linha `fable/integracao-50`. Início: 28/11/2026.
Sede: `<sede>/provas/ordem-ecra-mestre-f1-f2/`. Casa: `correccao-entrada\ecra-mestre-f1-f2\` (espelho byte-idêntico).

## Minuto zero

- O clone da sede estava parado em `59514b0` (17/11; refspec do `origin` só trazia `i0004/jv31-decisoes`). Avançado
  por fast-forward para a ponta do remoto `f00be55` (ESTADO-FINAL da CORRECÇÃO DA ENTRADA). Nenhum ficheiro local
  perdido (sem alterações seguidas; não-seguidos sem colisão).

| Passo | Estado |
|---|---|
| F1 Escala do ecrã do Mestre (retrato, web) | **FEITO** — `91fc803` + listas `9429af0`; CI abaixo |
| F2 Passo de CI para o PIN | **FEITO** — `c016a6c` + listas `61ad397`; CI verde abaixo |

---

## F1 — O ecrã do Mestre em retrato na web

### A construção, lida antes de mexer (`rascunhos/cliente/cenas/mestre/mestre.gd`)

- `_montar()` põe o tabuleiro (SubViewport 3D) e a **folha** (`PanelContainer` → colunas: coluna 1 com o cartão, os
  3 botões, fila/sala/alerta/ligação e o «◂»; coluna 2 com as 6 abas) **lado a lado**.
- `_ao_redimensionar()`: `_escala = min(janela.x/1920, janela.y/1080)`; letra = `max(22, ceil(13/_escala))` — os 13 px
  são de **aparelho**. Na web o Godot conta px de aparelho (`hidpi`): um celular 360×640 CSS com DPR 3 é uma janela de
  1080×1920 → `_escala` 0,5625 → letra 23 u = 13 px de aparelho = **4,3 px CSS**. A folha é 45 % da largura e alarga
  para caber a barra das abas: dava a faixa de ~197 de 360 px que a conferência mediu.
- Os nomes das figuras são `Label3D` no tabuleiro (0,48 m de letra): em retrato saíam com ~4 px CSS.
- A caixa da ordem (`hud/caixa_ordem.gd`, também do HUD da jogadora) recebe a letra do ecrã.

### A correcção (só na web e só em retrato; paisagem, Windows, Android e testes ficam iguais)

- `mestre.gd` lê `window.devicePixelRatio` (`JavaScriptBridge`) e, com a janela mais alta do que larga, conta em
  **px CSS**: letra de base 15 px CSS; botões, campos e abas com ≥ 44 px CSS de lado (os que nascem depois também);
  as abas do tema com 44 px de altura, e as curtas («Agir», «Sala») com espaços inquebráveis até aos 44 de largura.
- A folha passa para **baixo** do tabuleiro, a toda a largura (tabuleiro 36 % de cima); as colunas empilham-se
  (`BoxContainer` vertical); como a folha é 3× mais larga, o cartão e os alertas usam menos linhas para o mesmo texto.
  O «◂» (glifo que não existe na letra do jogo — sai um quadrado, também em paisagem) passa a «Esconder as abas» /
  «Mostrar as abas»; encolhida, o tabuleiro cresce (230 → 440 px CSS no combate da prova).
- Caixa da ordem: letra que dá ≥ 13 px CSS à mais pequena (0,75×); o «· dinâmica (pelas acções)» desce para a linha
  de baixo da cabeça (numa linha passava dos 360 px); a caixa não desce para cima da folha. O `caixa_ordem.gd` não mudou.
- Nomes das figuras (`arena_mestre.gd`, só do Mestre): com o retrato da web, cada nome cresce até ter 14 px CSS no
  ecrã (medido pela câmara, a cada quadro; nunca fica menor do que era). O `nomes_sem_sobrepor.gd` (partilhado) não mudou.
- Controlos da câmara livre: os «px do site» deles passam a ser px CSS em retrato.
- Na web, a consola diz `mestre: MASTER_VIEW fase=…` quando o ecrã do Mestre recebe a vista e
  `mestre: ecra retrato texto_min_css=… toque_min_css=… folha=… tabuleiro=…` (a medida do critério; o F2 lê-a).
- **Nenhuma mecânica mudou**: só tamanhos, lugares e o texto do botão de encolher. A validação continua no Godot/servidor.
  A arena da jogadora e a porta não foram tocadas.

### Prova sem cabeça — `testes/ecra_mestre_retrato.gd` (novo, no CI: job `cliente` do `testes.yml`)

1080×1920 px de aparelho com `dpr_web = 3` (= 360×640 CSS), fixture real do servidor (combate + 3 cartões):
**54/54**. Em cada uma das 6 abas, com o aviso da 1.ª entrada, com cada cartão (desgraça, IA, dados), com o «Escolher
outra», com a caixa da ordem e com a folha encolhida: **menor letra 13,9964 px CSS** (nome 3D, folha encolhida; errata 1–2),
**menor toque 44,0 px CSS**, nada fora do ecrã; folha **360 de 360 px CSS** (antes ~197); a caixa dentro do tabuleiro.
Paisagem web (1920×1080, DPR 3) e retrato fora da web: o arranjo e a letra de antes. Medidas: `medidas-retrato.json`.

### Prova no navegador — `prova-final/` (export web desta ordem, mesa de prova, Chromium sem janela)

Ecrã de celular emulado (360×640, DPR 3, toque do CDP), servidor de mesa de verdade a servir o export, PIN pela porta
HTML como o teclado do celular o escreve (`Input.insertText`). O círculo de ouro no vídeo marca cada toque (do arnês).

| Vídeo | Fluxo | ffprobe |
|---|---|---|
| `ecra-mestre-retrato.mp4` (720×1280, 44,9 s) | porta → «Entrar como Mestre» → PIN (`INPUT#ent-pin`, 8 dígitos) → «Entrar» → **ecrã do Mestre legível** → abas Sala, Mesa, Agir, Figuras → «Esconder as abas» → **arena do combate** (tabuleiro 440 px) → «Mostrar as abas» | h264, `ftyp moov free mdat` (moov antes do mdat), descodifica inteiro, 0 erros — `ffprobe.txt`; `folha-video-retrato.jpg` = montagem de 10 miniaturas tiradas do próprio mp4 (errata 5) |

A consola do export, em retrato, no combate: `mestre: ecra retrato texto_min_css=14.0 (nome 3D «Arqueira de Bancada»)
toque_min_css=44.0 folha=[0, 230, 360, 410] tabuleiro=[0, 0, 360, 230]` — a mesma medida do teste sem cabeça.
Fotos de cada passo: `mestre-retrato/` (01–09) e `mestre-paisagem/` (640×360: a folha à direita como antes;
compare-se com `ordem-correccao-entrada/passo2-depois/mestre-paisagem/05-ecra-do-mestre.jpg`). Antes, em retrato:
`ordem-correccao-entrada/prova-final/mestre-retrato/05-ecra-do-mestre.jpg`.

**Export desta ordem guardado** (F9, até a conferência fechar): `<casa>/fable-mapa/build-ecra-mestre-f1/web/`
(fora do repo; `index.pck` SHA-256 `9c891f15a5a40739bf3d81d68a1bef2d55e2c8e5a934b7c2845990245d586971`).

### Suites no PC (`suites/`)

abrir_scripts 115 scripts / 0 falhas (114 + o novo), rodar_testes 333/333, abrir_mestre 67/67, pecas_mestre 337/337,
medir_mestre «0 falha(s), 0 sem medida» e a linha `MESTRE-LARGURA … directo=864 px depois de (800, 450)=864 px`,
hud_acoes 70/70, caixa_jogadora 70/70, caixa_janela 123/123, camera_segue 22/22, canário 10/10, aparelhos_f2 46/46,
**ecra_mestre_retrato 54/54**, validador de mensagens 9 + 30 mensagens / 0 falhas. 0 erros de script em todas.

### CI do F1 (`9429af0`)

| Workflow | Run | Resultado |
|---|---|---|
| Testes dos rascunhos | `46189828353` | **success, 10/10 jobs** — no job `cliente`, o passo novo «Ecrã do Mestre em retrato na web»: 54 de 54 |
| Sonda de privacidade | `46189828359` | **success** |
| Aparelhos (F2) | `46189828388` | **failure** — só o job `qr`: «o navegador não abriu o DevTools» (o Chrome do runner não arrancou em 10 s); `web-chromium` success. Ver F2 (o arnês do navegador). |

### Para a conferência ver (observações, fora do critério; não mexi)

1. **Paisagem 640×360**: a letra do ecrã do Mestre é 22 u = **7,3 px CSS** (o critério desta ordem é só o retrato;
   a conferência viu a paisagem legível). Se se quiser ≥ 13 px também em paisagem, é a mesma conta com outro arranjo.
2. **Aba Mesa → «Nome da criatura ou do NPC»** é um `LineEdit` do Godot: na web, é a causa A da porta (o teclado do
   celular não escreve lá). Afecta o Mestre que procura fichas pelo celular. Não é escala; fica para uma ordem própria.
3. Com as abas visíveis (por omissão) e com as abas escondidas (errata 4), a câmara do tabuleiro enquadra as figuras debaixo da caixa da ordem; os nomes cruzam-se
   com ela (a caixa é translúcida; o Mestre pode desligá-la na aba Sala).
4. O menu do «Gráficos» (aba Sala) tem as linhas com 44 px pelo tema, mas não foi aberto nem medido na prova.

---

## F2 — O Mestre entra pelo PIN na prova web do CI

### O que muda

- `rascunhos/servidor/aparelhos/prova-web.mjs`, passo 5 (novo): depois da jogadora e da medição V1.0, limpa o
  armazenamento da origem (o token da jogadora entrava sozinho), volta ao celular 360×640 DPR 3 com toque, e entra
  **como Mestre pelo mesmo caminho de toque**: tocar `#ent-mestre`, tocar `#ent-pin` (tem de focar `INPUT#ent-pin`),
  o PIN por `Input.insertText` dígito a dígito, tocar `#ent-entrar-mestre`. Aceite: `mestre: MASTER_VIEW fase=combate`
  e, do F1, `mestre: ecra retrato` com letra ≥ 13 px CSS, toque ≥ 44 px CSS e folha ≥ 342 de 360 px. Qualquer paragem
  fica com nome próprio («Mestre: a entrada parou: …»).
- `.github/workflows/f2-aparelhos.yml`, job `web-chromium`: passo novo «A entrada do Mestre pelo PIN por toque na prova
  web» — **fail-closed** como o da jogadora: chumba se o relatório não tiver `resultados.mestre` (a prova parou antes
  ou o passo sumiu), se houver uma falha «Mestre…», ou se a vista/letra/toque/folha não baterem. O passo da jogadora,
  que já chumbava qualquer falha fora da ±10 % da V1.0, também apanha as do Mestre.
- `rascunhos/servidor/aparelhos/navegador.mjs` (arnês): o Chrome do runner às vezes não escrevia o `DevToolsActivePort`
  nos 10 s esperados — chumbou `qr` + `web-chromium` em `46162166752` (`f00be55`, o ESTADO-FINAL da ordem anterior) e
  `qr` em `46189828388` (`9429af0`), com o mesmo Chrome 158.0.8127.36 e a mesma imagem ubuntu-26.04 da run verde
  `46161590270`. Agora espera até 45 s, tenta uma 2.ª vez com perfil novo, e o erro traz o fim do stderr do Chrome.
  Não muda o que as provas conferem.

### Prova no PC (`f2/`)

| Corrida | Resultado | Os dois passos do CI (o `node -e` do yml, aplicado ao relatório) |
|---|---|---|
| export desta ordem, `--medir --repetir-medicao` (como no CI) | **PROVA WEB OK**, 22 ok / 0 falhas (14 da jogadora + V1.0, 8 do Mestre) — `prova-web-pc-completa.json` | — |
| export desta ordem, versão final do script | **PROVA WEB OK** (jogadora 6 + Mestre 8) — `prova-web-pc-normal.json` | jogadora **exit 0**; Mestre **exit 0** («o Mestre entrou pelo PIN por toque — mestre: MASTER_VIEW fase=combate \| … texto_min_css=14.0 … toque_min_css=44.0 … folha=[0, 230, 360, 410]») |
| **o mesmo export com a regressão do PIN** (`mutacao-pin.diff`: a porta manda um PIN vazio ao jogo) | **PROVA WEB FALHOU (1)**: «Mestre: a entrada parou: a consola não mostrou /^mestre: MASTER_VIEW / em 30 s» — `prova-web-pc-pin-mutado.json`, foto `pw-mutado-web-98-mestre-onde-parou.jpg` | jogadora **exit 1**; Mestre **exit 1** («… \| sem a entrada do Mestre no relatório») |

Fotos da corrida completa: `prova-web-pc-web-04-mestre-pin.jpg` (PIN escrito) e `prova-web-pc-web-05-ecra-do-mestre.jpg`.

Suites no PC depois do F2: servidor **459/459** (`suites/servidor.log`); `foto-qr.mjs` com o navegador novo escreve a
página do QR; as suites do cliente não mudaram desde o F1 (o F2 não toca no cliente).

### CI do F2 (`61ad397`) — os três verdes

| Workflow | Run | Resultado |
|---|---|---|
| Testes dos rascunhos | `46190635073` | **success, 10/10 jobs** (com o passo do F1: 54/54) |
| Aparelhos (F2) | `46190635097` | **success, 6/6 jobs** — `web-chromium`: «A porta e a entrada por toque…» success (`falhas do relatório: []`) e **«A entrada do Mestre pelo PIN por toque na prova web» success** (`falhas do Mestre: []`; «ok: o Mestre entrou pelo PIN por toque — mestre: MASTER_VIEW fase=combate \| mestre: ecra retrato texto_min_css=14.0 … toque_min_css=44.0 … folha=[0, 230, 360, 410]»); o arnês: «navegador: DevTools em 6.2 s»; `qr` success |
| Sonda de privacidade | `46190635101` | **success** |
