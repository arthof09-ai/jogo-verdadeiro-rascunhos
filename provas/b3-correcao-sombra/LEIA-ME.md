# Ordem B3-CORRECCAO-SOMBRA: PARADA no ponto 5 (o critério da noite e do poente não se cumpre só pela sombra)

Conta 2, PC do cunhado, 2026-12-10. Base `32c42f9` (`fable/integracao-50`). Godot 4.7.2 `gl_compatibility`, RTX 4060.
Ferramenta de medida: a MESMA da B3-DIFERENCIAL (`cenas/arena/ferramentas/medir_b3_sombra_diferencial.gd`, máscara
ΔL\* ≥ 3, mediana de 24 quadros, controlo vermelho). **Nada do jogo mudou neste commit**: o candidato está só como
`candidato/candidato-luz_floresta.patch`, para o Mestre ver e decidir.

## Diagnóstico
- Todo o chão que a máscara apanha (terreno, relva, hastes, água, pedras, marcos, troncos) passa por `luz_pintada()`
  em `mapa/floresta/shaders/luz_floresta.gdshaderinc`: `albedo × (amb + mix(cor_sombra×0,40, cor_sol×1,42, k))`.
  A `cor_sombra` só **multiplica** o albedo verde (B/G ≈ 0,3), e por isso o matiz não sai do verde, seja qual for a
  `cor_sombra`. Os 12 materiais recebem-na bem do ciclo (525d85, 52658a, 555b83 e 101c3d nas 4 horas).
- O p5 é feito pelas **linhas da grelha** (preto α 0,35 → ×0,65) e pelo AO do mapa (×0,62–1) por cima do chão em
  sombra; às 22 h também pela **água do lago**. A sombra da Lua e as sombras de contacto pesam pouco.

## O candidato (não aplicado)
É a função `tingir_sombra()` em `luz_pintada()`. Na sombra do forno, a cor passa a ser a luminância do píxel
pintada na matiz da `cor_sombra` (tinta 0,80 de dia, 0,90 de noite). Essa luminância nunca desce abaixo de uma
fracção da luz que o sítio teria sem sombra (0,65 de dia, 0,50 de noite). Um piso relativo deixa a máscara
intacta; o aditivo (af2) apagava as sombras fracas das 6,5 h (máscara de 51 % → 21 %).

| hora | res. | px sombra % | p5 L\* mediana (pior) | croma (pior) | matiz | p5 | croma | matiz |
|---|---|---|---|---|---|---|---|---|
| 6,5 | 1920×1080 | 54,1 | 17,0 (16,1) · ≥15 | 10,4 (10,4) | 277,9° | ✔ | ✔ | ✔ |
| 15 | 1920×1080 | 9,7 | 20,2 (17,0) · ≥15 | 15,8 (15,2) | 270,1° | ✔ | ✔ | ✔ |
| 18,5 | 1920×1080 | 52,3 | 14,3 (13,5) · ≥15 | 10,2 (10,2) | 285,6° | ✘ | ✔ | ✔ |
| 22 | 1920×1080 | 11,6 | 3,6 (3,1) · ≥10 | 20,0 (19,6) | 284,8° | ✘ | ✔ | ✔ |
| 6,5 | 873×393 | 50,9 | 15,1 (14,7) · ≥15 | 10,4 (10,0) | 278,1° | ✔ à justa | ✔ | ✔ |
| 15 | 873×393 | 12,9 | 18,6 (16,5) · ≥15 | 14,7 (14,2) | 269,6° | ✔ | ✔ | ✔ |
| 18,5 | 873×393 | 50,7 | 13,0 (12,5) · ≥15 | 10,2 (9,8) | 285,6° | ✘ | ✔ | ✔ |
| 22 | 873×393 | 16,7 | 3,7 (3,2) · ≥10 | 19,4 (19,0) | 284,6° | ✘ | ✔ | ✔ |

