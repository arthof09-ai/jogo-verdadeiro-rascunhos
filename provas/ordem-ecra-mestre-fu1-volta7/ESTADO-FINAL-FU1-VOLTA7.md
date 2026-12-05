# ESTADO-FINAL — ECRÃ DO MESTRE: FU-1 VOLTA 7 (a porta da jogadora)

Executor: conta 2 (Opus 5.5), PC do cunhado, `fable/integracao-50`, sessão de 04/12/2026, 09:43–14:40. Ordem: `ORDEM.md`.
Emenda: `EMENDA.md` (cópia redigida de `ORDEM-VOLTA7-EMENDA-LIMPEZA.md`). Pormenor passo a passo: `ESTADO.md`.

**Base:** `df052e753b57570d71747f121dbac95d3006e7c6` (= origin, confirmado com ls-remote).
**Código final:** `0d9f52b68f0656821241eaa56e41174007a5d971`: o `4a868e6fa430f0b86827a9f11c5978145bb57d82` (a porta),
mais as listas da retoma. Os commits por cima são papel e limpeza e não tocam em `rascunhos/` nem em `.github/`.
**O jogo não mudou:** nenhuma linha de `rascunhos/cliente` mudou. Por isso as corridas usam o export da volta 6:
`index.pck` SHA-256 `125d5482aa8a5a3b7b2adff2f62ce8c10090dfc94d86a83b075f39c9c38786a5` e, no mutado-l1,
`21ec9cf8ff6d6a2aa37c541851ebd65c86d957da7d3c8c584d4c274450be40d2`. A porta HTML (`web/entrada/`) também não mudou.

## 1. Onde vivia a espera fixa de 4 s

- **Ficheiro e linha:** `rascunhos/servidor/aparelhos/prova-web.mjs:111` no `96fd1d6113604730f52c9df4f63f5ff71b19d141`
  (volta 5): `await new Promise((r) => setTimeout(r, 4000));`. Vinha logo a seguir à linha 108,
  `const snap = await p.esperarConsola(/^rede: ROOM_SNAPSHOT seq=/, 30000);`, e antes da leitura única da classe
  (`portaFora = !…classList.contains("entrada-visivel")`).
- **O que é o `ROOM_SNAPSHOT`:** é a mensagem do servidor com o estado da sala (aqui `fase=combate`). O cliente web regista-a
  na consola como «rede: ROOM_SNAPSHOT seq=…» quando a recebe depois de a jogadora tocar em «Entrar». Chegar o snapshot não
  quer dizer que a porta saiu: o jogo só esconde a porta HTML (`EntradaHTML.mostrar(false)`, que regista «entrada: escondida»
  e tira a classe `entrada-visivel` do `<html>`) **depois de carregar a arena**. No PC com `--gpu` isso leva cerca de 9–10 s,
  e no SwiftShader cerca de 3 s. Por isso a espera fixa de 4 s falhava com `--gpu` (3 de 6 corridas da volta 5).
- **Esta espera já não existia na base desta volta.** Saiu no `d6a57fd66b4c4b5525363c7e4390f26404e04c50` (volta 6, FU-7),
  que a trocou pela espera pela porta assente: o registo «entrada: escondida» mais a classe fora, durante 1 500 ms seguidos,
  com tecto de 60 s. No código final está em `prova-web.mjs:137–164`. As 3 falhas que a ordem cita (final-gpu-1,
  mutado-l1-gpu, guarda145ed9b-mutado-l1-gpu) são **corridas da volta 5**. Na volta 6 a porta já assentou 6/6 no PC.
- **O que esta volta mudou:** no caminho da porta ainda havia três esperas fixas, todas **antes** do toque. Eram 1,5 s depois
  do 2.º «pronto», 0,8 s depois de pôr o celular (emulação 360×640) e, na porta do Mestre, 1,5 s depois de «entrada: lobby
  ligado». Se a porta não estivesse à vista nesse momento, `tocar` dava a excepção «a porta não mostra…». Agora as três
  esperam pela **porta pronta**.

## 2. O que mudou (commit `4a868e6fa430f0b86827a9f11c5978145bb57d82`, linhas no código final)

