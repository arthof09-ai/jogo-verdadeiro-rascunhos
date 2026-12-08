# Volta de Código 5, item 3: Plano 2 F6 §2 (D-AUD-13, parte executável). O contraste do tabuleiro de noite

PCDANASA, conta 1, 2026-12-08. Critério da casa (F5): silhueta com contraste **≥ 2,0 em ≥ 95 % dos quadros**,
também de noite. A medição usa a mesma ferramenta, a mesma cena e as mesmas definições do item 2
(`provas/vc5-f6-b3/LEIA-ME.md`).

## Antes (o mapa tal como estava, `provas/vc5-f6-b3/medicao-b3-4horas.json`)
| 22 h | silhueta ≥ 2,0 | mín · p5 · mediana |
|---|---|---|
| 1920×1080 | **15,6 %** ✘ | 1,087 · 1,158 · 1,53 |
| 873×393 | **0,0 %** ✘ | 1,011 · 1,035 · 1,38 |

**Falha.** À noite a figura de pedra ficava quase com a luminância do chão ao luar.

## Porque é que a correcção é só de luz
- Todos os shaders do mapa (`mapa/floresta/shaders/*.gdshader`: terreno, relva, hastes, copa, sólido, marco, água…)
  são `render_mode unshaded`. Pintam a sua própria luz a partir do estado do ciclo.
- As luzes da cena (o **Sol** e a **Lua**, que são DirectionalLight3D, e a **luz ambiente** do WorldEnvironment)
  só tocam nos materiais com luz, ou seja, nas **figuras**.
- Logo, mexer na intensidade dessas luzes muda a figura e não muda o chão, o céu, a névoa, a tabela do ciclo nem
  o clima.

## A correcção (`rascunhos/cliente/mapa/floresta/campo_floresta.gd`)
Em `aplicar_ciclo()`, duas intensidades que já existiam passam a ter um reforço nocturno, pesado pelo `noite` do
ciclo (0 de dia, 1 na noite cerrada):
- `env.ambient_light_energy = 0,9 × (1 + 40 × noite)` (antes: 0,9 fixo; o 0,9 passou a ser a constante
  `AMBIENTE_ENERGIA`);
- `lua.light_energy = lua_energia × (1 + 6 × noite)` (antes: `lua_energia`).

Os reforços são `@export` (`reforco_noite_ambiente = 40`, `reforco_noite_lua = 6`). **Não se tocou** em
`ciclo_dia.gd` (as cores, o `LUA_ENERGIA`, a duração do dia), em `clima_arena.gd` nem em nenhum shader. Nenhuma
posição de luz mudou. Vale para os dois ecrãs (jogadora e Mestre), porque ambos montam o mesmo mapa.

### Calibração (22 h, 1920×1080, 1 amostra por rumo, 32 quadros-figura; `calibracao-22h.log`)
| (ambiente, lua) | ≥ 2,0 | mín |
|---|---|---|
| (4, 0) | 0,0 % | 1,012 |
| (10, 0) | 0,0 % | 1,000 |
| (20, 0) | 46,9 % | 1,312 |
| (4, 3) | 34,4 % | 1,006 |
| (10, 3) | 50,0 % | 1,107 |
| (16, 3) | 65,6 % | 1,391 |
| (10, 8) | 68,8 % | 1,314 |
| (16, 6) | 75,0 % | 1,525 |
| (16, 10) | 87,5 % | 1,680 |
| **(40, 6)** | **100 %** | **2,508** |
| (40, 10) | 100 % | 2,623 |
| (80, 10) | 100 % | 3,587 |

Uma luz fraca primeiro **baixa** o contraste, porque a figura escura passa pela luminância do chão, e só depois o
sobe. A luz ambiente sozinha precisa de muito, porque a cor do céu à noite é escura (`21305b`). A lua sozinha
acende só um lado, e nos rumos que vêem o lado de trás a figura escurecia. Escolhi o menor par testado com 100 %.

