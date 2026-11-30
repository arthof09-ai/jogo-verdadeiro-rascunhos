# ESTADO — ECRÃ DO MESTRE: FU-1 VOLTA 5 (pormenor, passo a passo)

Conta 2 (Opus 5.5), PC do cunhado, `fable/integracao-50`, 30/11/2026, início às 16:06 (hora do PC, lançador
`lanca-fu1v5.cmd`). Uma só sessão neste clone: nos 60 min antes do arranque só mudaram o lançador, o log dele e a
ordem (`find -mmin -60`). **Base: `145ed9b`**, conferida com `git rev-parse HEAD` e `git ls-remote origin` (o ref
remoto local estava velho em `f00be55`; o remoto já estava em `145ed9b`, igual ao HEAD). A ordem está em `ORDEM.md`
(cópia, com o caminho do PC redigido).

## Passo 0 — as corridas intermédias da volta 4 (FU-3 b)

A ordem diz que o «35,55» e o «18 e 8 medidas» do ESTADO-FINAL da volta 4 «não têm ficheiro sobrevivente». **Têm:**
as corridas intermédias foram escritas por cima *dentro do repo* (`f2-guarda/final-*`), mas a pasta de trabalho da
volta 4, fora do repo (`<casa>/fable-mapa/_scripts-fu1v4/`), guardou-as com outros nomes. Copiei-as sem mudança para
`volta4-intermedias/` (o `prova-web.json` e a saída da consola de cada uma; SHA-256 e hora de escrita em
`volta4-intermedias/origem-sha256-e-horas.txt`):

| Corrida (hora do PC) | O que prova |
|---|---|
| `prova-web-t1-gpu` (08:06:59) | o **35,55**: «Lobo de Bancada 1 (Lobo 1)» (0; 35,55) nos 2 estados de cartão em retrato (era o Lobo, não a Arqueira); 8 falhas (a guarda ainda sem a cedência acertada) |
| `prova-web-t2-gpu` (08:10:15) | o Lobo (0; 39,02) em retrato; 21 falhas (a pinça a meio da bateria — o passo 1 da volta 4) |
| `prova-web-t3-gpu` (08:13:45) | a Arqueira (0; 42,37), 7 medidas a meio da pinça, 0 falhas |
| `prova-web-final-swiftshader` (08:24:28) | as **18** medidas a meio da pinça (tecto de 45 s), 0 falhas |
| `prova-web-final-gpu` (08:27:23) | as **8** medidas a meio da pinça (tecto de 45 s), 0 falhas |

Daqui para a frente, nesta volta, cada corrida cujo número entre no ESTADO-FINAL fica guardada nas provas com nome
próprio (nada escrito por cima).
