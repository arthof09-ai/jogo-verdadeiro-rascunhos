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

## Etapa 3 — as 7 corridas (lançadas 09:55, `_scripts-fu1v7/lote.sh`, orçamento antes de cada uma)
(em curso)
