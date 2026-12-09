# Volta de Código 8, item 1: o contraste de noite em TODAS as fases da lua e nos crepúsculos

Conta 1, 2026-12-08/09. Refaz o item 3 da Volta 5 (sentença da conferência: FALHA, porque só se mediu às 22 h com
lua cheia e as figuras ficavam «quase brancas»). Ferramenta, cena e definições iguais às da V5
(`provas/vc5-f6-b3/LEIA-ME.md`): `cenas/arena/ferramentas/medir_b3_horas.gd`, câmara fixa (zoom 1,5), 8 rumos ×
3 amostras × 4 figuras = **96 quadros-figura por célula**, nas duas resoluções da casa (1920×1080 e o viewport do
telemóvel do Mestre, 873×393).

## Critérios
- **Silhueta:** contraste ≥ 2,0 em ≥ 95 % dos quadros-figura (o da casa, F5). Aplicado a **cada célula**
  (fase × hora × resolução), que é mais apertado do que por fase.
- **Lavagem («quase branca» = falhar):** novo nesta volta. Por quadro-figura, o L\* da luminância média da figura e
  a % dos píxeis da figura com L\* ≥ 90. Referência: a figura ao sol das 15 h (`calibracao/ref15.log`): L\*
  mediano 45, 0 % dos píxeis ≥ 90. **Uma célula lava se a % de píxeis com L\* ≥ 90 for > 1 % OU o L\* mediano
  for > 70.**
- **Fases:** idade da lua 0 d (nova), 7 d (quarto crescente), 14 d (cheia), 21 d (quarto minguante).
- **Horas:** crepúsculo da tarde 19,25 · 19,5 · 19,75 h (`noite` = 0,026 · 0,37 · 0,81), noite cerrada 22 h
  (`noite` = 1) e crepúsculo da manhã 5,25 · 5,5 · 5,75 h (simétrico). Fora destas, `noite` = 0 e o reforço é 0.

## A correcção (`rascunhos/cliente/mapa/floresta/campo_floresta.gd`, `aplicar_ciclo()`)
1. **Menos reforço:** `reforco_noite_ambiente` 40 → **37,5**; `reforco_noite_lua` 6 → **0**. A lua a ×6 era o
   que lavava a figura na cheia (lado da lua saturado: L\* 79, 38 % dos píxeis ≥ 90 às 22 h). Só com a ambiente,
   a figura fica igual em todas as fases e não lava.
2. **Piso no crepúsculo:** o peso do reforço deixa de ser só `noite` e passa a
   `max(noite, piso × smoothstep(0, 0,02, noite))`, com `reforco_noite_piso` = **0,25**. Com o peso linear, às
   19,25 h (`noite` = 0,026) a figura quase não tinha reforço e ficava com a luminância do chão (0 % em todas as
   fases). Com `noite` = 0 (dia) o peso continua 0: **o dia não muda**.
3. `reforco_noite_compensa_fase` (ambiente extra × (1 − lua iluminada)) ficou **0**: a calibração mostrou que não
   é precisa com a lua a 0. Fica como `@export` para a calibração.

Não se tocou em `ciclo_dia.gd` (tabela, LUA_ENERGIA, velocidade do dia), no clima nem em nenhum shader. O chão não
muda (os shaders do mapa são `unshaded`; só as figuras recebem estas luzes). Chamadas p95 iguais entre antes e depois (≤ 121).

