# Aparelhos (F2) — o job `web-chromium`: diagnóstico e correcção (08–09/12/2026)

## 1. O sintoma, medido de novo

A ordem dizia: «falha SÓ no job `web-chromium`, há semanas; 19–39 min; cheira a espera/timeout». A medida pela API
(`dados/web-chromium-historico-runs.txt`, 60 runs do ramo `fable/integracao-50`, 30/11 a 08/12) corrige o quadro:

- **Não é «sempre» nem «há semanas».** A falha é intermitente: 7 vermelhos de 06/12 15:53 a 08/12 09:27
  (runs 47669706083, 47670222076, 47975062636, 47975248994, 47994866048, 48022339273, 48029542848) entre ~70 runs; os
  outros web-chromium desses dias são verdes (a tabela tem o resultado do job, não só o do run). Os runs vermelhos de
  30/11 e 06/12 14:42 têm outras assinaturas (a porta HTML; a câmara livre) e não são deste problema.
- **A duração não é o sintoma.** Os web-chromium VERDES levam o mesmo tempo (20–40 min): é o custo normal do Godot no
  Chromium sem GPU (SwiftShader). O job falha no fim dos ~34 min do passo 5, não por timeout do job (tecto 75 min).
- **A assinatura é sempre a mesma, nos 7:**
  `Mestre, cartões: a fase dos cartões parou: a consola não mostrou /^mestre: ecra retrato .* cartao=desgraca .*escolha=fechada/ em 15 s`
  — o passo «tocar em «Voltar» na lista do «Escolher outra», em retrato, e esperar a medida do cartão de desgraça com a
  lista fechada». Os passos 6 e 7 chumbam a seguir só porque leem o relatório com essa falha.

## 2. O que se mediu (e o que se excluiu)

1. **Logs do CI** (`dados/voltar-intervalos-logs-ci.txt`): nos verdes e nos vermelhos a lista rola da mesma maneira
   (`VoltarEscolha` 635 → 627 → 619 → 618, um `touchMove` de 8 px CSS por quadro); nos vermelhos, depois da posição
   final, a consola não diz mais nada até ao fim (`dados/consola-run-48029542848-fim.json`). Sozinho, isto não separa
   «o toque perdeu-se» de «o fecho chegou tarde».
2. **Reprodução local** (o export web do CI, `prova-web.mjs` neste PC, com o registador de entrada
   `diagnostico/diag_entrada.gd` num `.pck` de diagnóstico — o `index.wasm` é o do CI): o toque chega sempre ao
   botão (`botao_down` → `botao_pressed VoltarEscolha`), também colado ao fim de um arrasto. Neste PC a falha NÃO se
   reproduziu: nem com `Emulation.setCPUThrottlingRate` 6× e 40× (abranda o renderer, não o SwiftShader, que corre no
   processo da GPU), nem com todo o Chrome preso a 1 núcleo (`diagnostico/prender-chrome.ps1`: quadros de 5–14 s, e
   mesmo assim o fecho veio 4,4 s depois do toque). O PC é rápido demais na parte que conta.
3. **Diagnóstico no próprio CI** — ramo à parte `diag/aparelhos-webchromium` (commit 819e20a, remendo em
   `diagnostico/ramo-diagnostico-819e20a.patch`; nunca entrou na `integracao-50`): a mesma prova com a hora de cada
   toque, a latência «fim do gesto → 1.ª medida do estado» em todos os estados (a espera alargada a 120 s para medir em
   vez de chumbar) e o rasto de entrada do Godot (`diag_entrada.gd` como autoload). 11 runs do «Aparelhos (F2)» nesse
   ramo (1 por push + 10 por `workflow_dispatch`; cancelados logo depois do web-chromium). Tabela:
   `dados/tabela-11-runs-diagnostico.txt` (gerada por `diagnostico/analisa-diag.sh`).

| | 11 de 11 runs |
|---|---|
| o toque no «Voltar» chega ao botão (`botao_down`, quadro f) | 11 |
| o botão dispara (`botao_pressed`, 2–3 quadros depois) | 11 |
| fim do gesto → medida com a lista fechada | 0,0 · 1,2 · 4,5 · 8,3 · 9,7 · 10,6 · 11,2 · 12,6 · 13,2 · 13,3 · **18,4 s** |
| passa dos 15 s (= o chumbo do CI) | **1** (job 147938255356) |

No job 147938255356 (`dados/job-147938255356-voltar-18s.txt`): toque às 2046,5 s; `botao_down VoltarEscolha` no
quadro 776 (2050,2 s); `botao_pressed` no quadro 778 (2055,4 s); a medida com `escolha=fechada` só às 2073,8 s —
**18,4 s** depois do fim do gesto. Com a prova da `integracao-50` (15 s) este run tinha chumbado com a mensagem exacta dos
7 vermelhos. 1 em 11 ≈ 9 %, a taxa dos vermelhos de 06–08/12 (7 em ~70).

