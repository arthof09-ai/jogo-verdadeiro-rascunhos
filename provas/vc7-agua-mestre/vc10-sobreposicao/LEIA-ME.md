# VC10 item 4 — a água no ecrã do Mestre: a sobreposição corpo × anel+nome, quantificada

Data: 2026-12-08. Volta de Código 10, item 4 (follow-up da conferência da Volta 7). **Não mexi** em valores da água nem
em `FLUTUA_M`. O guião só lê, e confere que cada figura bóia a `FLUTUA_M` 1,25 como antes.

## O que faltava

Na VC7 item 4 (`../contagens.txt`) a soma corpo + anel+nome difere da figura inteira em ≤ 0,3 %
(heroína 1676 + 3618 − 5277 = **+17**; orc 3872 + 3913 − 7786 = **−1**; lobo 108 + 2033 − 2143 = **−2**), e ninguém
sabia de quê. As contagens eram só números. Não havia maneira de ver que píxeis contavam nas duas partes.

## Como se mediu

Guião novo `rascunhos/cliente/testes/agua_mestre_sobreposicao.gd`. Herda de `agua_mestre.gd`, que **fica como
estava**. Usa a mesma mesa (mestre.tscn, rodada 4, a vez da heroína, as 3 figuras na funda do lago), a mesma câmara, a
mesma zona por figura e o mesmo filtro (antes → sem a parte → depois, só os píxeis estáveis, soma RGB > 0,12). A
diferença é que cada contagem guarda **o conjunto** dos píxeis. Por figura:

- **C** = corpo (`Marcador/Pivo`);
- **A** = anel + nome (`Marcador/Anel` + `Rotulo` transparente; na figura da vez também o `AnelDaVez`);
- **K** = contacto sozinho (`Marcador/Contacto`, a sombra no chão);
- **W** = figura inteira (corpo + anel + contacto + nome).

Regista-se **C∩A**, a sobreposição (o píxel muda ao esconder o corpo **e** ao esconder as marcas), e os dois restos
que a água deixa: **W \ (C∪A)** (só mudou com tudo escondido) e **(C∪A) \ W** (mudou numa parte e não na inteira). O
guião confere, píxel a píxel, a identidade

    C + A − W = |C∩A| − |W \ (C∪A)| + |(C∪A) \ W|

Correu com janela (1280×720, Godot 4.7.2, gl_compatibility), fora do ecrã de quem usa o PC: numa sessão sem ecrã e
com a janela fora da área visível. A placa é outra (**AMD Radeon RX 7900 XTX**; a VC7 foi numa RTX 4060), por isso os
números absolutos diferem alguns píxeis dos da VC7. Três corridas, todas **11 de 11**, rc 0.

## Resultado (`contagens-corrida-{1,2,3}.txt`)

| figura | C | A | W | C+A−W | **C∩A (sobreposição)** | W \ (C∪A) | (C∪A) \ W |
|---|---|---|---|---|---|---|---|
| Heroína Teste (a da vez) | 1690 / 1690 / 1690 | 3646 / 3646 / 3647 | 5307 / 5309 / 5308 | +29 / +27 / +29 | **24 / 24 / 24** (0,45 % de W) | 4 / 4 / 4 | 9 / 7 / 9 |
| orc | 3883 / 3883 / 3883 | 3919 / 3934 / 3916 | 7810 / 7817 / 7800 | −8 / 0 / −1 | **7 / 7 / 7** (0,09 % de W) | 32 / 22 / 27 | 17 / 15 / 19 |
| lobo | 142 / 142 / 141 | 2028 / 2035 / 2027 | 2176 / 2177 / 2176 | −6 / 0 / −8 | **1 / 1 / 1** (0,05 % de W) | 18 / 11 / 18 | 11 / 10 / 9 |

K = 0 nas três figuras e nas três corridas. Na água o jogo **esconde** o Contacto (o guião regista «contacto false»
à partida), por isso a figura inteira é, na prática, corpo + anel + nome.

**Onde fica a sobreposição** (caixas em píxeis reais, iguais nas três corridas):
- heroína: C∩A em `(382, 279)`, 30×37. É o **cimo do corpo** (corpo em `(379, 279)`, 39×62), onde o nome «Heroína
  Teste» passa por cima da cabeça. São 24 px.
- orc: C∩A em `(231, 310)`, 27×9. É a **base do corpo**, à tona, onde o anel cruza o corpo (corpo em `(202, 237)`,
  61×106, até y = 342). São 7 px.
- lobo: 1 px em `(383, 227)`, no **cimo** do pouco corpo que se vê (corpo em `(381, 227)`, 13×16), junto ao nome.

## O que isto diz das somas da VC7

A diferença C + A − W tem duas partes:
1. **a sobreposição real**, fixa e reprodutível: 24 / 7 / 1 px (a mesma nas três corridas);
2. **o resto da água**, que varia de corrida para corrida: `W \ (C∪A)` e `(C∪A) \ W` andam entre 4 e 32 px. São píxeis
   que passam o filtro de estabilidade numa sequência de capturas e não na outra, porque cada contagem tem o seu antes e
   o seu depois.

Nas corridas daqui, C + A − W vai de −8 a +29 px (≤ 0,55 % de W). O ±0,3 % da VC7 é compatível com isto: a
sobreposição real (fixa e pequena) mais o resto da água (que muda o sinal). A conclusão da VC7 fica de pé, porque
as partes medidas não se sobrepõem de forma que pese: o maior caso é a heroína, 24 px, 1,4 % do corpo dela.

## Repetição do guião da VC7 aqui

Para comparar com a mesma placa, corri também `agua_mestre.gd` tal como está:
`agua_mestre-vc7-repetido-aqui.contagens.txt` e `.log`, **22 de 22**. Deu 1678 | 3621 | 5274; 3874 | 3927 | 7789;
117 | 2033 | 2154. O ruído na zona deu 0 nas três. O ruído **bruto** no tabuleiro deu 63 px (na corrida da VC7 deu
7617; ver `../ERRATA-VC7-ITEM4.md`). É um número da corrida, não da cena, e nenhuma verificação depende dele.

Nota de método: na primeira versão deste guião, o «mostrar» ligava o Contacto à força, e a contagem W seguinte apanhava
~800 px de uma sombra que o jogo não desenha na água. A versão cometida repõe o estado de origem de cada nó. O
`agua_mestre.gd` da VC7 também liga o Contacto no «mostrar», mas só na última contagem de cada figura, por isso não pesa
nas contagens dele.

## Ficheiros

- `contagens-corrida-{1,2,3}.txt` e `agua_mestre_sobreposicao.corrida-{1,2,3}.log`: as três corridas.
- `mestre-lago-sobreposicao-mascara.png` (corrida 1, só o tabuleiro): vermelho só corpo, azul só anel + nome,
  **magenta os dois** (a sobreposição), amarelo só na figura inteira, branco numa parte e não na inteira.
- `agua_mestre-vc7-repetido-aqui.*`: a repetição do guião da VC7.
- Headless, o guião sai com 0 e diz que não contou. Por isso não entra no CI, que é headless (como o da VC7).