## Calibração (1920×1080; `calibracao/`, resumo com `ferramentas/calib.py`)
| reforço (ambiente, lua, peso no crepúsculo) | resultado |
|---|---|
| (40, 6, linear) — a V5 (`base-v5b`) | 19,25 h falha em todas as fases (0 %); lava na cheia (19,5–22 h) e nos quartos (19,75–22 h) |
| (40, 0, linear) (`g1`) — o par ambiente-só | passa 19,5/19,75/22 h em todas as fases sem lavar; 19,25 h 0 % |
| (30, 0, linear) (`g1`) | falha a nova (90,6 %) e a cheia às 22 h (84,4 %) |
| (35, 0, linear) (`g2`) | falha a cheia às 22 h (93,8 %) |
| (30, 2, linear) (`g2`) | falha a nova (90,6 %) e a cheia às 22 h (93,8 %) |
| (40, 0, noite^0,3) / (40, 0, noite^0,5) / (35, 0, noite^0,5) (`g2`) | curva em potência: lava às 19,5 h (L\* 75–82) ou não passa 19,25 h (31–56 %). Abandonada |
| (40, 0, piso 0,2) (`g3a`) | 19,25 h: 90,6 % ✘ |
| (40, 0, piso 0,25) / (40, 0, piso 0,3) (`g3a`) | 19,25 h: 100 % |
| **(37,5, 0, piso 0,25)** (`g3b`) | **passa tudo o que mediu (9/9)** → candidato |

Nos `g1`/`g2` o 4.º número do registo era o expoente p da curva em potência; a partir de `g3` é o piso. A grelha
é de 2,5 na ambiente: 35 falha, 37,5 passa. O piso 0,2 falha, 0,25 passa.

A 19,1 h (`noite` = 0, ainda dia pelo ciclo) a silhueta é 0 % com qualquer reforço, como às 18,5 h da V5. É a luz
de dia/pôr-do-sol, que esta ordem não mexe (o reforço é só nocturno). Fica como ponto aberto.

## Validação: antes e depois, todas as fases × 7 horas × 2 resoluções
Medido na ponta já com os vagalumes da V2.0c no mapa (que entraram no ramo durante esta volta; a mesma corrida
feita antes do rebase deu as mesmas células, com os mínimos a ±0,01). `medicao-depois.json` (os valores do mapa, sem `--reforco`) e `medicao-antes.json` (`--reforco=40,6,0,0`, a V5).
Cada célula: ✔/✘ · % de quadros-figura com silhueta ≥ 2,0 · mínimo · L\* mediano da figura / % píxeis L\* ≥ 90.

### medicao-depois.json — reforço (ambiente, lua, compensa, piso) = (37,5, 0,0, 0,0, 0,25)