## Depois (`medicao-depois-4horas.json`: 4 horas × 2 resoluções × 8 rumos × 3 amostras, 96 quadros-figura)
| hora | res. | `noite` | silhueta ≥ 2,0 | mín · p5 · mediana | por figura (ok/24, mín) |
|---|---|---|---|---|---|
| **22 h** | 1920×1080 | 1,0 | **100 %** ✔ | 2,512 · 2,522 · 4,09 | 24 / 2,66 · 24 / 2,51 · 24 / 3,08 · 24 / 2,76 |
| **22 h** | 873×393 | 1,0 | **100 %** ✔ | 3,071 · 3,143 · 5,07 | 24 / 3,14 · 24 / 3,07 · 24 / 3,24 · 24 / 3,23 |
| 6,5 h | 1920×1080 | 0 | 0,0 % (igual ao antes) | 1,002 · 1,012 · 1,25 | — |
| 15 h | 1920×1080 | 0 | 34,4 % (igual) | 1,253 · 1,352 · 1,82 | — |
| 18,5 h | 1920×1080 | 0 | 0,0 % (igual) | 1,009 · 1,012 · 1,15 | — |
| 6,5 h | 873×393 | 0 | 18,8 % (igual) | 1,207 · 1,21 · 1,53 | — |
| 15 h | 873×393 | 0 | 46,9 % (igual) | 1,375 · 1,458 · 1,83 | — |
| 18,5 h | 873×393 | 0 | 0,0 % (igual) | 1,065 · 1,112 · 1,28 | — |

Figuras: 0 = Heroína, 1 = Aliada, 2 = Orc, 3 = Lobo.

**De noite (22 h) cumpre:** 100 % ≥ 2,0 nas duas resoluções, com mínimo 2,51. De dia e ao crepúsculo `noite` = 0
e os números ficam iguais ao antes (as diferenças são do vento na relva entre corridas): continuam a falhar, como
o item 2 regista, e não são desta ordem. As chamadas (p95 113 de dia e 120 de noite), a sombra e o L\* < 5 não
mudam: o chão não é tocado.

## Pontos para o coordenador e para o olho do Mestre
1. **Aspecto.** Com o reforço, as figuras-marcador ficam **claras, quase brancas, ao luar**. O lado da lua satura, e
   a cor da pedra (`817c73`) perde-se de noite. Compare-se `depois-4horas_22,0_1920x1080_rumo0.jpg` com
   `../vc5-f6-b3/b3-4horas_22,0_1920x1080_rumo0.jpg`. A ordem autorizava mexer nas intensidades, e o critério
   cumpre-se assim. Se o Mestre preferir a figura escura sobre chão claro, o caminho é outro (baixar a luz das
   figuras), e não o medi.
2. **Não medido:** só se mediu com **lua cheia** (a idade inicial do ciclo). Na lua nova `lua_energia` = 0, e só
   fica a ambiente ×41. Pela calibração, a ambiente sozinha a ×21 deu 46,9 %, por isso é provável que **falhe na
   lua nova**. A transição do crepúsculo (`noite` entre 0 e 1, ~19–20 h) também não foi medida.
3. Com um GLB verdadeiro (V3.1), a albedo muda e os números também. Medir de novo com a mesma ferramenta.

## Outros efeitos no repo
- `rascunhos/servidor/dados/terreno-floresta.json` foi refeito com `exportar_terreno.gd`, porque o pacote regista
  o SHA das fontes do cliente e o `campo_floresta.gd` mudou. Só muda o cabeçalho (1 linha), e o `--conferir` dá
  EM DIA.
- `medir_b3_horas.gd`: corrigido o resumo `por_figura`, que no item 2 saía vazio porque o `PackedFloat32Array` é
  passado por valor. As métricas da tabela do item 2 não dependiam dele. Ganhou também a opção `--reforco=a,l`.
