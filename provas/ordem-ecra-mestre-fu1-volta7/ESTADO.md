# ESTADO — ECRÃ DO MESTRE, FU-1 VOLTA 7 (a porta da jogadora)

Executor: conta 2 (Opus 5.5), sessão de 04/12/2026 a partir das 09:43. Base `df052e7` (= origin, conferido com ls-remote).

## Etapa 1 — achar a espera (09:45)
- A espera fixa de 4 s **já não existe** na base: vivia em `rascunhos/servidor/aparelhos/prova-web.mjs:111` no `96fd1d6`
  (`await new Promise((r) => setTimeout(r, 4000));` logo a seguir a `p.esperarConsola(/^rede: ROOM_SNAPSHOT seq=/, 30000)`).
  Saiu no `d6a57fd` (volta 6, FU-7): espera pela porta assente, tecto 60 s (`prova-web.mjs:111–135` no `df052e7`).
- As 3 falhas que a ordem cita (final-gpu-1, mutado-l1-gpu, guarda145ed9b-mutado-l1-gpu) são corridas da **volta 5**.
  Na volta 6 a porta assentou 6/6 + mutado + CI.
- Ainda havia esperas fixas no caminho da porta, ANTES do toque: 1,5 s depois do 2.º «pronto» e 0,8 s depois de pôr o
  celular (jogadora), e 1,5 s depois de «entrada: lobby ligado» (Mestre). Se a porta não estivesse à vista nesse momento,
  `tocar` dava a excepção «a porta não mostra…».

## Etapa 2 — trocar (09:50) — commit `4a868e6`
- `portaPronta(desde, sel, nome)`: a porta fica pronta quando se cumprem as três condições: «entrada: lobby ligado» na consola, a classe `entrada-visivel` no `<html>`, e o
  botão à vista com a caixa parada 500 ms seguidos. Tecto de 30 s; se o tecto chega, é FALHA com a razão. O tempo fica em `resultados.portaPronta`.
- Ensaio `ensaio-gpu-1` (não conta): PROVA WEB OK, passo do CI exit=0; porta pronta em 0,56/0,57/0,59 s; porta escondida a 10,09 s
  e assente com 11,61 s de espera.

## Etapa 2b — CI e privacidade (10:00–10:40)
- O `df052e7` (base) tinha a **sonda de privacidade vermelha** (run 47332014598): 9 linhas com caminhos do PC em 4
  ferramentas da volta 6. Redigidas para `$CASA`/`$GODOT_EXE` no `3ad420d` (papel); a sonda fica verde no `3ad420d` e no `0d9f52b`.
- O `retoma-pc` (Testes dos rascunhos) chumbou o `4a868e6`/`3ad420d`: esqueci-me de refazer as listas da retoma depois de mudar o
  `prova-web.mjs`. Refeitas no `0d9f52b` (código: `MANIFESTO-SHA256.txt` + `retoma-i0004/depois.txt`, 1 linha cada); os Testes dos rascunhos ficam verdes.

## Etapa 3 — as 7 corridas (`_scripts-fu1v7/lote.sh`, orçamento antes de cada uma)
- final-gpu-1 (09:48, `--grelha`) e final-swiftshader-1 (09:58, `--grelha`): PROVA WEB OK, passo do CI exit=0 e grelha exit=0,
  porta PASSOU, «falhas do Mestre: []».
- 11:32: **PAUSA** (gta_sa + obs64 abertos: regra da casa). Nenhuma corrida ficou a meio. O lote foi morto em pausa às 11:48, quando chegou
  ao limite da tarefa; relançado com as 5 que faltam (`lote-r.sh`), também à espera do orçamento.

## Etapa 4 — as 5 corridas que faltavam e o fecho do papel (13:29–14:40)
- final-swiftshader-2, final-gpu-3, final-gpu-4, final-gpu-2 e mutado-l1-gpu: todas a porta PASSOU; o mutado dá exit=1 com as
  6 falhas do Mestre (as mesmas 6 cadeias). Contagem e tabela no `ESTADO-FINAL-FU1-VOLTA7.md` § 3.

## Fecho (04/12/2026, a partir das 22:24, conta 1, ordem `ORDEM-FECHO.md`)
- Conferência da volta 7: NÃO APROVADO 928, 1 FALHA — as provas e o ESTADO-FINAL estavam só no clone. Nenhuma corrida refeita.
- ESTADO-FINAL: linhas das esperas corrigidas (422/425/448/655) e § 6 novo (errata + Sonda 347/347 na base de 348, 0 novas;
  run 47381871241 success na ponta `217549cb7154f0dfde42bcc948085fec662b9c72`).
- Sonda corrida em local sobre a árvore do índice (`git checkout-index`) antes do commit: 347 / 347 na base de 348 / 0 novas, exit=0.
- Commit das provas e do papel (sem código): 92 provas + `ESTADO.md` + `ESTADO-FINAL-FU1-VOLTA7.md` + `EMENDA.md` + `ORDEM-FECHO.md`.
- Empurrado `ba5325e5bd9f0724902f2648c5e207fd9f282b8a` (96 ficheiros, só a sede). Árvore pela API: 97 ficheiros na pasta
  (EMENDA, ESTADO, ESTADO-FINAL, ORDEM, ORDEM-FECHO, orcamento.log, ci 4, f2-guarda 61, ferramentas 10, suites 16).
  `git status` da sede: 0 linhas. CI: Sonda 47461325822 success; Testes dos rascunhos 47461325864 success; Aparelhos (F2)
  47461326081: 17/18 success, `web-grelha` a correr (~4,5 h); 0 em falha.
- Segundo commit de papel (este parágrafo e o run da Sonda no § 6): o SHA e o run da Sonda dele vão no relatório final.