| fase | res. | 19,25 h | 19,5 h | 19,75 h | 22,0 h | 5,25 h | 5,5 h | 5,75 h | fase passa? |
|---|---|---|---|---|---|---|---|---|---|
| nova | 1920x1080 | ✔ 96,9 % · mín 1,995 · L\* 55,7/0,0 % | ✔ 100,0 % · mín 2,172 · L\* 55,4/0,0 % | ✔ 100,0 % · mín 2,532 · L\* 59,6/0,0 % | ✔ 100,0 % · mín 2,176 · L\* 54,2/0,0 % | ✔ 100,0 % · mín 2,694 · L\* 61,8/0,0 % | ✔ 100,0 % · mín 2,279 · L\* 57,1/0,0 % | ✔ 100,0 % · mín 2,092 · L\* 57,4/0,0 % | **SIM** |
| nova | 873x393 | ✔ 100,0 % · mín 2,783 · L\* 55,5/0,0 % | ✔ 100,0 % · mín 3,233 · L\* 55,2/0,0 % | ✔ 100,0 % · mín 3,87 · L\* 59,3/0,0 % | ✔ 100,0 % · mín 3,336 · L\* 54,0/0,0 % | ✔ 100,0 % · mín 4,103 · L\* 61,5/0,0 % | ✔ 100,0 % · mín 3,359 · L\* 56,9/0,0 % | ✔ 100,0 % · mín 2,876 · L\* 57,2/0,0 % | **SIM** |
| quarto crescente | 1920x1080 | ✔ 100,0 % · mín 2,008 · L\* 55,7/0,0 % | ✔ 100,0 % · mín 2,341 · L\* 60,8/0,0 % | ✔ 100,0 % · mín 2,748 · L\* 65,7/0,0 % | ✔ 100,0 % · mín 2,044 · L\* 60,1/0,0 % | ✔ 100,0 % · mín 2,808 · L\* 66,9/0,0 % | ✔ 100,0 % · mín 2,361 · L\* 61,9/0,0 % | ✔ 100,0 % · mín 2,096 · L\* 57,4/0,0 % | **SIM** |
| quarto crescente | 873x393 | ✔ 100,0 % · mín 2,785 · L\* 55,5/0,0 % | ✔ 100,0 % · mín 3,412 · L\* 60,6/0,0 % | ✔ 100,0 % · mín 4,126 · L\* 65,2/0,0 % | ✔ 100,0 % · mín 2,811 · L\* 59,8/0,0 % | ✔ 100,0 % · mín 4,261 · L\* 66,0/0,0 % | ✔ 100,0 % · mín 3,44 · L\* 60,8/0,0 % | ✔ 100,0 % · mín 2,871 · L\* 57,3/0,0 % | **SIM** |
| cheia | 1920x1080 | ✔ 100,0 % · mín 2,026 · L\* 56,0/0,0 % | ✔ 100,0 % · mín 2,435 · L\* 63,8/0,0 % | ✔ 100,0 % · mín 2,857 · L\* 68,6/0,0 % | ✔ 96,9 % · mín 1,956 · L\* 63,1/0,0 % | ✔ 100,0 % · mín 2,84 · L\* 69,6/0,0 % | ✔ 100,0 % · mín 2,379 · L\* 64,6/0,0 % | ✔ 100,0 % · mín 2,125 · L\* 57,7/0,0 % | **SIM** |
| cheia | 873x393 | ✔ 100,0 % · mín 2,789 · L\* 55,8/0,0 % | ✔ 100,0 % · mín 3,4 · L\* 63,5/0,0 % | ✔ 100,0 % · mín 4,167 · L\* 68,0/0,0 % | ✔ 100,0 % · mín 2,524 · L\* 62,5/0,0 % | ✔ 100,0 % · mín 4,242 · L\* 68,3/0,0 % | ✔ 100,0 % · mín 3,391 · L\* 63,1/0,0 % | ✔ 100,0 % · mín 2,908 · L\* 57,4/0,0 % | **SIM** |
| quarto minguante | 1920x1080 | ✔ 100,0 % · mín 2,008 · L\* 55,7/0,0 % | ✔ 100,0 % · mín 2,342 · L\* 60,8/0,0 % | ✔ 100,0 % · mín 2,743 · L\* 65,7/0,0 % | ✔ 100,0 % · mín 2,045 · L\* 60,1/0,0 % | ✔ 100,0 % · mín 2,808 · L\* 66,9/0,0 % | ✔ 100,0 % · mín 2,361 · L\* 61,9/0,0 % | ✔ 100,0 % · mín 2,096 · L\* 57,4/0,0 % | **SIM** |
| quarto minguante | 873x393 | ✔ 100,0 % · mín 2,782 · L\* 55,5/0,0 % | ✔ 100,0 % · mín 3,415 · L\* 60,5/0,0 % | ✔ 100,0 % · mín 4,126 · L\* 65,2/0,0 % | ✔ 100,0 % · mín 2,811 · L\* 59,8/0,0 % | ✔ 100,0 % · mín 4,261 · L\* 66,0/0,0 % | ✔ 100,0 % · mín 3,441 · L\* 60,8/0,0 % | ✔ 100,0 % · mín 2,877 · L\* 57,3/0,0 % | **SIM** |

Células que passam: 56/56. Todas as fases passam: SIM.

### medicao-antes.json — reforço (ambiente, lua, compensa, piso) = (40,0, 6,0, 0,0, 0,0)