Reposições ok=256 falhas=0. Com o controlo vermelho, 98,7–99,9 % da máscara fica vermelha (antes eram 74–100 %).
Antes (`32c42f9`): matiz ✔ 2/8, p5 ✔ 2/8 (um deles no limite), croma ✔ 8/8.
Com o candidato: **matiz ✔ 8/8, croma ✔ 8/8, p5 ✔ 4/8**.

## O bloqueio (ponto 5 da ordem): o tecto do p5
Um píxel só entra na máscara se a sombra o escurecer ≥3 L\*. O p5 da sombra fica por isso limitado pelo p5 dos
mesmos píxeis **com as sombras desligadas**, menos 3. Valores do rumo 0 (`candidato/tecto-rumo0.txt`):

| hora | p5 de L\* com as sombras desligadas, 1920 / 873 | tecto do p5 da sombra | pedido |
|---|---|---|---|
| 22 h | 10,0 / 10,6 (≈10 % da máscara < 13) | ≈ 7 | ≥10 → **impossível pela sombra** |
| 18,5 h | 20,3 / 18,1 | ≈ 17 / ≈ 15, e só com toda a sombra a ΔL ≈ 3 (invisível) | ≥15 |
| 6,5 h | 21,6 / 19,8 | ≈ 18,6 / ≈ 16,8 | ≥15 (cumpre) |
| 15 h | 41,6 / 35,8 | folgado | ≥15 (cumpre) |

O que falta à noite e ao poente não é luz **na sombra**. É luz **na cena iluminada**: à noite, a água ao luar
e as linhas da grelha já estão perto de L\* 10 sem sombra nenhuma. Cumprir exige clarear o ambiente ou a exposição
por hora (tabelas do `ciclo_dia.gd`, ou os reforços de noite da VC8). Isso muda o aspecto da noite inteira, e
também o contraste e a lavagem das figuras, calibrados pela VC8 com margens curtas (96,9 %; L\* 69,6 contra o
limite de 70). Isto já não é «a mudança mínima na sombra». A ordem manda parar e declarar, e foi o que se fez.

## Afinação (873×393, sem vermelho, 24 quadros; `afinacao/`)
| corrida | forma | 6,5 h | 15 h | 18,5 h | 22 h |
|---|---|---|---|---|---|
| af1 | aditivo 0,006 / 0,015, tinta 0,7 / 0,9 | — | 11,7 (matiz 248°) | — | 5,2 (285°) |
| af2 | aditivo 0,020 / 0,040, tinta 0,8 | 16,9 (máscara 21 %) | 13,0 | 13,8 | 7,7 |
| af3 | relativo 0,50 / 0,50 | 15,0 | 15,1 | 12,5 | 3,6 |
| af4 | relativo 0,65 de dia | 15,2 | 18,6 | 13,0 | — |
| candidato | = af4 + noite 0,50, 2 res. e vermelho | tabela acima | | | |

## Guardas
- **VC8 (56/56) e silhueta da VC5:** não se mediram, porque o candidato **não foi aplicado** e o jogo não mudou.
  O candidato só mexe nos 8 shaders do mapa que incluem `luz_floresta.gdshaderinc`; as figuras não o usam. Mesmo
  assim, se for aplicado, o chão em sombra à volta das figuras clareia, e a VC8 tem de ser medida de novo.
- **Capturas para o olho do Mestre:** `antes/antes_{15,0,22,0}_1920x1080_rumo0.jpg` (as LIGADAS de `32c42f9`) e
  `candidato/candidato_{15,0,22,0}_1920x1080_rumo0.jpg`, mais a máscara. Às 15 h a sombra passa de verde-escura a
  azul-violeta e a relva continua a ler-se dentro dela. Às 22 h fica índigo, mas a sombra no lago continua escura.

## Ficheiros
`ferramentas/` (Python 3 + numpy + Pillow; só lêem as imagens e os JSON): `tabela.py` (tabela de um JSON da
ferramenta), `teto.py` (tecto), `escuros.py` e `p5px.py` (onde estão os píxeis escuros), `lab.py` (L\*a\*b\* D65).
