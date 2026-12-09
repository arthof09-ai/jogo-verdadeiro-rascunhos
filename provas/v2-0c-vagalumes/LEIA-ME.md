# V2.0c (Plano 2, F6 §4): os vagalumes, feitos DE RAIZ no mapa

2026-12-09, conta 1. Base `09bd2f2` (ramo `fable/integracao-50`). Godot 4.7.2, `gl_compatibility`, NVIDIA GeForce
RTX 4060. A premissa antiga («passar os vagalumes da Clareira para o mapa») era falsa
(`provas/vc5-f6-vagalumes/LEIA-ME.md`, `ERRATA-PLANO-2-V2.0c.md`): esta entrega **cria** o efeito.

## O que se fez
- `rascunhos/cliente/arte/clima/vagalumes.gd` + `vagalumes.gdshader` (novos): **mais uma nuvem do sistema de
  partículas do clima**, e não um sistema paralelo. O nó `Vagalumes` é filho do `Clima`: nasce, segue o perfil
  gráfico (`clima.perfil`) e morre com ele. É uma MultiMesh de cartões com a conta toda no vértice. Os pesos vêm de
  `Integrador.sortear` / `Integrador.empacotar` e lêem-se com `clima_pesos` (`clima_comum.gdshaderinc`). A
  contagem visível é `visible_instance_count`, e o movimento sai de acumuladores somados quadro a quadro (a lição
  da REF_85).
- `rascunhos/cliente/cenas/arena/campo_da_mesa.gd` (`ligar_clima`): `Vagalumes.de(clima).ligar(mapa.ciclo, zona,
  altura_chao)`. É o mesmo código nas duas arenas (a da jogadora e a do Mestre), e o mapa refeito não os duplica.
- **A hora** vem do relógio do mundo (`ciclo_dia.gd`): `escuro = max(noite, crepúsculo com o sol abaixo de ~14°)`.
  De noite aparecem todos (110 · 200 · 300 por perfil) com o brilho cheio. De dia ficam 12 %, aditivos e ténues,
  por isso sobre a relva clara quase não se vêem.
- **O movimento** (lei do movimento único, tal como a ordem a define, porque o repo não a tem escrita): deriva
  lenta e contínua em 3 canais, com rumos que rodam a ritmos incomensuráveis e modulados. Cada vagalume mistura os
  canais com os seus pesos e o seu ângulo, por isso não há período. Os vagalumes vagueiam à volta do seu sítio e
  voam a 0,30–2,10 m acima do relevo (a altura do chão chega ao vértice numa grelha 64×64).
- **Não toquei** em `FLUTUA_M`, na água, no contraste da noite nem nas luzes. Os vagalumes são aditivos, sem luz e
  sem névoa, e não acrescentam nenhuma `Light`.
- Testes: `testes/rodar_testes.gd`, «V2.0c: os vagalumes», com 12 verificações (hora, perfil, uma chamada,
  continuidade, limites, sem repetição).

## A medição (antes/depois, as mesmas 3 horas)
Usei a ferramenta da B3 da Volta 5, sem mudanças (`cenas/arena/ferramentas/medir_b3_horas.gd`), com a arena da
jogadora, o mapa da floresta, câmara Fixa com zoom 1,5, 8 orientações e 240 quadros de chamadas por hora e
resolução: `--horas=15,18.5,22 --res=1920x1080,873x393`.
- **Antes** = a base `09bd2f2` (numa worktree, sem vagalumes).
- **Depois** = esta entrega.
- As duas corridas foram seguidas, no mesmo PC.

| hora | res. | chamadas p50 / p95 / máx ANTES | DEPOIS | Δ |
|---|---|---|---|---|
| 15 h dia | 1920×1080 | 108 / 113 / 113 | 109 / 114 / 114 | **+1** |
| 18,5 h entardecer | 1920×1080 | 108 / 113 / 113 | 109 / 114 / 114 | **+1** |
| 22 h noite | 1920×1080 | 115 / 120 / 120 | 116 / 121 / 121 | **+1** |
| 15 h dia | 873×393 | 109 / 113 / 113 | 110 / 114 / 114 | **+1** |
| 18,5 h entardecer | 873×393 | 109 / 113 / 113 | 110 / 114 / 114 | **+1** |
| 22 h noite | 873×393 | 116 / 120 / 120 | 117 / 121 / 121 | **+1** |

O orçamento é de **≤ 150 chamadas** e o pior p95 é 121, por isso cumpre. As outras métricas B3 (sombra, croma,
silhueta, L\*<5) ficam iguais ao antes, com diferenças no ruído (ver os dois JSON).

## Ficheiros
- `depois/depois-v2-0c_<hora>_<res>_rumo0.jpg`: **as capturas para o olho do Mestre**, às 3 horas, na resolução
  dele (1920×1080) e no viewport do celular dele (873×393).
- `antes/antes-v2-0c_<hora>_<res>_rumo0.jpg`: o mesmo enquadramento sem vagalumes, para comparar.
- `antes|depois/medicao-*.json`: todos os números. `corrida-*.log`: o registo das corridas, com a pasta de saída
  redigida para `<pasta>`.
- Os quadros de depuração da B3 não foram cometidos: só servem às máscaras da silhueta.

A palavra final sobre o aspecto é do olho do Mestre. Os valores afináveis são a cor, o tamanho, a contagem por
perfil e a fracção de dia, e estão no topo de `vagalumes.gd`.