| fase | res. | 19,25 h | 19,5 h | 19,75 h | 22,0 h | 5,25 h | 5,5 h | 5,75 h | fase passa? |
|---|---|---|---|---|---|---|---|---|---|
| nova | 1920x1080 | ✘ 0,0 % · mín 1,007 · L\* 25,3/0,0 % | ✔ 100,0 % · mín 2,274 · L\* 56,9/0,0 % | ✔ 100,0 % · mín 2,657 · L\* 61,2/0,0 % | ✔ 100,0 % · mín 2,263 · L\* 55,5/0,0 % | ✔ 100,0 % · mín 2,815 · L\* 63,4/0,0 % | ✔ 100,0 % · mín 2,381 · L\* 58,6/0,0 % | ✘ 0,0 % · mín 1,002 · L\* 26,3/0,0 % | **NÃO** |
| nova | 873x393 | ✘ 0,0 % · mín 1,002 · L\* 25,3/0,0 % | ✔ 100,0 % · mín 3,368 · L\* 56,7/0,0 % | ✔ 100,0 % · mín 4,06 · L\* 61,0/0,0 % | ✔ 100,0 % · mín 3,475 · L\* 55,3/0,0 % | ✔ 100,0 % · mín 4,293 · L\* 63,1/0,0 % | ✔ 100,0 % · mín 3,522 · L\* 58,4/0,0 % | ✘ 0,0 % · mín 1,005 · L\* 26,2/0,0 % | **NÃO** |
| quarto crescente | 1920x1080 | ✘ 0,0 % · mín 1,015 · L\* 25,4/0,0 % | ✔ 100,0 % · mín 2,646 · L\* 67,8/0,0 % | ✘ 100,0 % · mín 3,184 · L\* 76,9/25,14 % | ✘ 100,0 % · mín 2,484 · L\* 72,4/1,04 % | ✘ 100,0 % · mín 3,131 · L\* 77,3/29,71 % | ✔ 100,0 % · mín 2,57 · L\* 68,3/0,0 % | ✘ 0,0 % · mín 1,002 · L\* 26,4/0,0 % | **NÃO** |
| quarto crescente | 873x393 | ✘ 0,0 % · mín 1,001 · L\* 25,4/0,0 % | ✔ 100,0 % · mín 3,708 · L\* 67,5/0,0 % | ✘ 100,0 % · mín 4,6 · L\* 75,7/23,49 % | ✘ 100,0 % · mín 3,399 · L\* 71,7/0,35 % | ✘ 100,0 % · mín 4,655 · L\* 75,1/27,55 % | ✔ 100,0 % · mín 3,7 · L\* 66,4/0,0 % | ✘ 0,0 % · mín 1,01 · L\* 26,3/0,0 % | **NÃO** |
| cheia | 1920x1080 | ✘ 0,0 % · mín 1,008 · L\* 26,1/0,0 % | ✘ 100,0 % · mín 2,647 · L\* 72,6/14,86 % | ✘ 100,0 % · mín 3,236 · L\* 81,8/40,43 % | ✘ 100,0 % · mín 2,512 · L\* 79,1/38,0 % | ✘ 100,0 % · mín 3,247 · L\* 80,6/43,63 % | ✘ 100,0 % · mín 2,629 · L\* 72,7/19,8 % | ✘ 0,0 % · mín 1,003 · L\* 26,9/0,0 % | **NÃO** |
| cheia | 873x393 | ✘ 0,0 % · mín 1,003 · L\* 26,0/0,0 % | ✘ 100,0 % · mín 3,691 · L\* 72,2/12,7 % | ✘ 100,0 % · mín 4,688 · L\* 80,8/38,61 % | ✘ 100,0 % · mín 3,066 · L\* 78,1/35,94 % | ✘ 100,0 % · mín 4,72 · L\* 79,1/40,87 % | ✘ 100,0 % · mín 3,69 · L\* 70,0/16,84 % | ✘ 0,0 % · mín 1,03 · L\* 26,7/0,0 % | **NÃO** |
| quarto minguante | 1920x1080 | ✘ 0,0 % · mín 1,014 · L\* 25,4/0,0 % | ✔ 100,0 % · mín 2,647 · L\* 67,8/0,0 % | ✘ 100,0 % · mín 3,186 · L\* 76,9/25,14 % | ✘ 100,0 % · mín 2,483 · L\* 72,4/1,04 % | ✘ 100,0 % · mín 3,131 · L\* 77,3/29,71 % | ✔ 100,0 % · mín 2,57 · L\* 68,3/0,0 % | ✘ 0,0 % · mín 1,002 · L\* 26,4/0,0 % | **NÃO** |
| quarto minguante | 873x393 | ✘ 0,0 % · mín 1,0 · L\* 25,4/0,0 % | ✔ 100,0 % · mín 3,708 · L\* 67,5/0,0 % | ✘ 100,0 % · mín 4,599 · L\* 75,7/23,48 % | ✘ 100,0 % · mín 3,398 · L\* 71,7/0,35 % | ✘ 100,0 % · mín 4,656 · L\* 75,1/27,55 % | ✔ 100,0 % · mín 3,7 · L\* 66,4/0,0 % | ✘ 0,0 % · mín 1,009 · L\* 26,3/0,0 % | **NÃO** |

