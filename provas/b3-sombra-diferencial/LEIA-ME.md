# Ordem B3-DIFERENCIAL: a sombra do B3 medida pela diferença ligadas/desligadas

PC do cunhado, conta 1. Medição principal em 2026-12-09 (19:00–19:10), sensibilidade em 2026-12-10 (continuação
depois da queda do PC às 19:16). Base `bf7eab8`. Godot 4.7.2 `gl_compatibility`, NVIDIA GeForce RTX 4060.
É **só medição**: nada do ciclo, do clima nem dos shaders mudou no disco. O que se desliga ou pinta é em memória, é
reposto e é verificado (reposições: principal ok=256 falhas=0; limiar 1 ok=96 falhas=0; limiar 6 ok=96 falhas=0).

Porquê: a conferência CI-NOTAS (930/1000) suspendeu o p5, o croma e o matiz da sombra da VC5 (`provas/vc5-f6-b3/`)
como INCONCLUSIVOS, porque a máscara «quartil escuro» não separa a sombra do albedo escuro.

## O critério (citado de `rascunhos/cliente/arte/README.md` §«Métricas B3», l. 123–126)
> **Métricas B3** (captura: Movie Maker `--write-movie f.png --fixed-fps 30`, câmera Fixa com zoom 1,5, a 1920×1080
> e no viewport do celular, **nas 4 horas**):
> - [ ] Sombra: p5 de L\* ≥15 de dia e ≥10 à noite.
> - [ ] Sombra: croma ≥6, com matiz entre 230° e 320°.

As definições de L\*, croma e matiz são as da VC5 (`provas/vc5-f6-b3/LEIA-ME.md`): CIE L\*a\*b\* D65 do sRGB do
quadro; o croma é a mediana; o matiz é a mediana circular. Os números são a **mediana de 24 quadros** (8 rumos × 3
amostras) e o JSON guarda também o pior quadro.

## Método
- Ferramenta: `rascunhos/cliente/cenas/arena/ferramentas/medir_b3_sombra_diferencial.gd`. O cabeçalho explica tudo.
  A cena é a mesma da VC5: `arena.tscn`, o mapa da floresta e 4 marcadores nas casas (23,24), (26,23), (27,26) e
  (24,27). A câmara é Fixa com zoom 1,5, inclinação 55° e 8 rumos. O relógio está parado, a lua é cheia, a estação é
  a primavera, não há clima e a HUD está escondida.
- **Sombras desligadas** quer dizer só isto: escondem-se as 2 malhas do forno vivo das sombras do mapa (a textura
  `mapa_sombra` fica branca, e é dela que vêm todas as sombras projectadas da floresta); desliga-se a sombra da Lua;
  esconde-se a sombra de contacto das figuras. O Sol tem `shadow_enabled = false` de origem e não se mexe.
- Por quadro: A = ligadas, B = desligadas, C = ligadas outra vez, D = depuração (céu magenta). O mundo fica parado
  durante a captura.
- **Máscara de sombra** = píxel de jogo (não é céu), estável (|L\*(A) − L\*(C)| < 1) **e** L\*(B) − L\*(A) ≥ limiar
  (3 na principal). As métricas são tiradas **no quadro A**, o jogo como se vê.
- **Ruído** (píxeis instáveis entre A e C): mediana de 0,00 a 0,15 % e máximo de 0,23 %. A diferença não vem de ruído.
- **Controlo cruzado (ponto 3 da ordem)**, feito em todas as horas porque a máscara de 6,5 h e de 18,5 h é larga e
  tem zona cinzenta: `cor_sombra` = vermelho (1,0,0) em todos os 12 materiais do mapa, no 1.º quadro de cada rumo.
  Máscara vermelha = estável e a\*(R) − a\*(A) ≥ 5. Depois repõe-se o valor exacto e verifica-se.

## Captura usada, e se vale como o que o B3 pede (decisão)
**Usou-se a captura em memória, não o Movie Maker.** A ferramenta espera por `RenderingServer.frame_post_draw` e lê
`viewport.get_texture().get_image()` em RGB8, sem perdas, e as métricas saem dessa imagem. Os JPG desta pasta são
só para ver (92 %); as máscaras PNG não têm perdas.
**Decisão: vale para as métricas de cor da sombra (p5 L\*, croma, matiz).** O Movie Maker lê o mesmo framebuffer do
viewport. O que ele acrescenta é o passo fixo de 30 fps, que serve para ter tempo determinístico. Aqui o relógio
está parado e o mundo também (`process_mode` DISABLED), e o ruído medido entre A e C é ≤ 0,23 %. Por isso o passo
de tempo não muda os píxeis. **Não vale** para nenhuma métrica de tempo (FPS, teste de estátua). Essas não são
desta ordem.

## Números e veredictos (máscara diferencial, limiar ΔL\* = 3, `medicao-b3-diferencial.json`)

