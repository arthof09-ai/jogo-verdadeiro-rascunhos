# ESTADO-FINAL — ECRÃ DO MESTRE: FU-1 VOLTA 5 — FEITA

Executor: conta 2 (Opus 5.5), PC do cunhado, `fable/integracao-50`, 30/11/2026, das 16:06 às ~17:15 (hora do PC). Uma
só sessão neste clone. Responde à sentença da volta 4 (PASSA 973/1000, APROVADO COM RESSALVAS), follow-ups 1–3. Não
toquei no FU6 (é da PAISAGEM-VOLTA2), nas abas em paisagem (FU-7, do Mestre), na escolha de desenho da cedência (FU-4,
do Mestre) nem no ensaio no celular (FU-5). Pormenor de cada passo: `ESTADO.md`.

**Base:** `145ed9b`, conferida com `git rev-parse HEAD` e `git ls-remote`. **Código final: `a5da338`** (listas em
`e69df86`). Os commits seguintes só trazem provas e papéis. Export final:
`<casa>/fable-mapa/build-ecra-mestre-fu1v5-final/web`, `index.pck`
`9f2ba0dcd0d6e371675b7011cb885b542e15a60ef73fbf1a54b3d9456a95e367`.

**Nenhuma mecânica mudou.** Mudaram a medida do ecrã do Mestre (`mestre.gd`: o id da figura), o teste dele, a prova
web e o passo do CI.

## O que a ordem pedia, e o que está feito

| # | Pedido | Feito | Prova |
|---|---|---|---|
| 1 | FU-1: nomes à vista na câmara livre da guarda web | A guarda e o CI medem, nas duas geometrias, **«câmara livre (abas escondidas)»** (o estado da foto 08d) e «de volta às abas escondidas». Paisagem: **2 de 3 à vista, os 2 colados**, exige-se ≥ 2 à vista e todos colados. Retrato: **2 de 3 à vista, 1 colado**, exige-se ≥ 2 à vista, ≥ 1 colado e cada descolado só a descer. **Morde:** a mutação l1 (só na câmara livre) chumba a guarda nova (passo do CI exit=1) e passa na de `145ed9b` (exit=0) | `f2-guarda/`, `experiencias-camara-livre/`, `mutacoes/` |
| 2 | FU-2: cada descolado identificado pela figura | O id da figura em cada descolado e em cada escondido, na medida, na consola, no teste (+30 verificações, **855/855**), na guarda e no CI; o relatório diz quem é cada id (nome, ficha, casa, lugar). Nomes de bancada **não mudados** (é a palavra do Mestre) | `suites/ecra_mestre_retrato.log`, `f2-guarda/*/nomes-por-estado.txt` |
| 3a | A frase da cedência com a subida | Errata no ESTADO-FINAL da volta 4: o nome também sobe por cima das caixas (`_subir`), **dy até −32,77 px CSS** | `suites/cedencia-no-teste.txt` |
| 3b | Guardar os JSONs intermédios | **Existiam**, fora do repo (`_scripts-fu1v4`). Copiados sem mudança: o **35,55** (t1, o Lobo) e as **18 e 8** medidas a meio da pinça (tecto de 45 s). Nesta volta, cada corrida citada tem pasta própria (nada escrito por cima) | `volta4-intermedias/` |
| 3c | Pinça do 6,11: «4 janelas com medidas + 1 sem» | Errata no ESTADO e no ESTADO-FINAL da volta 4 (a janela 45,1–48,7 s tem 0 medidas; a foto 04d dá fora 0,0) | `../ordem-ecra-mestre-fu1-volta4/pinca-6-11/mestre-retrato/gestos.txt` |
| 3d | A frase do `989436e` | Errata no ESTADO.md da volta 4: a mensagem do `e6b8079` não cita o run `46365980101` nem o `989436e` | `git log -1 e6b8079` |

## FU-1 — a câmara livre com nomes à vista

**Porque não há um enquadramento «todos colados» em retrato.** Antes de mexer na guarda medi 23 variações do
enquadramento a partir da 08d de retrato: arrastos de 10 a 60 px nos quatro sentidos e a subida (segurar o «+» de
0,15 a 3,6 s) (`experiencias-camara-livre/*-resumo.txt`). Nenhuma dá mais de 1 nome à vista com todos colados. Com
os arrastos as figuras saem da câmara ou ficam atrás dos controlos. Com a subida, a câmara mantém o ângulo e as figuras
saem por cima. E a subida anda por tempo, por isso no CI não daria o mesmo que no PC. Ao nível do chão, em retrato, as
figuras ficam no horizonte, entre a fila «1× 2× 4×», o manípulo e o «+/−». Por isso a guarda mede o estado da 08d
(a ordem admite-o) com um critério que morde:

| Geometria | O estado | O que a guarda e o CI exigem |
|---|---|---|
| paisagem | 2/3 à vista, 2/3 colados, o Espadachim escondido com o indicador | ≥ 2 à vista, **todos colados** (sem cedência) |
| retrato | 2/3 à vista, 1 colado: o Espadachim desce **(0,00; 51,10) px CSS**, para baixo da fila «1× 2× 4×»; a Arqueira escondida atrás dela, com o indicador | ≥ 2 à vista, ≥ 1 colado, cada descolado **só a descer** (dx = 0, dy > 0) |

O mesmo nas 3 corridas do PC e no CI (`f2-guarda/final-*/nomes-por-estado.txt`, `ci/ci-e69df86/`). Fotos:
`f2-guarda/final-swiftshader/web-08b-…` e `web-12b-…`. Na de paisagem vêem-se as **duas** «Arqueira de Bancada»
coladas aos peões.

**Quantos nomes à vista em cada estado** (é o que faltava à frase «cada nome à vista colado em todos os 29 estados»
da volta 4). Os 33 estados medidos, iguais em SwiftShader, `--gpu` e no CI:

| Estados | Nomes à vista |
|---|---|
| retrato e paisagem: ao entrar, as 6 abas, abas escondidas, de volta às abas escondidas, abas visíveis outra vez, de volta à câmara do jogo (10 × 2) | 3 de 3, todos colados |
| **câmara livre (abas escondidas)**, retrato / paisagem | **2 de 3** (1 colado / 2 colados) |
| câmara livre com as abas visíveis, retrato / paisagem | **0 de 3** (3 escondidos com o indicador): aqui o «colados = à vista» continua a ser 0 = 0 |
| cartões em paisagem (Lobo posto, dados, desgraça, «Escolher outra») | 4 de 4, todos colados |
| cartões em retrato (os 3 da cedência) | 4 de 4, 3 colados, a Arqueira descolada (0,00; 42,36–42,37) |

Ou seja, na volta 4 eram 2 de 29 medidas com 0 nomes à vista. Agora são 2 de 33, e a câmara livre tem 2 medidas
com nomes à vista.

**A mutação l1 — a prova de que o estado novo apanha uma regressão no arranjo em câmara livre.** Só na câmara livre,
cada nome é empurrado 8 px da letra para o lado (`mutacoes/l1-camara-livre-nomes-empurrados.diff`; aplicada, exportada
e reposta byte a byte):

| Cliente + guarda | Prova web (`--gpu`) | Passo do CI |
|---|---|---|
| `a5da338` + l1, guarda nova | FALHOU (5): **4 do Mestre, todas nos dois «câmara livre (abas escondidas)»** (retrato: 0 colados, descolados de lado 2,33 px; paisagem: 0 de 2 colados) + 1 da porta da arena | **exit=1** |
| `145ed9b` + l1, guarda de `145ed9b` | FALHOU (1): só a porta da arena; **o Mestre passa todo** (câmara livre «0 colados de 0 à vista») | **exit=0** |

O teste sem cabeça apanha a l1 por outro lado (851/855): o empurrão leva o Lobo 1,58 / 1,00 px para fora da borda na
câmara livre. Não a apanha pelos colados (`mutacoes/l1-teste-sem-cabeca.log`).

## FU-2 — cada descolado e cada escondido pela figura

A consola dá `descolados=«nome»[id](dx,dy)…` e um campo novo, `escondidos=«nome»[id]…`. O id é o da figura na vista do
Mestre. O teste exige um id por descolado e por escondido, sem repetir (855/855). A guarda e o CI exigem-no em todos os
estados, e que cada id seja de uma figura da mesa. O relatório guarda `figuras`, com o nome, a ficha, a casa e o lugar
de cada id, tirados da vista do Mestre-bot. O que se ficou a saber com isto (as mesmas 3 corridas e o CI):

- Nos 3 estados de cartão em retrato, o nome descolado é o da **Arqueira** (lugar «Arqueira de Bancada», casa inicial
  11,4), não o da Batedora.