| Antes (`df052e7`) | Depois (`0d9f52b`) |
|---|---|
| `prova-web.mjs:75–76`: `await p.esperarConsola(/^pronto$/, …)` e depois `setTimeout(r, 1500)` | `:75` `const pronto2 = …`; `:77–105` o helper `portaPronta` (com `avaliar` subido para `:80`); `:106` `await portaPronta(…, '#ent-jogadora', 'jogadora (lobby)')` |
| `:85–86`: `setTimeout(r, 800)` depois da emulação do celular | `:115` `await portaPronta(…, '#ent-jogadora', 'jogadora (celular)')` |
| `:183`: `setTimeout(r, 1500)` depois de «entrada: lobby ligado» (porta do Mestre) | `:212` `await portaPronta(desdeMestre, '#ent-mestre', 'Mestre')` |

`portaPronta(desde, sel, nome)` dá a porta por pronta quando três condições se cumprem: «entrada: lobby ligado» na consola
desde `desde`, a classe `entrada-visivel` no `<html>`, e o botão `sel` à vista (caixa com largura e altura) com a **caixa
parada 500 ms seguidos** (`PORTA_PRONTA_MS`). Faz a amostragem de 100 em 100 ms. O tecto é de 30 s
(`PORTA_PRONTA_TECTO_MS`); se chegar ao tecto, dá FALHA com a razão (`ligado`, `caixa`). O tempo de cada espera fica em
`resultados.portaPronta`. A espera assente **depois** do `ROOM_SNAPSHOT` ficou igual à da volta 6.

`grep` de `setTimeout(r, 4000)` / `sleep 4` em `rascunhos/servidor/aparelhos/` e `.github/workflows/f2-aparelhos.yml`:
**0**. As esperas fixas que restam em `prova-web.mjs` (`:422` de 1,2 s, `:425` de 0,8 s, `:448` de 1,5 s e `:655` de
1,5 s, no código final `0d9f52b`) estão no ecrã do Mestre, depois da porta, e não fazem parte do caminho da porta.
*(Corrigido a 04/12/2026 no fecho: a versão anterior citava `:393`, `:419` e `:626` e omitia a de 800 ms; ver § 6.)*

Além do código, refiz as listas da retoma (`MANIFESTO-SHA256.txt` e `retoma-i0004/depois.txt`, uma linha cada, no `0d9f52b`).
Esqueci-me delas no `4a868e6`, e o `retoma-pc` do CI chumbou esse commit e o `3ad420d` («CLONE DIFERENTE: …prova-web.mjs»).
**Nenhuma linha do jogo mudou.**

## 3. As corridas da guarda (prova-web.mjs do código final, export `125d5482…86a5` / mutado `21ec9cf8…40d2`)

Cada corrida tem o seu `prova-web.json` em `f2-guarda/<corrida>/`, com a consola, os nomes por estado e as fotos da porta
(01, 01b e 02, em jpg). Recontagem por programa: `ferramentas/recontar-corridas.py` → `f2-guarda/recontagem.txt`;
`ferramentas/porta-resumo.js` → `f2-guarda/porta.tsv`. Legenda: «escondida» é o tempo desde o `ROOM_SNAPSHOT` até
«entrada: escondida»; «esperou» é o tempo até a porta assentar (escondida, mais 1 500 ms seguidos); «pronta» são as três
esperas novas, antes do toque.

| Corrida | Início | Porta | escondida / esperou | pronta (lobby / celular / Mestre) | Falhas (do Mestre) | Passo do CI |
|---|---|---|---|---|---|---|
| final-gpu-1 (`--grelha`) | 04/12 09:48 | **passou** | 9,72 s / 11,28 s | 0,56 / 0,56 / 0,58 s | 0 (0) | exit=0; grelha exit=0 |
| final-swiftshader-1 (`--grelha`) | 04/12 09:58 | **passou** | 2,95 s / 16,68 s | 0,57 / 0,56 / 0,55 s | 0 (0) | exit=0; grelha exit=0 |
| final-swiftshader-2 | 04/12 13:29 | **passou** | 2,60 s / 15,23 s | 0,68 / 0,54 / 0,61 s | 0 (0) | exit=0 |
| final-gpu-3 | 04/12 13:40 | **passou** | 8,90 s / 10,40 s | 0,55 / 0,56 / 0,56 s | 0 (0) | exit=0 |
| final-gpu-4 | 04/12 13:43 | **passou** | 8,80 s / 10,29 s | 0,56 / 0,55 / 0,59 s | 0 (0) | exit=0 |
| final-gpu-2 | 04/12 13:45 | **passou** | 8,89 s / 10,37 s | 0,56 / 0,58 / 0,58 s | 0 (0) | exit=0 |
| mutado-l1-gpu | 04/12 13:48 | **passou** | 9,11 s / 10,60 s | 0,70 / 0,56 / 0,59 s | **6 (6)** | **exit=1**; FALHA: 6 cadeias = as 6 falhas, uma a uma (`contar-falha.js`) |