Em 8 dos 11 runs o fecho do «Escolher outra» em retrato é a transição MAIS LENTA da bateria toda (coluna «maior latência»
da tabela); nos outros 3 a maior é um cartão em paisagem, com 4,1 a 8,5 s.

## 3. A causa

`prova-web.mjs`, `medirDepois`: depois de cada gesto, `esperarConsola(reMedida, 15000, d)` — 15 s fixos para a 1.ª
medida do novo estado. No runner do GitHub o Godot no SwiftShader faz quadros de 2 a 6 s nesta fase. Fechar a lista do
«Escolher outra» em retrato custa vários quadros antes de a medida sair: o `pressed` (quadro do touchEnd) →
`_fechar_escolha` → o relayout em dois passes (`_ao_redimensionar` e a segunda passagem por `call_deferred`, mestre.gd
~1727) → o temporizador de 0,5 s de `_imprimir_medida` (mestre.gd 1733–1735) → o quadro em que a medida se imprime.
Medido: 0 a 18,4 s; a cauda passa dos 15 s em ~1 run em 10. **O toque não se perde e o jogo não falha; a espera da
prova é curta para o renderizador por software.**

- **Porque só este job:** é o único com o Godot no SwiftShader E a fase dos cartões com uma espera fixa por estado. A
  `web-grelha` não passa pelos cartões e as esperas dela já são de 60 s (`prova-web.mjs`, `esperarConsola(…, 60000, …)`);
  `windows`/`android`/`rede-3-bots`/`qr` não medem o ecrã do Mestre.
- **Porque 19–39 min:** é a duração normal do job (verdes e vermelhos iguais); a falha só acontece no fim da fase dos
  cartões, ~34 min depois do início do passo.
- **Porque desde 06/12:** nenhum commit mudou `prova-web.mjs` nem o ecrã do Mestre entre o último verde sem esta falha
  e a 1.ª (4a868e6 de 04/12 é o último toque na prova antes); a variação é da velocidade do runner — a cauda já estava
  perto dos 15 s (verdes com o fecho 13–14 s depois).

## 4. A correcção (commit 3a6f75a, só código)

`rascunhos/servidor/aparelhos/prova-web.mjs`: `ESPERA_1A_MEDIDA_MS = 60000` na espera da 1.ª medida de cada estado
(era 15000), como as esperas da grelha. O critério não muda: o estado tem de chegar, medir-se ASSENTE e cumprir tudo o
que já cumpria; só o tempo dado ao renderizador por software. Cada estado passa a guardar `primeiraMedidaMs` no relatório
(`prova-web.json`) — a próxima vez que a cauda crescer vê-se nos artefactos, sem ramo de diagnóstico. Margem: 18,4 s
medidos contra 60 s; o custo só existe quando o ecrã está lento (o tecto de 75 min do job não precisa de mudar).

## 5. Remendos ao workflow

**Nenhum.** A causa está no código da prova; o `f2-aparelhos.yml` fica como está (o tecto de 75 min chega: a duração
não muda). Não há nada para o coordenador aplicar com a credencial `workflow`.

## 6. Como reproduzir a prova

- Ver a causa nos logs do CI: aplicar `diagnostico/ramo-diagnostico-819e20a.patch` num ramo à parte, empurrar e correr o
  «Aparelhos (F2)» algumas vezes (`gh workflow run "Aparelhos (F2)" --ref <ramo>`); `diagnostico/analisa-diag.sh` sobre
  os logs do web-chromium (`ci-<job>.txt`, sem as cores ANSI) dá a tabela. Cada run mostra o toque, a pressão, o
  `pressed` e a latência; ~1 em 10 passa dos 15 s.
- Num PC: `PROVA_DIAG=1 node aparelhos/prova-web.mjs --estatica=<export web do CI> --saida=<pasta>` com o remendo
  aplicado dá o rasto de entrada e as latências; o PC não chega à cauda do runner (ver §2.2).

## 7. Notas à margem (não tratadas aqui)

- Neste PC (SwiftShader, sem a GPU, e CPU rápida), a prova local chumbou na pinça em retrato («65.82 px CSS fora»; «0 medidas
  a meio da pinça») — só no PC, o CI passa. Fica registado, não investigado.
- O ramo `diag/aparelhos-webchromium` ficou no remoto (só diagnóstico; os runs dele foram cancelados depois do
  web-chromium; o «Testes» chumba lá por causa do ficheiro de diagnóstico, que o manifesto e a retoma não conhecem). Pode
  apagar-se.
