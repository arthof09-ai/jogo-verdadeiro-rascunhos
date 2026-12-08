# ERRATA — VC7 item 2 (números de dano medidos na janela): o limiar do `_casar`, a palavra «casa» a 1440p e o controlo a 720p

Data: 2026-12-08. Volta de Código 10, item 3 (follow-up da conferência da Volta 7). Ficheiro novo: o `LEIA-ME.md`
desta pasta **não foi editado**. Os números abaixo vêm de `medidas-antes.txt` e `medidas-depois.txt`, aqui ao lado, e
do guião `rascunhos/cliente/testes/medir_numero_dano.gd`, tal como foram cometidos em `c3a594b`. Não houve medida nova.

## 1. O limiar que o LEIA-ME não declara: `dif <= 2`

O LEIA-ME (Método, ponto 3) diz que o tamanho medido é o intervalo de tamanhos da referência «cuja tinta **casa**».
Lido assim, parece igualdade. O guião não faz isso:

- `_casar` (`medir_numero_dano.gd:161`) devolve **sempre** os tamanhos de referência mais próximos da tinta medida.
  A distância é `|ΔL| + |ΔA|`, em píxeis. A função devolve `[menor, maior, dif]`, sem limite nenhum.
- A aceitação está noutro sítio: `_ok(dif <= 2, …)` (`medir_numero_dano.gd:299`). **A tinta «casa» quando a
  referência mais próxima está a 2 px ou menos, somando a largura e a altura.** Com `dif` 1 ou 2, a tinta não é
  igual a nenhuma referência.

Os `dif` registados: antes, 0 / 0 / 0; depois, 0 / 0 / **1** (720p / 1080p / 1440p). Os seis controlos sem contorno
dão todos 0. O limiar `<= 2` nunca foi preciso por inteiro, mas é ele que decide e não estava escrito.

## 2. A 1440p (depois) a tinta não «casa» com nenhuma referência

Na linha `(2560, 1440)` de `medidas-depois.txt`, a tinta do «7» tem **16×22** px. Nenhum tamanho da referência dá
16×22 (tabela no fim do mesmo ficheiro):

| referência | tinta | distância a 16×22 |
|---|---|---|
| 30 e 31 | 15×22 | 1 (L) |
| 32 e 33 | 16×23 | 1 (A) |

O «30–33» da tabela do LEIA-ME **não é um casamento**. São os quatro tamanhos **mais próximos**, todos a 1 px.
Onde se lê que a tinta «casa» com 30–33 a 2560×1440, leia-se: **a referência mais próxima está a 1 px (L+A); o tamanho
medido fica entre 30 e 33 px, sem referência igual.**

A conclusão não muda: o intervalo 30–33 está todo dentro de 28–36, e `font_size × _escala` = 33,33 cabe nele (±1).
Nas outras cinco linhas (antes e depois, 720p e 1080p, e antes a 1440p) a tinta é igual a uma referência (`dif` 0),
e aí «casa» está certo.

## 3. O controlo a 720p inverte-se em 1 px: a explicação «o contorno come um píxel» não se sustenta

O Achado do LEIA-ME tira do controlo sem contorno, a 720p **antes**, esta explicação: «O contorno de 4,67 px come mais
um píxel ao preenchimento visível». Os números da mesma corrida desmentem-na quando se olha para o **depois** e para as
outras resoluções:

| corrida | janela | número do jogo (com contorno) | controlo (sem contorno) | quem é maior |
|---|---|---|---|---|
| antes | 1280×720 | 13×18 → 26 | 13×19 → 27 | o controlo (+1 px em A) |
| **depois** | **1280×720** | **15×22 → 30–31** | **14×21 → 28–29** | **o jogo** (+1 px em L e em A) |
| antes | 1920×1080 | 17×26 → 36 | 17×26 → 36 | iguais |
| depois | 1920×1080 | 17×25 → 34 | 17×25 → 34 | iguais |
| antes | 2560×1440 | 17×26 → 36 | 17×25 → 34 | o jogo (+1 px em A) |
| depois | 2560×1440 | 16×22 → 30–33 | 16×23 → 32–33 | o controlo (+1 px em A) |

Na mesma resolução (720p), o sinal **inverte-se** entre o antes e o depois. Se o contorno comesse um píxel ao
preenchimento, o número com contorno seria sempre igual ou menor do que o controlo, e no depois a 720p é maior.

A explicação compatível com o código e com os dados (não a isolei com uma medida nova):
- O contorno não é a causa. A tinta é a maior componente de píxeis a ≤ 0,25 por canal do magenta
  (`caixa_da_tinta`, `medir_numero_dano.gd:77`). Nos dois casos a borda do «7» mistura-se com a mesma cor: no jogo com
  o contorno, no controlo com o fundo liso da cor do contorno (`fundo.color = ls.outline_color`).
- O que muda entre os dois é a **posição do «7» na grelha de píxeis**. O controlo está em
  `fundo.position + (0,4; 0,2) × font_size` (`medir_numero_dano.gd:275`) e o rótulo do jogo está onde o HUD o põe.
  Depois da escala do ecrã (0,6667 a 720p, 1,3333 a 1440p), as duas posições caem em fracções de píxel diferentes.
  A caixa da tinta antialiasada de um mesmo algarismo varia ±1 px conforme essa fracção.
- Por isso, uma diferença de 1 px entre o controlo e o jogo está **dentro da resolução da medida**, para cima ou para
  baixo. Não serve para atribuir um píxel ao contorno. A 1080p (escala 1, posições inteiras) os dois dão iguais, o que
  bate com isto.

O que fica de pé no Achado: a 720p **antes** o número saía da gama por baixo. Tanto o jogo (26) como o controlo (27)
estão abaixo de 28, por isso a correcção (`NUMERO_DANO_ALVO_MIN_PX` / `MAX_PX`, alvo no meio da gama) continua
justificada. Onde se lê «O contorno de 4,67 px come mais um píxel ao preenchimento visível», leia-se: **o controlo e o
número do jogo diferem 1 px, com sinal que muda entre corridas e resoluções, o que está dentro da resolução da medida.
Os dados não atribuem esse píxel ao contorno.**
