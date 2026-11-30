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
  da câmara ou ficam atrás dos controlos (o olhar roda 0,0045 rad por px arrastado, `camara_livre.gd`); só «10 a 20 px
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

## Passo 2 — provas no código final (cliente, guarda e CI de `a5da338`; listas `e69df86`)

Export final: `<casa>/fable-mapa/build-ecra-mestre-fu1v5-final/web`, `index.pck`
`9f2ba0dcd0d6e371675b7011cb885b542e15a60ef73fbf1a54b3d9456a95e367` — igual byte a byte ao do export `-i1` do passo 1.

**Guarda web** (`f2-guarda/<corrida>/`: `prova-web.json`, a consola, `nomes-por-estado.txt` e as fotos; o passo do CI
em `f2-guarda/passo-ci-*.txt`, extraído do workflow com `ferramentas/extrair-passo-ci.py` e corrido com `node -e`,
como no CI):

| Corrida | Resultado | Passo do CI |
|---|---|---|
| `final-swiftshader` | **PROVA WEB OK**, 33 medidas, todas `assente=sim` e `fora` 0; pinça 17 medidas a meio, maior `fora` a meio 0 | exit=0 |
| `final-gpu-1` | PROVA WEB FALHOU (1): **«na arena, a porta HTML saiu da frente»** — a verificação da jogadora (espera fixa de 4 s depois do `ROOM_SNAPSHOT`), não o ecrã do Mestre; todas as do Mestre ok; pinça 7 | exit=0 (o passo do Mestre só conta as falhas do Mestre) |
| `final-gpu-2` (a mesma, repetida) | **PROVA WEB OK**, 33 medidas, pinça 7 | exit=0 |

Nas três: «câmara livre (abas escondidas)» em retrato 2/3 à vista, 1 colado, o Espadachim (lugar «Espadachim de
Bancada») (0,00; 51,10); em paisagem 2/3 à vista e 2/3 colados (as duas «Arqueira de Bancada»: a Arqueira e a
Batedora), o Espadachim escondido com o indicador. Nos 3 estados de cartão em retrato o descolado é a Arqueira (lugar
«Arqueira de Bancada»), (0,00; 42,36–42,37). Só 2 das 33 medidas têm 0 nomes à vista: as câmaras livres com as abas
visíveis. As fotos `web-08b` / `web-12b` mostram-no.

**A mutação l1 — só na câmara livre, cada nome empurrado 8 px da letra para o lado** (`mutacoes/l1-…diff`,
`ferramentas/mutar-l1.py`; aplicada na cópia de trabalho, exportada e reposta: `git diff` vazio):

| | Cliente | Guarda | Resultado | Passo do CI |
|---|---|---|---|---|
| a guarda nova morde | `a5da338` + l1 (`9df09b59…`) | `a5da338` | PROVA WEB FALHOU (5): 4 do Mestre, **só nos dois «câmara livre (abas escondidas)»** (retrato: 0 colados, descolados de lado 2,33 px; paisagem: 0 de 2 colados) + a porta da arena | **exit=1** |
| a guarda velha não via | `145ed9b` + l1 (`390c3163…`) | `145ed9b` | PROVA WEB FALHOU (1): só a porta da arena; o Mestre passa todo («câmara livre: 0 colados de 0 à vista») | **exit=0** |
| teste sem cabeça | `a5da338` + l1 | — | 851/855: apanha-a pelo `fora` (o Lobo empurrado passa da borda em «abas escondidas, câmara livre», 1,58 e 1,00 px), não pelos colados | — |

O primeiro export da base com a l1 foi feito num worktree e saiu com 88 MB (os recursos que não estão no git não vão
num worktree); deitei-o fora e refi-o na cópia principal (`mestre.gd` de `145ed9b` posto e reposto), 228 MB.

**Achado (fora desta ordem):** a verificação da jogadora «na arena, a porta HTML saiu da frente» falhou em 3 das 6
corridas da guarda desta volta no PC (`final-gpu-1`, `mutado-l1-gpu`, `guarda145ed9b-mutado-l1-gpu`); passou nas
outras 3 (`i1-gpu`, `final-swiftshader`, `final-gpu-2`). *(Corrigido: o commit 4511a06 dizia «3 das 7» e contava a `i1` duas vezes.)* É a mesma verificação que chumbou o
`0a3e846` da paisagem. Não lhe toquei.

**Suites** (`suites/`, HEAD `e69df86` na 1.ª linha, 0 ficheiros seguidos mudados em `rascunhos/cliente` e `servidor`,
`exit=` na última): ecra_mestre_retrato **855/855**, rodar_testes 333/333, pecas_mestre 337/337, abrir_mestre 67/67,
medir_mestre «0 falha(s), 0 sem medida», aparelhos_f2 46/46, hud_acoes 70/70, caixa_jogadora 70/70, caixa_janela
123/123, camera_segue 22/22, canário 10/10, abrir_scripts 118 scripts 0 falhas, medir_painel_config «0 falha(s)»,
abrir_clareira 22/22, servidor 459/459. Todas exit=0. A cedência no teste (`suites/cedencia-no-teste.txt`, agora com
o id de cada descolado): 21 de 30 estados, 43 nomes, maior desvio 179,71 px CSS, **maior subida dy −32,77** (o Lobo,
«abas escondidas, câmara livre») — os mesmos números da volta 4 (o arranjo não mudou).

## Passo 3 — erratas da volta 4 (FU-3 a, b, c, d)

Nos papéis da volta 4, marcadas «Errata, FU-1 volta 5»: (a) a frase da cedência no ESTADO-FINAL completa com a subida
por cima das caixas (`_subir`, dy até −32,77); (b) as fontes do 35,55 e do 18/8 apontam para `volta4-intermedias/`
(e o «numa delas era o Lobo» passa a duas: t1 35,55 e t2 39,02); (c) a pinça do 6,11: 4 janelas com medidas + 1 sem
medidas; (d) no ESTADO.md, a mensagem do `e6b8079` não cita o run `46365980101` nem o `989436e`.
