# Tabelas — ORDEM MAPA-JOGÁVEL-CUSTO-CÂMARA (gerado por `ferramenta/tabelas.py`)

Render: NVIDIA GeForce RTX 4060 · base `5ab2aea` · 1920×1080 · sem vsync · perfil «alto» · Panorama · 240 quadros de aquecimento + 1200 medidos por corrida.

## A1 — custo GPU por grelha e por corrida

| grelha | corrida | FPS médio | ms/quadro (mediana) | ms p95 | chamadas de desenho | primitivas | CPU do lago `avancar` (µs/quadro) |
|---|---|---|---|---|---|---|---|
| 20×20 @ 1,5 m (referência) | 1 | 585,8 | 1,674 | 1,964 | 80,0 | 1126946 | 19,19 |
| 20×20 @ 1,5 m (referência) | 2 | 584,5 | 1,68 | 1,977 | 80,0 | 1126946 | 19,01 |
| 20×20 @ 1,5 m (referência) | 3 | 582,8 | 1,668 | 2,388 | 80,0 | 1126949 | 20,5 |
| 50×50 @ 1,5 m | 1 | 568,7 | 1,726 | 1,996 | 103,0 | 1233572 | 18,39 |
| 50×50 @ 1,5 m | 2 | 560,1 | 1,75 | 2,045 | 103,0 | 1233575 | 19,59 |
| 50×50 @ 1,5 m | 3 | 559,0 | 1,758 | 2,015 | 103,0 | 1233578 | 19,57 |
| 75×75 @ 1 m | 1 | 561,2 | 1,738 | 2,322 | 103,0 | 1258775 | 21,08 |
| 75×75 @ 1 m | 2 | 556,6 | 1,764 | 2,082 | 103,0 | 1258775 | 19,45 |
| 75×75 @ 1 m | 3 | 555,9 | 1,762 | 2,085 | 103,0 | 1258775 | 20,34 |
| 37×37 @ 2 m | 1 | 562,5 | 1,736 | 2,159 | 103,0 | 1224756 | 20,76 |
| 37×37 @ 2 m | 2 | 561,7 | 1,744 | 2,02 | 103,0 | 1224756 | 19,11 |
| 37×37 @ 2 m | 3 | 560,7 | 1,748 | 2,021 | 103,0 | 1224756 | 19,42 |

### Resumo por grelha (média das 3 corridas; banda = maior − menor das 3)

| grelha | casa da figura | casa de água | água acima do pé (m) | FPS médio (banda) | ms mediana (banda) | chamadas | primitivas | lago µs (banda) |
|---|---|---|---|---|---|---|---|---|
| 20×20 @ 1,5 m (referência) | (19,0) | não | — (sem significado: não há água nessa casa) | 584,367 (3,0) | 1,674 (0,012) | 80,0 | 1126947 | 19,567 (1,49) |
| 50×50 @ 1,5 m | (36,9) | sim | 1,918 | 562,6 (9,7) | 1,745 (0,032) | 103,0 | 1233575 | 19,183 (1,2) |
| 75×75 @ 1 m | (54,14) | sim | 1,974 | 557,9 (5,3) | 1,755 (0,026) | 103,0 | 1258775 | 20,29 (1,63) |
| 37×37 @ 2 m | (27,6) | sim | 1,803 | 561,633 (1,8) | 1,743 (0,012) | 103,0 | 1224756 | 19,763 (1,65) |

### 75×75 − 20×20 contra a banda de ruído da referência

| medida | 75×75 − 20×20 | relativa | banda da referência (máx − mín) | intervalos [mín, máx] sobrepõem-se? | fora da banda? |
|---|---|---|---|---|---|
| FPS médio | -26,467 | -4,53 % | 3,0 | não | **SIM** |
| ms/quadro (mediana) | 0,081 | 4,84 % | 0,012 | não | **SIM** |
| chamadas de desenho | 23,0 | 28,75 % | 0,0 | não | **SIM** |
| primitivas | 131828 | 11,7 % | 3 | não | **SIM** |
| CPU do lago (µs/quadro) | 0,723 | 3,69 % | 1,49 | sim | **não** |

## A2 — a câmara em Panorama (1920×1080), os 16 pontos de `_recalcular_panorama` na câmara real