- Na 08d de retrato, a «Arqueira de Bancada» à vista é a **Batedora**. A Arqueira é a que está escondida atrás da fila
  «1× 2× 4×».

A Batedora leva a ficha da Arqueira e aparece como «Arqueira de Bancada» no ecrã do Mestre. Não lhe mudei o nome:
dar nomes de bancada distintos é decisão do Mestre.

## Guarda web (export final `9f2ba0dc…`, guarda de `a5da338`)

| Corrida | Resultado | Passo do CI |
|---|---|---|
| SwiftShader | **PROVA WEB OK**, 33 medidas, todas `assente=sim` e `fora` 0; pinça 17 medidas a meio, maior `fora` a meio 0 | **exit=0** |
| `--gpu` (1.ª) | FALHOU (1): «na arena, a porta HTML saiu da frente» (é a verificação da jogadora, não do Mestre); o Mestre passou todo; pinça 7 | exit=0 |
| `--gpu` (2.ª) | **PROVA WEB OK**, 33 medidas; pinça 7 | **exit=0** |

As duas corridas `--gpu` estão guardadas (`f2-guarda/final-gpu-1`, `-2`).

## Suites no PC (HEAD `e69df86` na 1.ª linha de cada log, `suites/`)

ecra_mestre_retrato **855/855**, rodar_testes 333/333, pecas_mestre 337/337, abrir_mestre 67/67, medir_mestre «0
falha(s), 0 sem medida», aparelhos_f2 46/46, hud_acoes 70/70, caixa_jogadora 70/70, caixa_janela 123/123,
camera_segue 22/22, canário 10/10, abrir_scripts 118 scripts 0 falhas, medir_painel_config «0 falha(s)»,
abrir_clareira 22/22, servidor 459/459. Todas com `exit=0`.

## CI (`arthof09-ai/jogo-verdadeiro-rascunhos`, `fable/integracao-50`, pela API)

| Commit | Testes dos rascunhos | Aparelhos (F2) | Sonda de privacidade |
|---|---|---|---|
| `62e3c53` passo 0 | `46492248657` success | `46492248417` success | `46492248435` success |
| **`e69df86`** passo 1 + listas (levou `a5da338`, o código final) | **`46495520483` success** | **`46495520474` success**: web-chromium (job `142120453284`) 19:29:58Z–19:53:39Z, «falhas do Mestre: []», 33 medidas, a câmara livre com nomes igual ao PC, pinça 12 medidas a meio com `fora` 0, maior espera pelo ecrã assente 45,8 s | **`46495520633` success** |

`e69df86`: **17/17 check-runs `success`** (`ci/check-runs-e69df86.tsv`). O relatório e as linhas do passo do Mestre no
log estão em `ci/ci-e69df86/`. O passo do CI corrido no PC sobre o relatório do CI dá exit=0. Os commits seguintes
(`4511a06`, `f1ad0e5` e o deste ficheiro) só trazem provas e papéis. Um commit não pode citar o próprio CI.

## Achado (fora desta ordem)

A verificação da jogadora «na arena, a porta HTML saiu da frente» falhou em **3 das 6** corridas da guarda desta volta
no PC: `final-gpu-1`, `mutado-l1-gpu` e `guarda145ed9b-mutado-l1-gpu`. Passou em `i1-gpu`, `final-swiftshader` e
`final-gpu-2`. É uma espera fixa de 4 s depois do `ROOM_SNAPSHOT`, a mesma verificação que chumbou o `0a3e846` da
paisagem. Não toca no ecrã do Mestre, e no CI passou. Não lhe toquei.

## Para a conferência

1. **Só emulação** (Chromium com o celular emulado). O ensaio no celular real continua por fazer (FU-5).
2. A câmara livre com as abas visíveis continua a dar 0 nomes à vista (3 escondidos com o indicador). O que a guarda
   ganhou foi a câmara livre com as abas escondidas.
3. Em retrato, a câmara livre fica na cedência «para baixo de uma caixa». Se o Mestre recusar a cedência (FU-4), o
   critério de retrato passa a ser o de paisagem.
4. A mesa de prova desta volta (`servir-mesa.mjs`, porta 8599) foi parada no fim. Os exports ficam em `<casa>/fable-mapa/`:
   `build-ecra-mestre-fu1v5-i1`, `-final`, `-mutado-l1` e `build-ecra-mestre-fu1v5-base-145ed9b-mutado-l1`.