| hora | res. | px sombra % | p5 L\* mediana (pior) · limiar | croma | matiz | p5 | croma | matiz |
|---|---|---|---|---|---|---|---|---|
| 6,5 h madrugada | 1920×1080 | 54,1 | 16,8 (15,9) · ≥15 | 14,1 | 120,1° | ✔ | ✔ | ✘ |
| 15 h dia | 1920×1080 | 9,7 | 13,1 (8,8) · ≥15 | 15,7 | 127,3° | ✘ | ✔ | ✘ |
| 18,5 h entardecer | 1920×1080 | 51,7 | 13,8 (12,8) · ≥15 | 14,2 | 112,4° | ✘ | ✔ | ✘ |
| 22 h noite | 1920×1080 | 11,7 | 2,9 (2,5) · ≥10 | 6,7 | 253,9° | ✘ | ✔ | ✔ |
| 6,5 h madrugada | 873×393 | 50,6 | 15,0 (14,2) · ≥15 | 13,8 | 119,9° | ✔ (no limite) | ✔ | ✘ |
| 15 h dia | 873×393 | 13,2 | 10,9 (8,4) · ≥15 | 15,0 | 127,4° | ✘ | ✔ | ✘ |
| 18,5 h entardecer | 873×393 | 50,2 | 12,1 (11,5) · ≥15 | 13,8 | 111,4° | ✘ | ✔ | ✘ |
| 22 h noite | 873×393 | 16,8 | 2,9 (2,7) · ≥10 | 6,5 | 252,1° | ✘ | ✔ | ✔ |

**Veredicto por métrica (sobre as 4 horas e as 2 resoluções):**
- **p5 de L\* da sombra: NÃO CUMPRE.** Cumpre só às 6,5 h (16,8 e 15,0, este exactamente no limiar). Falha às 15 h
  (13,1 / 10,9), às 18,5 h (13,8 / 12,1) e de noite (2,9 contra ≥10, muito longe). De noite, 14,6–16,2 % dos píxeis
  de sombra têm L\* < 5.
- **Croma da sombra (≥6): CUMPRE** nas 8 linhas (de 6,5 a 15,7). A margem de noite é pequena (6,5–6,7).
- **Matiz da sombra (230–320°): NÃO CUMPRE.** Falha nas 6 linhas de luz (111–127°, verde) e cumpre de noite
  (252–254°, azul).

## Controlo vermelho (a máscara diferencial é sombra?)

| hora | res. | dif. dentro do vermelho % | vermelho dentro da dif. % | p5 L\* (máscara vermelha) | matiz (máscara vermelha) |
|---|---|---|---|---|---|
| 6,5 | 1920×1080 | 99,3 | 55,3 | 16,3 | 118,3° |
| 15 | 1920×1080 | 96,9 | 47,3 | 10,0 | 121,4° |
| 18,5 | 1920×1080 | 99,9 | 52,0 | 13,5 | 109,4° |
| 22 | 1920×1080 | 77,2 | 70,8 | 0,4 | 256,5° |
| 6,5 | 873×393 | 98,7 | 52,9 | 14,5 | 118,1° |
| 15 | 873×393 | 96,1 | 50,2 | 7,8 | 123,6° |
| 18,5 | 873×393 | 99,8 | 50,4 | 11,6 | 110,2° |
| 22 | 873×393 | 74,2 | 73,7 | 0,5 | 254,5° |

- De dia, **96–100 % dos píxeis da máscara diferencial ficam vermelhos** quando a `cor_sombra` passa a vermelho. A
  máscara diferencial é sombra da tinta do mapa e não é albedo. De noite são 74–77 %: o resto é a sombra da Lua nas
  figuras, que não passa pela `cor_sombra` dos materiais do mapa.
- A máscara vermelha tem cerca do dobro dos píxeis porque inclui a sombra **própria** (N·L), que não tem interruptor.
  Com ela os veredictos não mudam, salvo o p5 às 6,5 h 873×393 (14,5, que passa a ✘): **matiz 109–124° de dia (✘),
  254–257° de noite (✔)**, e p5 ✘ às 15 h, às 18,5 h e às 22 h.
- **Leitura:** o matiz verde de dia **não é um artefacto da máscara**. Repete-se nas três máscaras (quartil escuro,
  diferencial e vermelha). A tinta configurada (`cor_sombra` 277–289°, ver CI-NOTAS) não chega para virar o matiz
  dos píxeis sombreados, que fica dominado pelo albedo verde do chão.

## Sensibilidade ao limiar ΔL\* (1920×1080; `sensibilidade.md`, `sensibilidade.json`, `sensibilidade.py`)
Corridas novas a 2026-12-10, com o limiar 1 e com o limiar 6, nas 4 horas e sem o controlo vermelho (que já está na
principal). As medições da principal não foram refeitas.

