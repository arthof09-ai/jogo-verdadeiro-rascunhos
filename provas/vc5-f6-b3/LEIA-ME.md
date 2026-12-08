# Volta de Código 5, item 2 — Plano 2 F6 §3: as métricas B3 no mapa da floresta, nas 4 horas

PCDANASA, conta 1, 2026-12-08. Base `45ab986`. Godot 4.7.2, `gl_compatibility`, NVIDIA GeForce RTX 4060.
É **só medição**: não mudou nenhum valor do ciclo nem do clima. O mapa foi medido **tal como está**.

## Como se mediu
- Ferramenta: `rascunhos/cliente/cenas/arena/ferramentas/medir_b3_horas.gd` (precisa de janela):
  `godot --path rascunhos/cliente -s res://cenas/arena/ferramentas/medir_b3_horas.gd -- --pasta=<pasta> --etiqueta=b3-4horas`
- Cena: a arena da jogadora a sério (`arena.tscn`, sem servidor), com o mapa da floresta como campo. Quatro figuras
  de pé em seco perto do meio: Heroína e Aliada (marcador 2,25 m), Orc (marcador 3,60 m), Lobo (marcador-lobo 1,35 m),
  nas casas (23,24), (26,23), (27,26) e (24,27). São os marcadores do site, porque nenhuma ficha tem GLB.
- Câmara **Fixa, zoom 1,5** (o padrão da mesa), inclinação 55°, **8 orientações** (rumo 0°, 45° … 315°).
  Resoluções **1920×1080** e **873×393** (o viewport do telemóvel em `arte/README.md`).
- Horas: **6,5 h · 15 h · 18,5 h · 22 h**, com o relógio parado em cada uma. Lua cheia (a idade inicial do ciclo),
  primavera, sem clima.
- A HUD (CanvasLayer) fica escondida: mede-se o tabuleiro 3D. Os nomes 3D ficam.
- Por orientação: 30 quadros de chamadas e 3 pares de quadros (normal + depuração). No quadro de depuração cada
  figura é pintada de uma cor-chave sem luz nem névoa (o «passe de depuração: figuras a branco» do B3, com uma cor
  por figura para as separar) e o céu sai magenta. As máscaras vêm dele; os números vêm do quadro normal.
  Por hora e resolução: 240 quadros de chamadas, 24 quadros de imagem e 96 quadros-figura de silhueta.

### Definições (as do `arte/README.md` §«Métricas B3», e o que esta medição teve de fixar)
- **L\***: CIE L\* (D65) do sRGB do quadro. **Píxeis de jogo** = tudo o que não é céu.
- **Sombra**: o B3 não define a máscara da sombra. Aqui é **o quartil escuro dos píxeis de jogo** de cada quadro
  (L\* ≤ p25). Critérios: p5 de L\* da sombra **≥ 15 de dia e ≥ 10 de noite**. A tabela dá a **mediana** dos 24
  quadros (e o pior quadro no JSON). Croma (mediana) **≥ 6**, com matiz (mediana circular) **entre 230° e 320°**.
- **L\* < 5**: o B3 pede **nenhum** píxel de jogo abaixo de 5. Dá-se a percentagem.
- **Silhueta**: contraste (L1 + 0,05)/(L2 + 0,05) entre a luminância relativa média da figura e a de um anel de
  12 px à volta (dilatação quadrada, sem píxeis de figura). Critério: **≥ 2,0 em ≥ 95 % dos quadros-figura**.
- **Chamadas**: `RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME` (todas as passagens, sombras incluídas). Critério:
  **p95 ≤ 150**.

## A tabela (números do `medicao-b3-4horas.json`; ✔ cumpre · ✘ falha medida)