**Porta: 6 de 6 nas finais e 7 de 7 com o mutado.** «falhas do Mestre: []» nas 6. No mutado, as 6 falhas são todas do
Mestre (as mesmas 6 cadeias da volta 6) e nenhuma é da porta. Fora da tabela ficou `ensaio-gpu-1` (09:45, no `df052e7` com
a mudança por fazer o commit): passou, mas não conta.
**Grelha 132/132:** `ferramentas/contar-grelha.js` → `f2-guarda/grelha-contagem.txt`. Dá 132 medidas e 132 assentes em
final-gpu-1 e em final-swiftshader-1.

**Interrupção (regra da casa):** às 11:32, logo a seguir a acabar a final-swiftshader-1, o orçamento deu **PAUSA**, com
gta_sa e obs64 abertos. Ficou em pausa até 13:28 (134 linhas fora, `orcamento.log`), e nenhuma corrida ficou a meio.
O lote morreu em pausa, no limite da tarefa em fundo, e relancei-o com as 5 que faltavam (`ferramentas/lote-r.sh`).
O lote velho continuava vivo e foi morto às 12:05, antes de correr fosse o que fosse, para não haver duas corridas ao
mesmo tempo. O orçamento só é lido no início de cada corrida. A final-swiftshader-1 correu das 09:58 às 11:32, e o jogo
pode ter aberto já no fim dela; a corrida passou na mesma, e fica dito.

## 4. Suites (no `0d9f52b`, `suites/`, recontadas por programa: `ferramentas/recontar-suites.py` → `suites/recontagem.txt`)
ecra_mestre_retrato **855/855** · rodar_testes 333/333 · pecas_mestre 337/337 · abrir_mestre 67/67 · medir_mestre 0 falhas,
0 sem medida · aparelhos_f2 46/46 · hud_acoes 70/70 · caixa_jogadora 70/70 · caixa_janela 123/123 · camera_segue 22/22 ·
canario_privacidade 10/10 · abrir_scripts 118 scripts, 0 falhas · medir_painel_config 0 falhas, 0 sem medida ·
abrir_clareira 22/22 · **servidor pass 459 / fail 0**. Todas exit=0, 0 ficheiros seguidos mudados.

## 5. Limpeza dos 9 caminhos (emenda)

A Sonda estava vermelha no `df052e7` (run 47332014598): 9 linhas com caminhos do PC em 4 ferramentas da volta 6.
Fiz a limpeza em dois commits:
- `3ad420d5d82932bce64d74115bb3b492c3527887`: os 9 caminhos passaram a `${CASA:?…}`/`${GODOT_EXE:?…}`. **Desvio:** este
  commit levou também o `ORDEM.md` e o `ESTADO.md` (papel), e veio **depois** do commit da porta (`4a868e6`), porque só li
  a emenda às 13:54. Não reescrevi a história (o ramo é partilhado e não faço push com force).
- `217549cb7154f0dfde42bcc948085fec662b9c72`, «limpeza dos 9 caminhos do PC — Sonda»: só os 4 ficheiros. Passam a usar um
  caminho **relativo ao próprio script**, `CASA=$(cd "$(dirname "$0")/../../../.." && pwd)` (provas/<volta>/ferramentas →
  pasta-mãe do clone). O Godot fica em `$GODOT_EXE`, porque está fora do clone e não há caminho relativo possível.