Células que passam: 18/56. Todas as fases passam: NÃO.

### Por fase (depois, quadros-figura com silhueta ≥ 2,0, as 7 horas juntas)
| fase | 1920×1080 | 873×393 |
|---|---|---|
| nova | 669/672 = 99,6 % | 672/672 = 100 % |
| quarto crescente | 672/672 = 100 % | 672/672 = 100 % |
| cheia | 669/672 = 99,6 % | 672/672 = 100 % |
| quarto minguante | 672/672 = 100 % | 672/672 = 100 % |

**Cumpre:** ≥ 95 % em todas as fases, em todas as células (56/56), sem lavar (0 % dos píxeis ≥ 90 em todas as
células; L\* mediano 54–69,6). Antes: 18/56.

## Margens (para a conferência)
- As células mais justas estão a 1920×1080: nova às 19,25 h (96,9 %, mín 1,995) e cheia às 22 h (96,9 %, mín
  1,956). Nos dois casos é uma figura num rumo (3 quadros de 96). Um passo abaixo (35) já falha a cheia.
- A lavagem mais justa é a cheia às 5,25 h e às 19,75 h (L\* mediano 69,6 e 68,6; o limite é 70), sem píxeis ≥ 90.
- Com um GLB verdadeiro (V3.1) a albedo muda e os números também: medir de novo com
  `medir_b3_horas.gd --luas=0,7,14,21 --horas=19.25,19.5,19.75,22,5.25,5.5,5.75`.

## Capturas para o olho do Mestre (`capturas/`, rumo 0)
Antes = V5 (40, 6, linear); depois = esta volta. Lua nova (`lua0,0`) e cheia (`lua14,0`):
- 22 h, nas duas resoluções: `antes_22,0_1920x1080_lua14,0_rumo0.jpg` (figuras quase brancas) contra
  `depois_22,0_1920x1080_lua14,0_rumo0.jpg` (azul-pálido, sem saturar); `…_lua0,0_…` para a nova.
- 19,25 h (o início do crepúsculo, onde o antes falhava: a figura perdia-se no chão) e 19,75 h (onde o antes lavava
  mais na cheia), a 1920×1080.

## Como repetir
```
godot --path rascunhos/cliente -s res://cenas/arena/ferramentas/medir_b3_horas.gd -- --pasta=<pasta absoluta> \
  --etiqueta=depois --luas=0,7,14,21 --horas=19.25,19.5,19.75,22,5.25,5.5,5.75 --res=1920x1080,873x393
python3 provas/vc8-noite-fases/ferramentas/tabela.py <pasta>/medicao-depois.json
```
(precisa de janela/GPU; RTX 4060, ~44 min para as 56 células. Antes: o mesmo com `--etiqueta=antes --reforco=40,6,0,0`.)