| hora | res. | sombra p5 L\* (limiar) | croma sombra | matiz sombra | píxeis L\*<5 | silhueta ≥2,0 (mín · p5 · mediana) | chamadas p50 / p95 |
|---|---|---|---|---|---|---|---|
| 6,5 h madrugada | 1920×1080 | 13,3 (≥15) ✘ | 13,6 ✔ | 121,8° ✘ | 0,02 % ✘ | **0,0 %** (1,002 · 1,012 · 1,25) ✘ | 108 / **113** ✔ |
| 15 h dia | 1920×1080 | 11,0 (≥15) ✘ | 17,6 ✔ | 116,2° ✘ | 0,23 % ✘ | **34,4 %** (1,254 · 1,355 · 1,82) ✘ | 108 / **113** ✔ |
| 18,5 h entardecer | 1920×1080 | 8,1 (≥15) ✘ | 12,9 ✔ | 113,0° ✘ | 0,59 % ✘ | **0,0 %** (1,008 · 1,011 · 1,15) ✘ | 108 / **113** ✔ |
| 22 h noite | 1920×1080 | 0,1 (≥10) ✘ | 6,6 ✔ | 254,4° ✔ | 6,62 % ✘ | **15,6 %** (1,087 · 1,158 · 1,53) ✘ | 115 / **120** ✔ |
| 6,5 h madrugada | 873×393 | 12,1 (≥15) ✘ | 12,7 ✔ | 121,1° ✘ | 0,01 % ✘ | **18,8 %** (1,208 · 1,209 · 1,53) ✘ | 109 / **113** ✔ |
| 15 h dia | 873×393 | 7,7 (≥15) ✘ | 15,0 ✔ | 124,2° ✘ | 0,23 % ✘ | **46,9 %** (1,375 · 1,461 · 1,84) ✘ | 109 / **113** ✔ |
| 18,5 h entardecer | 873×393 | 6,2 (≥15) ✘ | 11,8 ✔ | 112,0° ✘ | 0,69 % ✘ | **0,0 %** (1,064 · 1,112 · 1,28) ✘ | 109 / **113** ✔ |
| 22 h noite | 873×393 | 0,1 (≥10) ✘ | 6,1 ✔ | 262,8° ✔ | 9,30 % ✘ | **0,0 %** (1,011 · 1,035 · 1,38) ✘ | 116 / **120** ✔ |

Em nenhum quadro alguma figura saiu da imagem (0 de 96 em todas as linhas).

## Leitura (sem disfarce)
- **Chamadas: cumpre nas 4 horas**, nas duas resoluções (p95 113–120, máximo 120). De noite são +7 chamadas (p50 108 → 115).
- **Silhueta: falha nas 4 horas.** A figura de pedra (`817c73`) tem quase a mesma luminância do chão à volta. De dia
  distingue-se pela **cor** (pedra rosada sobre relva verde, ver as capturas), mas o critério B3 mede só
  **luminância**. A noite é tratada no item 3 (D-AUD-13). A falha de dia e de crepúsculo fica registada; corrigi-la
  é mexer na cor das figuras ou na luz do dia, e a ordem não o autoriza.
- **Sombra: falha o p5 de L\* nas 4 horas e o matiz nas 3 horas de luz.** As sombras do mapa são **verdes**
  (matiz 112–124°) de dia. De noite são azuis (254–263°, dentro do critério), mas muito escuras (p5 ≈ 0, e 6,6–9,3 %
  dos píxeis de jogo com L\* < 5). A sombra é a tinta do ciclo e dos shaders do mapa (`cor_sombra` do `ciclo_dia.gd`),
  e essa tabela não se toca nesta volta.
- **Ressalva da definição da sombra**: a máscara «quartil escuro» é desta medição. Uma máscara de sombra
  verdadeira (projectada e própria) pode dar números diferentes. O p5 do quartil escuro é o p1,25 do quadro todo,
  por isso é um critério exigente.
- O FPS no telemóvel do Mestre (o resto do F6 §3) não é medível aqui: precisa do link da V1.0 no aparelho dele.

## Ficheiros
- `medicao-b3-4horas.json`: todos os números, com mediana e pior quadro, a silhueta por figura e o estado do
  ciclo em cada hora (`sol_energia`, `lua_energia`, `noite`, cores).
- `corrida-b3-4horas.log`: o registo da corrida (16 linhas, sem erros).
- `b3-4horas_<hora>_<res>_rumo0.jpg`: o quadro normal no rumo 0 de cada hora e resolução.
  `…_DEPURACAO.jpg` (só a 1920×1080): o quadro das máscaras, gravado em PNG e convertido para JPG 92 % para o
  repositório. As cores-chave lêem-se, mas a medição usou a imagem sem perdas, em memória.
- A ferramenta ganhou depois a opção `--reforco=a,l` (calibração do item 3). Sem ela, faz o mesmo que fez nesta
  corrida.
