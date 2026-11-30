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

## Passo 1 — código (FU-1 e FU-2)

### FU-1: a câmara livre com nomes à vista

**Medi antes de escolher.** Com o export final da volta 4 (`f61a754a…`, `--gpu`, mesa de prova na porta 8599), o
roteiro da foto 08d (entrar na câmara livre com as abas escondidas) e, a partir daí, 23 variações do enquadramento:
arrastos de 60 px nos 4 sentidos, arrastos pequenos (10 a 30 px), e segurar o «+» (subir) de 0,15 a 3,6 s
(`experiencias-camara-livre/*-resumo.txt`, o roteiro e o log de cada uma). Resultado:

- **Paisagem, 08d:** 2 de 3 nomes à vista, **os 2 colados**, 1 escondido com o indicador.
- **Retrato, 08d:** 2 de 3 à vista, **1 colado**: o nome da figura do meio cruzaria a fila «1× 2× 4×» e desce para
  baixo dela, (0,00; 51,10) px CSS (a cedência «para baixo de uma caixa», declarada na volta 4); o 3.º peão está por
  trás dessa fila (escondido, com o indicador). Ver `experiencias-camara-livre/08d-retrato.png`.
- **Nenhuma variação em retrato dá nomes à vista todos colados com mais de 1 nome**: com os arrastos as figuras saem
  da câmara ou ficam atrás dos controlos (o olhar é 0,0045 rad por px real — 10 px CSS já são 7,7°); só «10 a 20 px
  para cima» dá 1 de 3 à vista e colado. Subir não ajuda: a câmara mantém o ângulo e as figuras sobem no ecrã até
  sair; e subir anda por tempo (3 u/s), o que no CI (poucos quadros por segundo) não é igual ao PC.

**O que a guarda faz agora** (`prova-web.mjs`, `LIVRE_COM_NOMES`; o mesmo no passo do CI): nas duas geometrias, depois
de «abas escondidas (câmara do jogo)», toca em «Entrar» e mede **«câmara livre (abas escondidas)»** (o estado da 08d;
fotos `web-08b` / `web-12b`), e depois «Voltar» e mede **«de volta às abas escondidas»** (todos à vista e colados). A
bateria de cada geometria passa de 10 para 12 estados (o total de medidas de 29 para **33**). No estado novo:

| Geometria | Exige-se |
|---|---|
| paisagem | ≥ 2 nomes à vista e **todos colados** (sem cedência) |
| retrato | ≥ 2 à vista, ≥ 1 colado, e cada descolado **só a descer** (dx = 0, dy > 0: para baixo de uma caixa) |

Os dois estados de câmara livre com as abas visíveis continuam medidos (0 de 3 à vista, 3 escondidos com o
indicador). O passo do CI imprime agora, por estado, quantos nomes à vista e colados houve.

### FU-2: cada descolado e cada escondido identificado pela figura

- `mestre.gd`: `_desvio_css` leva o id da figura (a chave de `_arena._nos`, o id da vista do Mestre); a medida ganha
  `escondidos_id` ({nome, id}). Na consola: `descolados=«nome»[id](dx,dy)…` e um campo novo
  `escondidos=nenhum|«nome»[id]…`.
- Teste sem cabeça (`_descolados_medidos`): em cada estado com nomes, cada descolado e cada escondido tem um id não
  vazio, sem repetir, e há um id por escondido. +30 verificações: **855/855**.
- Guarda web: lê os ids (sem o id, o campo não se lê: fail-closed), exige-os em todos os estados, e põe no relatório
  `figuras` — quem é cada id, da vista do Mestre-bot: nome, ficha, casa e **lugar** (a jogadora cuja casa inicial é a
  da figura). O passo do CI exige que cada id seja de uma figura desse mapa.
- **Não mudei nomes.** A Batedora leva a ficha da Arqueira e chama-se «Arqueira de Bancada» no ecrã do Mestre; dar
  nomes de bancada distintos é decisão do Mestre (a ordem).

**Primeira corrida** (export `build-ecra-mestre-fu1v5-i1`, `index.pck` `9f2ba0dc…`, `--gpu`): PROVA WEB OK, 33
medidas, e o passo do CI exit=0. Já se vê o que o texto não dizia: nos cartões em retrato o descolado é a **Arqueira
de verdade** (lugar «Arqueira de Bancada», casa inicial 11,4), e na 08d de retrato a «Arqueira de Bancada» à vista
é a **Batedora** — a Arqueira é a que está escondida atrás da fila «1× 2× 4×». As provas finais vão no passo 2.
