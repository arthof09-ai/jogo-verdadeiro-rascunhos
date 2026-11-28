# ESTADO — ORDEM CORRECÇÃO DO ECRÃ DO MESTRE NA WEB (F1) + CI DO PIN (F2)

Executor: conta 1 (Opus 5.5), PC do cunhado, linha `fable/integracao-50`. Início: 28/11/2026.
Sede: `<sede>/provas/ordem-ecra-mestre-f1-f2/`. Casa: `correccao-entrada\ecra-mestre-f1-f2\` (espelho byte-idêntico).

## Minuto zero

- O clone da sede estava parado em `59514b0` (17/11; refspec do `origin` só trazia `i0004/jv31-decisoes`). Avançado
  por fast-forward para a ponta do remoto `f00be55` (ESTADO-FINAL da CORRECÇÃO DA ENTRADA). Nenhum ficheiro local
  perdido (sem alterações seguidas; não-seguidos sem colisão).

| Passo | Estado |
|---|---|
| F1 Escala do ecrã do Mestre (retrato, web) | **FEITO no PC** — commit e CI abaixo |
| F2 Passo de CI para o PIN | por fazer |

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
outra», com a caixa da ordem e com a folha encolhida: **menor letra 14,0 px CSS** (os nomes 3D; o resto ≥ 14,4),
**menor toque 44,0 px CSS**, nada fora do ecrã; folha **360 de 360 px CSS** (antes ~197); a caixa dentro do tabuleiro.
Paisagem web (1920×1080, DPR 3) e retrato fora da web: o arranjo e a letra de antes. Medidas: `medidas-retrato.json`.

### Prova no navegador — `prova-final/` (export web desta ordem, mesa de prova, Chromium sem janela)

Ecrã de celular emulado (360×640, DPR 3, toque do CDP), servidor de mesa de verdade a servir o export, PIN pela porta
HTML como o teclado do celular o escreve (`Input.insertText`). O círculo de ouro no vídeo marca cada toque (do arnês).

| Vídeo | Fluxo | ffprobe |
|---|---|---|
| `ecra-mestre-retrato.mp4` (720×1280, 44,9 s) | porta → «Entrar como Mestre» → PIN (`INPUT#ent-pin`, 8 dígitos) → «Entrar» → **ecrã do Mestre legível** → abas Sala, Mesa, Agir, Figuras → «Esconder as abas» → **arena do combate** (tabuleiro 440 px) → «Mostrar as abas» | h264, `ftyp moov free mdat` (moov antes do mdat), descodifica inteiro, 0 erros — `ffprobe.txt`; `folha-video-retrato.jpg` tirada do próprio mp4 |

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

### Para a conferência ver (observações, fora do critério; não mexi)

1. **Paisagem 640×360**: a letra do ecrã do Mestre é 22 u = **7,3 px CSS** (o critério desta ordem é só o retrato;
   a conferência viu a paisagem legível). Se se quiser ≥ 13 px também em paisagem, é a mesma conta com outro arranjo.
2. **Aba Mesa → «Nome da criatura ou do NPC»** é um `LineEdit` do Godot: na web, é a causa A da porta (o teclado do
   celular não escreve lá). Afecta o Mestre que procura fichas pelo celular. Não é escala; fica para uma ordem própria.
3. Com as abas escondidas, a câmara do tabuleiro enquadra as figuras debaixo da caixa da ordem; os nomes cruzam-se
   com ela (a caixa é translúcida; o Mestre pode desligá-la na aba Sala).
4. O menu do «Gráficos» (aba Sala) tem as linhas com 44 px pelo tema, mas não foi aberto nem medido na prova.