| grelha | pontos no frustum | `_dist_panorama` (m) | distância real câmara–centro (m) | d0 = max/2 (m) | crescimentos ×1,06 | iterações do ciclo | tecto 60 | folga mínima ao bordo (px) | igual nas 8 leituras |
|---|---|---|---|---|---|---|---|---|---|
| 20×20 @ 1,5 m (referência) | **16/16** | 26,102 | 26,102 | 15,0 | 9 | 10 | não | 51,2 | sim |
| 50×50 @ 1,5 m | **16/16** | 61,562 | 61,562 | 37,5 | 8 | 9 | não | 38,6 | sim |
| 75×75 @ 1 m | **16/16** | 61,562 | 61,562 | 37,5 | 8 | 9 | não | 38,6 | sim |
| 37×37 @ 2 m | **16/16** | 60,742 | 60,742 | 37,0 | 8 | 9 | não | 38,3 | sim |

«8 leituras por grelha-mapa» = 6 leituras das corridas (antes e depois da medição do custo, nas 3 corridas) + 2 da corrida de controlo, todas 16/16 e iguais. A 20×20 é a referência, fora do critério (só as 3 grelhas-mapa contam).

## A3 — `provar_terreno_servidor.gd` (original), 18 grelhas: o resíduo de cobertura

| # | pedida → servida | bloq. srv | juízo ≠ | motivo ≠ | cob. afirmada ≠ | desvio altura / pé / figuras | cob. não afirmada | … com cliente ≠ referência | recusas | mover (bloq. no cliente) |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | 30×30 @ 1,5 → 30×30 | 43 | 0 | 0 | 0 | 0 / 0 / 0,0 | 76 | **0** | 3 | 41 (0) |
| 2 | 30×30 @ 2,0 → 30×30 | 50 | 0 | 0 | 0 | 0 / 0 / 0,0 | 98 | **0** | 0 | 30 (0) |
| 3 | 20×20 @ 1,5 → 20×20 | 0 | 0 | 0 | 0 | 0 / 0 / 0,0 | 75 | **0** | 0 | 47 (0) |
| 4 | 25×25 @ 1,5 → 25×25 | 16 | 0 | 0 | 0 | 0 / 0 / 0,0 | 78 | **0** | 16 | 52 (0) |
| 5 | 25×25 @ 1,0 → 25×25 | 0 | 0 | 0 | 0 | 0 / 0 / 0,0 | 184 | **0** | 0 | 91 (0) |
| 6 | 25×25 @ 2,0 → 25×25 | 46 | 0 | 0 | 0 | 0 / 0 / 0,0 | 37 | **0** | 46 | 21 (0) |
| 7 | 21×17 @ 1,0 → 21×17 | 0 | 0 | 0 | 0 | 0 / 0 / 0,0 | 87 | **0** | 0 | 90 (0) |
| 8 | 33×27 @ 2,0 → 33×27 | 59 | 0 | 0 | 0 | 0 / 0 / 0,0 | 103 | **0** | 59 | 29 (0) |
| 9 | 44×20 @ 1,5 → 44×20 | 24 | 0 | 0 | 0 | 0 / 0 / 0,0 | 107 | **0** | 24 | 50 (0) |
| 10 | 50×50 @ 1,5 → 50×50 | 152 | 0 | 0 | 0 | 0 / 0 / 0,0 | 0 | **0** | 152 | 51 (0) |
| 11 | 50×50 @ 1,0 → 75×75 | 348 | 0 | 0 | 0 | 0 / 0 / 0,0 | 0 | **0** | 348 | 108 (0) |
| 12 | 37×37 @ 2,0 → 37×37 | 94 | 0 | 0 | 0 | 0 / 0 / 0,0 | 0 | **0** | 94 | 31 (0) |
| 13 | 49×49 @ 1,5 → 49×49 | 150 | 0 | 0 | 0 | 0 / 0 / 0,0 | 87 | **0** | 150 | 52 (0) |
| 14 | 50×20 @ 1,5 → 50×20 | 32 | 0 | 0 | 0 | 0 / 0 / 0,0 | 83 | **0** | 32 | 50 (0) |
| 15 | 20×50 @ 1,5 → 20×50 | 36 | 0 | 0 | 0 | 0 / 0 / 0,0 | 75 | **0** | 36 | 43 (0) |
| 16 | 49×30 @ 1,5 → 49×30 | 90 | 0 | 0 | 0 | 0 / 0 / 0,0 | 90 | **0** | 90 | 49 (0) |
| 17 | 37×20 @ 2,0 → 37×20 | 37 | 0 | 0 | 0 | 0 / 0 / 0,0 | 51 | **0** | 37 | 31 (0) |
| 18 | 35×37 @ 2,0 → 35×37 | 92 | 0 | 0 | 0 | 0 / 0 / 0,0 | 64 | **0** | 92 | 31 (0) |