| hora | limiar ΔL\* | px sombra % | zona cinzenta % | p5 L\* (pior) | croma | matiz | p5 · croma · matiz |
|---|---|---|---|---|---|---|---|
| 6,5 h | 1 | 72,2 | 1,84 | 16,3 (15,7) | 14,09 | 120,5° | ✔ · ✔ · ✘ |
| 6,5 h | 3 | 54,07 | 19,25 | 16,8 (15,9) | 14,12 | 120,1° | ✔ · ✔ · ✘ |
| 6,5 h | 6 | 9,5 | 62,05 | 16,0 (14,9) | 13,4 | 117,8° | ✔ · ✔ · ✘ |
| 15 h | 1 | 10,03 | 0,11 | 12,8 (8,8) | 15,77 | 127,2° | ✘ · ✔ · ✘ |
| 15 h | 3 | 9,72 | 0,42 | 13,1 (8,8) | 15,66 | 127,3° | ✘ · ✔ · ✘ |
| 15 h | 6 | 9,41 | 0,73 | 13,2 (8,6) | 15,59 | 127,3° | ✘ · ✔ · ✘ |
| 18,5 h | 1 | 59,79 | 1,62 | 13,6 (12,9) | 14,18 | 112,5° | ✘ · ✔ · ✘ |
| 18,5 h | 3 | 51,68 | 11,49 | 13,8 (12,8) | 14,2 | 112,4° | ✘ · ✔ · ✘ |
| 18,5 h | 6 | 15,93 | 46,17 | 13,0 (11,1) | 13,88 | 110,8° | ✘ · ✔ · ✘ |
| 22 h | 1 | 12,57 | 0,28 | 2,4 (2,2) | 6,76 | 254,4° | ✘ · ✔ · ✔ |
| 22 h | 3 | 11,7 | 0,98 | 2,9 (2,5) | 6,74 | 253,9° | ✘ · ✔ · ✔ |
| 22 h | 6 | 10,64 | 1,79 | 3,8 (2,7) | 6,71 | 253,6° | ✘ · ✔ · ✔ |

- **Nenhum veredicto muda entre os limiares 1, 3 e 6**, em nenhuma hora nem métrica.
- Às 15 h e às 22 h a máscara quase não depende do limiar (9,4–10,0 % e 10,6–12,6 %): a sombra está bem separada.
- Às 6,5 h e às 18,5 h (sol a 5,8°) a máscara encolhe muito com o limiar (72 → 9,5 % e 60 → 16 %). A maior parte da
  mudança é escurecimento fraco (ΔL\* mediano ≈ 4,5–5,3): o relevo e a floresta à luz rasante. Mesmo assim o p5, o
  croma e o matiz quase não se mexem (p5 16,0–16,8 e 13,0–13,8; matiz 118–120° e 111–112°). A zona cinzenta cresce
  com o limiar por construção (0,5 ≤ ΔL\* < limiar), e por isso não indica ambiguidade nova.
- **Margem frágil:** o p5 das 6,5 h cumpre na mediana com os três limiares, mas o pior quadro com o limiar 6 é 14,9,
  e a 873×393 com o limiar 3 a mediana é 15,0 exacto. O «cumpre» das 6,5 h é à justa.
- A sensibilidade só se correu a 1920×1080. A 873×393 os números da principal acompanham os de 1920×1080 com o
  mesmo sinal de veredicto em todas as linhas.

## Comparação com a VC5 (máscara «quartil escuro»), no mesmo quadro A
O p5 do quartil escuro é sempre mais baixo (13,3 / 10,9 / 8,0 / 0,1 a 1920×1080). A precisão contra a máscara
diferencial fica entre 38 e 62 %. **A diferencial muda um veredicto da VC5:** o p5 das 6,5 h passa de ✘ a ✔. Os
outros (p5 ✘ às 15 h, às 18,5 h e às 22 h; matiz ✘ de dia e ✔ de noite; croma ✔) **confirmam-se** com uma máscara
de sombra verdadeira.

## Limitações declaradas
- A captura é em memória e não com o Movie Maker. A decisão e o porquê estão acima.
- A sombra própria (N·L) não entra na máscara diferencial porque não tem interruptor. Entra só na vermelha.
- A sensibilidade é só a 1920×1080 e sem o controlo vermelho.
- Na queda do PC perdeu-se a 1.ª tentativa da sensibilidade (`sens1`, 2026-12-09 19:11). Não tinha gravado números,
  e foi refeita por inteiro a 2026-12-10 com o PC livre (GPU a 0 %, nenhum jogo aberto).

## Ficheiros
- `medicao-b3-diferencial.json`: a medição principal (4 horas × 2 resoluções, controlo vermelho, comparação com o
  quartil escuro). `corrida-b3-diferencial.log` é o registo dela (sem erros).
- `medicao-b3-diferencial-limiar1.json`, `medicao-b3-diferencial-limiar6.json`: a sensibilidade.
  `sensibilidade/limiar1/`, `sensibilidade/limiar6/`: os registos e o rumo 0 de cada hora.
- `sensibilidade.py` → `sensibilidade.md`, `sensibilidade.json` (só lê os JSON).
- `b3-diferencial_<hora>_<res>_rumo0_{LIGADAS,DESLIGADAS,VERMELHO}.jpg` e `…_MASCARA.png`: o rumo 0 de cada linha.