| Ficheiro:linha (`df052e7`) | Antes (forma) | Depois (`217549c`) |
|---|---|---|
| `corrida.sh:3` | `S=<casa-gitbash>/_scripts-fu1v6` (3) | `S=$CASA/_scripts-fu1v6` |
| `corrida.sh:4` | `cd <casa-gitbash>/repo/rascunhos/servidor` (3) | `cd $CASA/repo/rascunhos/servidor` |
| `lote2b.sh:3` | `S=`, `F=`, `M=` em `<casa-gitbash>/…` (3) | `$CASA/…` |
| `lote2b.sh:4` | `-File "<casa-windows>\_scripts-fu1v6\orcamento.ps1"` (2) | `-File "$(cygpath -w "$CASA")\_scripts-fu1v6\orcamento.ps1"` |
| `lote3b.sh:2` | `S=<casa-gitbash>/…; G=<godot no PC>` (3) | `S=$CASA/_scripts-fu1v6; G=${GODOT_EXE:?…}` |
| `lote3b.sh:3` | `-File "<casa-windows>\…\orcamento.ps1"` (2) | `$(cygpath -w "$CASA")\…` |
| `lote3b.sh:5` | `cd <casa-gitbash>/repo` (3) | `cd $CASA/repo` |
| `lote3b.sh:6` | `"<casa-windows-barra>/_scripts-fu1v6/prova-web-$d"` (1) | `"$(cygpath -m "$CASA")/_scripts-fu1v6/prova-web-$d"` |
| `seis.sh:2` | `S=`, `F=` em `<casa-gitbash>/…` (3) | `$CASA/…` |

**Procura (ponto 2 da emenda):** `ferramentas/procura.py` procura «<utilizador>», `C:\`+`Users` e `/c/`+`Users` (nas duas
barras) em todos os ficheiros seguidos, mais o índice, e compara com o `96fd1d6`. Antes dos commits desta volta deu
336 linhas agora contra 335 na base: 1 nova, que era o `EMENDA.md` (redigido a seguir). Na sede inteira, a seguir:
**0 ficheiros**. A contagem final, no commit das provas, está no § 6. Os originais com caminhos (a ordem, a emenda, o
lançador e o log) ficam fora do repositório, em `.git/info/exclude`.

## 6. Fecho da volta 7 (errata e secção nova, 04/12/2026, conta 1 (Opus 5.5), ordem `ORDEM-FECHO.md`)

*Assinado no fecho, depois do NÃO APROVADO 928 (1 FALHA: a entrega não estava no repositório). Nada acima foi apagado;
a única linha mudada é a das esperas no § 2, marcada como corrigida. Nenhuma corrida foi refeita.*

**Errata das esperas (§ 2).** As esperas fixas que restam no `prova-web.mjs` do código final (`0d9f52b`) estão nas linhas
**422** (1 200 ms), **425** (800 ms, a que faltava na lista), **448** (1 500 ms) e **655** (1 500 ms). As linhas citadas
antes (`:393`, `:419`, `:626`) estavam erradas. Todas ficam depois da porta (ecrã do Mestre).

**Sonda de privacidade — contagem final.** **347 ocorrências no total / 347 na base de 348 / 0 novas.** (A entrada da base
que já não existe é só informada pela Sonda; não é falha.)
- Run da Sonda na ponta `217549cb7154f0dfde42bcc948085fec662b9c72`: **47381871241 — success**.
- Run da Sonda na ponta nova, `ba5325e5bd9f0724902f2648c5e207fd9f282b8a` (o commit das provas e do papel): **47461325822 — success**. Na mesma ponta, «Testes dos rascunhos» 47461325864 success; «Aparelhos (F2)» 47461326081 com 17 de 18 check-runs success e o `web-grelha` ainda a correr às 03:18 UTC de 05/12 (o job leva ~4,5 h no SwiftShader; no `217549c` foram 4 h 32 min). 0 check-runs em falha.
- Este parágrafo vai num segundo commit de papel, por cima do `ba5325e`; o run da Sonda desse commit fica no `ESTADO.md` da sede e no relatório final.

**O que entra no commit das provas e do papel:** as 92 provas que estavam staged (`ci/`, `f2-guarda/`, `suites/`,
`ferramentas/`, `orcamento.log`), o `ESTADO.md`, este `ESTADO-FINAL-FU1-VOLTA7.md`, o `EMENDA.md` e o `ORDEM-FECHO.md`
(cópia redigida da ordem de fecho). Os originais com caminhos do PC (a ordem de fecho, o lançador e o log desta sessão)
ficam em `.git/info/exclude`, como os da volta.
