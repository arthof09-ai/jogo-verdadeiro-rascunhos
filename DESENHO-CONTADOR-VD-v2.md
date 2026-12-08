# DESENHO — Contador de Vantagem/Desvantagem na tela (frente C-VD) — v2

- **Origem:** ideia e palavra do Mestre, 06/11/2026 às 09:17, refinada
  por ele às 09:20 (chat do jogo). A ideia é dele à letra; o desenho
  decide a forma dentro dela.
- **Estado:** DESENHO (só papel). Nenhum código. **Versão 2 —
  GOVERNANTE.** A v1 foi adoptada **com emendas** pela bancada
  (sentença `SENTENCA-CONTADOR-VD.md`, SHA-256 `e567cc2b…`:
  **ADOPTA COM EMENDAS EM-VD-01…18**, das quais 7 são condições —
  02, 05, 06, 08, 09, 10, 11). Esta v2 incorpora as 18 emendas à
  letra das suas sedes e ainda a **EM-VD-19 — cobertura total**,
  da palavra do Mestre de 06/11/2026 às 09:38 (posterior à bancada;
  fonte nomeada no apêndice). A v1 fica **intacta** como registo
  (`DESENHO-CONTADOR-VD.md`, 29.380 B, SHA-256 `818ee1d2…`); é
  este texto que governa. O **apêndice de adopção** (fim do
  ficheiro) diz onde vive cada EM-VD nesta v2.
- **As perguntas P-VD-1…4 continuam por responder** — são do
  Mestre, e esta v2 não responde a nenhuma. As EM-VD-05/06 só
  enriquecem o **facto** que acompanha a P-VD-1 (§6, §9), como a
  sentença manda.
- **Ficheiro governante:** este, em
  `files/DESENHO-CONTADOR-VD-v2.md` da goal do jogo (cópia de
  trabalho na missão `~/workspace/contador-vd/`).
- **Frentes vizinhas:** capítulo do tiro (`DESENHO-C42-v2.md` — o livro
  de fontes e a função única `contextoDeTiro`); Superfície do Mestre
  (`DESENHO-SUPERFICIE-MESTRE.md` — briefing H10); prévia de tiro e
  magia (ideia dele das 09:18, frente separada — este desenho só lhe
  deixa a costura, §7.4); machucado visível C-43 (sem interacção, §7.5).

## 0. A ideia dele, à letra

Das 09:17: um contador num canto da tela com o número zero; com
desvantagem, o número aumenta e fica **vermelho** (um, dois, três,
quatro); com vantagem, fica **verde**. «Desse jeito as personagens
sempre vão saber quando elas estão com vantagem, quando elas estão
com desvantagem.» Passar o mouse por cima — ou o dedo, «só apertar» —
explica **porquê**: porque está com desvantagem, porque está com
vantagem.

Do refinamento das 09:20 (**forma governante**): o contador é uma
**caixinha estilizada** no padrão do layout do jogo. Dentro dela,
**em cima a palavra do estado** — NEUTRO · VANTAGEM · DESVANTAGEM —
que muda com o estado e ganha a cor dele; **embaixo o número**, «um
pouquinho grandezinho», verde ou vermelho conforme o estado; no
neutro, 0 sem cor. O tom exacto do vermelho e do verde é escolha de
arte da casa («vê tu qual a melhor opção») — proposto e fundamentado
em §1.3.

## 1. A caixa

### 1.1 Anatomia

Uma caixa só, na linguagem visual da HUD (Dunloc): fundo
**`--painel-denso`** (alfa ≥ .95 — o fundo da ficha aberta; a v1
mandava `--painel`, translúcido a .55, e a garantia de legibilidade
que prometia media-se falsa: ver §1.3, EM-VD-10), borda de 1 px
`--linha` (ouro), cantos arredondados de 10–11 px — a mesma
gramática da plaquinha da personagem e dos botões de canto.
Dentro, duas linhas centradas:

- **Linha da palavra:** NEUTRO / VANTAGEM / DESVANTAGEM, em maiúsculas
  com espaçamento de letra, no estilo dos rótulos da HUD (10–11 px).
  A palavra **é** o estado — quem a lê não precisa da cor.
- **Linha do número:** o líquido em algarismos, «um pouquinho
  grandezinho» — 26–30 px, peso forte, na família tipográfica dos
  números da HUD. Sem sinal `+`/`−`: a direcção já vai na palavra e
  na cor; o número é só a grandeza (quantos níveis).

**Tamanho medido (EM-VD-09):** a palavra DESVANTAGEM a 10–11 px com
o espaçamento de letra da HUD mede **93–102 px** (84 px mesmo sem
espaçamento nenhum); com o `padding` da gramática da casa (10 px de
cada lado, como o `#fichachip`), a caixa real mede **~113–122 px de
largura** — a v1 dizia ~72 px: media a palavra sem o espaçamento e
sem o padding, um erro de ~55% que contaminava a conta da sede (§2).
Altura: **~62–70 px** (palavra ~13 px + número 26–30 px + paddings
e respiros da gramática). A regra de ouro fica a mesma, agora
honesta: **a palavra nunca encolhe** — se apertar, a caixa cresce
em largura. Alvo de toque: a caixa inteira, sempre ≥ 44 px em cada
dimensão. **Camada (z-index): 20** — o ladrão completo está em §2
(EM-VD-13).

### 1.2 O zero e o neutro

No neutro a caixa mostra **NEUTRO** e **0**, os dois em **pergaminho
sem cor** (o tom de texto neutro da HUD). «Sem cor» quer dizer
exactamente isto: nenhum verde, nenhum vermelho — a ausência de cor
é o terceiro sinal, e lê-se em conjunto com a palavra.

### 1.3 Os tons (escolha de arte da casa, com razões)

- **Verde da Vantagem: `#46C96A`** (verde-jade vivo). Razões: tem
  azul bastante para nunca se confundir com o ouro da moldura nem
  com o amarelo dos realces — é verde à primeira vista, não lima.
- **Vermelho da Desvantagem: `#FF5347`** (vermelho-sinal, quente e
  brilhante). Razões: é um vermelho de **algarismo e palavra**, feito
  para ser lido como sinal, e distingue-se dos vermelhos de vida
  da casa (ver §1.4).

**A garantia de legibilidade, medida (EM-VD-10):** a v1 prometia
«contraste folgado» sobre um fundo que afinal era translúcido —
`--painel` no vivo é `rgba(16,12,8,.55)`: 45% do mundo atravessa-o,
e medido sobre os fundos claros reais do chão a palavra vermelha
caía para **3,04–3,09:1** (abaixo dos 4,5:1 que um texto pequeno
pede) e o verde ficava no fio (**4,54–4,61:1**). A correcção é da
casa e **não toca nos tons dele**: a caixa nasce em
**`--painel-denso`** (alfa ≥ .95), e sobre o fundo de mundo mais
claro o fundo efectivo da caixa leva o **vermelho a 5,40:1** e o
**verde a 8,07:1** — os dois folgados, na palavra e no número.
Os dois tons vivem **só dentro da caixa**, sobre o fundo **denso**
dela — nunca directamente sobre o mundo. É o fundo denso que
garante a legibilidade: o mundo muda de luz; o fundo da caixa não
o deixa atravessar. A prova desta garantia é por render e está
cobrada na bateria (§10, EM-VD-11) — não fica por afirmação.

### 1.4 Os dois vermelhos não se confundem (distinção registada)

A casa já tem vermelhos aprovados por ele, e este desenho declara
porque nenhum deles é este:

- **A tela vermelha de vida baixa** é um **véu** sobre o mundo
  inteiro, que nasce aos 25% de Vida, cresce até à morte e **pisca
  devagarinho** — é atmosfera sobre a cena, nunca é um algarismo
  nem uma palavra, e fala da **Vida dela**.
- **A barra de vida** é uma **barra** dentro da plaquinha
  (#a83226→#d05545, vermelho-sangue) — uma forma horizontal que
  encolhe; não tem palavra nem número.
- **O vermelho do contador** é um **número e uma palavra dentro de
  uma caixa com borda de ouro**, quieto (não pisca — §1.5), e fala
  das **rolagens dela**, não da Vida.

Forma, sítio, comportamento e assunto são diferentes nos três. E
mesmo que a cor falhasse a alguém, a palavra DESVANTAGEM escrita
por cima do número fecha a leitura.

Honestidade de registo: os dois vermelhos **co-ocorrem por
desenho**. A tela vermelha acende quando a Vida dela cai — e é
exactamente aí (Fraca, <10% de Vida) que a caixa ganha Desvantagem
e fica vermelha; o véu é mais forte nas bordas, onde a caixa mora;
e o vizinho de cor mais próximo do vermelho do contador é o fim
claro da barra de vida (`#d05545`), dentro da plaquinha irmã, a
centímetros. A distinção acima é verdadeira no papel — e a sua
prova é por **render**, com os dois vermelhos juntos, cobrada na
bateria (§10, EM-VD-11).

### 1.5 Movimento

A caixa muda **por evento** (§4.3) e, ao mudar de valor, faz um único
realce breve (~250 ms: cresce um toque e assenta). **Sem animação
contínua** — o pulsar contínuo desta HUD é da tela vermelha; uma
caixa a mexer sem parar competia com o mundo e com ela.

## 2. Sede — o canto dela, colada à plaquinha

Ele pediu «um canto da tela». Os cantos desta HUD já têm donos, e o
desenho lê-os na casca viva antes de escolher:

- **Canto superior esquerdo:** a engrenagem ⚙ e, abaixo dela, a tela
  cheia (`#cantos`) — é a coluna das configurações. Intocada.
- **Canto superior direito:** é por onde entra a ficha aberta (a
  coluna da direita, 25%). Uma caixa ali era tapada a cada ficha.
- **Faixa de baixo:** por regra dele, só acções de batalha (Atacar,
  Mover, Consumível, Encerrar) + a vez e a mensagem. O contador
  **não entra na faixa** — não é uma acção.
- **Canto inferior esquerdo:** é onde mora a **plaquinha da
  personagem** (`#fichachip`: `left:12px; bottom:68px`, 182 px;
  em retrato 162 px, `bottom:66px`) — nome, Vida e Alma dela.

**Decisão:** a caixinha encosta ao **lado direito da plaquinha**, na
mesma linha de base (o mesmo `bottom`), como irmã dela no mesmo
canto. Razões:

1. É o canto **dela** — nome, Vida e Alma já moram ali; o contador é
   mais um estado da mesma personagem, e lê-se no mesmo olhar.
2. Não tapa o mundo: cresce do canto para a margem, longe do centro
   onde a batalha acontece, como a plaquinha já faz.
3. Não rouba nenhum canto com dono, nem entra na faixa das acções.

**Regras da sede:**

- A caixa é um elemento **irmão** da plaquinha, nunca dentro dela:
  a plaquinha inteira é um botão (abre a ficha dela) e a caixa é
  outro alvo (abre a explicação, §5) — dois gestos, dois alvos,
  sem botões aninhados.
- Em **retrato**, a plaquinha encolhe (162 px) e a caixa **não**
  encolhe — a palavra nunca encolhe (§1.1): a caixa mantém os seus
  ~113–122 px ao lado dela, à mesma linha de base. Em **paisagem**,
  a mesma regra, com mais ar. A conta completa, medida com a
  largura verdadeira, está na conta da sede abaixo.
- A caixa nasce e morre **com a plaquinha** (é peça da batalha; fora
  de batalha não há rolagem por fazer nem estado por contar).
- No **ecrã do Mestre** (Superfície), a mesma caixa aparece junto à
  figura da vez/seleccionada e dentro do cartão do briefing (§7.2) —
  o mesmo componente, a mesma forma; muda só a figura a que pertence.

**A conta da sede, re-medida com a largura verdadeira (EM-VD-09):**
a v1 fez esta conta com 72 px e concluiu folga onde ela não existe.
Com a caixa a ~113–122 px (lacuna de 8 px entre a plaquinha e a
caixa, o `gap` típico da casa), medido contra a casca viva REF_7:

- **Paisagem 1280 px:** a plaquinha termina aos 194 px, a caixa aos
  ~315–324 px; a ficha aberta começa aos 960 px — folga de ~+640 px. ✓
- **Paisagem 800 px:** a ficha aberta começa aos 600 px — folga de
  ~+280 px. ✓
- **Retrato (plaquinha de 162 px desde `left:10px` — termina aos
  172 px; a caixa termina aos ~293–302 px):** a ficha aberta começa
  aos 75% da largura. Aos **390 px** começa aos 292,5 px — folga de
  ~0: **fio da navalha**. Aos **360 px** começa aos 270 px — a ficha
  **sobrepõe ~23–32 px** da caixa. Aos **320 px** começa aos 240 px
  — **sobrepõe ~53–62 px**.
- Com a ficha **fechada**, em retrato de 320–360 px o conjunto
  plaquinha+caixa ocupa ~92% da largura na sua banda de altura.
  Declarado, não escondido: é a banda da plaquinha (canto inferior
  esquerdo, acima da faixa) — o centro do mundo continua livre.

**Regra de retrato apertado (320–390 px) com a ficha aberta: a
ficha cobre a caixa.** É a regra com nome que a EM-VD-09 manda
lavrar: a ficha é camada 25 e a caixa camada 20 (ladrão abaixo) —
a caixa **cede por camada**, intacta por baixo, sem re-layout, sem
mudar de sede, sem a palavra encolher; quando a ficha fecha, a
caixa está onde sempre esteve. Quem abriu a ficha está a ler a
ficha inteira dela — o estado dela está lá dentro; a caixa é o
olhar rápido, e o olhar rápido espera pelo fecho da ficha.

**Camadas (z-index), lavradas (EM-VD-13):** números de dano **15**
< tela vermelha **18** < **caixa 20** < ficha **25** < **painel da
explicação 26** (§5.1) < pop-up de configurações (cfgpop) **27** <
faixa de baixo **30**. A caixa fica acima do véu (lê-se com a tela
vermelha acesa, §1.4) e dos danos; a ficha cobre-a em retrato
apertado (regra acima); o painel fica acima da ficha e abaixo das
configurações e da faixa.

## 3. De quem é o número — a matriz de visibilidade

O contador é **estado da própria personagem**, como a ficha dela.
A lei de privacidade da casa aplica-se sem excepções: cada jogadora
vê só o seu; a Party não vê números de criaturas; o Mestre vê todos.

| Quem olha | O que vê |
|---|---|
| **A dona** (a jogadora, no aparelho dela) | A sua caixa, sempre: em repouso e em declaração (§4.2), com a sua explicação ao toque (§5). |
| **Outra jogadora** | Nada. A caixa alheia não existe no ecrã dela — nem número, nem palavra, nem painel. Como a ficha: cada uma vê só a sua. |
| **A Party na vez de uma criatura** | Nenhuma caixa de criatura aparece em ecrã de jogadora — nem durante a proposta H10, nem na execução. À Party chegam o gesto e o resultado (acertou/errou, caiu/não caiu), que são facto do mundo — nunca os níveis da criatura (a mesma localidade do E-07 do tiro). A caixa **dela** continua visível e só muda se o estado **dela** mudar com o que aconteceu (caiu, ficou Fraca) — por evento, como sempre. |
| **O Mestre** (Superfície) | Todas: a caixa da figura da vez ou da seleccionada, com a explicação completa; e, no cartão do briefing, a caixa da besta para a acção proposta (§7.2). |

Notas de fronteira, lavradas:

- **Ser alvo não lhe dá número nenhum.** A Desvantagem é do livro de
  quem ataca; a Defesa de quem é atacada não é tocada (L-04 do
  tiro). Se uma besta atira nela com Desvantagem 6, a caixa dela não
  mexe — mexe a da besta, no ecrã do Mestre. (A bateria cobra este
  caso: §10, EM-VD-16.)
- **A janela de decisão H10 (EM-VD-15).** Enquanto um briefing
  está **pendente** — a proposta feita, o Mestre a decidir,
  eventualmente por minutos — os ecrãs da Party **não mostram nada
  da proposta**: nem alvo assinalado no mundo dela, nem caixa, nem
  painel, nem mudança nenhuma. A batalha espera; o mundo dela fica
  como estava. O gesto e o resultado só chegam **depois** da
  autorização dele (§7.2). É nesta janela que uma implementação
  descuidada vazaria intenção e alvo antes do tempo — fica lavrado
  antes de ela existir. (Caso na bateria: §10.)
- **No protótipo local de hoje** (página única, resolvedor local),
  a única entrada que existe é a **página da jogadora** — é aí que
  a caixa vive, junto à plaquinha dela. **No vivo REF_7 não há
  `mestre.html`** (EM-VD-17): a metade do Mestre da Superfície
  nunca foi publicada, e a caixa do Mestre **vive quando a
  Superfície existir** — nas suas duas sedes (§2, §7.2). Não se
  inventa uma terceira forma para o protótipo, nem se finge que a
  sede do Mestre já está pronta.

## 4. O número — o que conta, quando muda

### 4.1 Definição — dois líquidos, com nome (EM-VD-01)

O número é o **líquido de níveis** de Vantagem/Desvantagem da figura,
depois da anulação 1×1 (Regra 5) — calculado **pela mesma conta que
produz o recibo** (§7.1). A caixa nunca faz uma conta sua.

Mas «o líquido» são **dois valores**, e a definição governante
nomeia os dois (a v1 definia o número como «o líquido para a
próxima rolagem de ataque dela», sem ressalva — duas semânticas
sob uma definição, porque o modo repouso, por desenho, não pode
cumprir essa promessa):

- **Líquido de estado** — o que a caixa mostra em **repouso**: só
  as fontes de estado (§4.2). É o que já está decidido sobre ela.
  **Não é** «a próxima rolagem»: a próxima rolagem pode ser uma
  reacção ou um ataque declarado com posicionais, e aí o líquido
  é outro (a linha honesta do painel em repouso, §5.2, já o dizia
  em palavras do mundo; agora a definição diz o mesmo).
- **Líquido da rolagem declarada** — o que a caixa mostra em
  **declaração**: a conta **completa desse ataque**, a mesma que
  o recibo vai imprimir ao rolar.

O número é sempre o líquido **do modo em que a caixa está** — e o
modo diz de qual dos dois líquidos se trata.

### 4.2 As fontes e os dois modos de leitura

Nem todas as fontes existem ao mesmo tempo. Algumas são **estado**
dela (duram enquanto durar a condição); outras só nascem **contra um
alvo** (posição e linha de tiro). Daí os dois modos — a caixa é a
mesma, no mesmo sítio; muda o que já está decidido e entra na conta:

- **Modo repouso** (sem alvo marcado): entram só as fontes de
  estado. A caixa mostra o **líquido de estado** (§4.1) — o que já
  está decidido sobre ela.
- **Modo declaração** (alvo marcado / escolha de ataque aberta):
  entra a conta **completa desse ataque** — estado + posicionais +
  livro do tiro — e a caixa mostra o **líquido da rolagem
  declarada**: a mesma conta que a gaveta do ataque já mostra em
  palavras (C-42 §6) e que o recibo vai imprimir ao rolar.

| Fonte | Níveis | Quando entra | Fonte de cânone |
|---|---|---|---|
| Caída | +1 Desv. | Estado (enquanto caída) | Regra 7 |
| Fraca (<10% de Vida) | +1 Desv. | Estado (enquanto fraca) | Regra 7 |
| `desvantagemAtaque` (níveis do estado do VLAB) | +N Desv. (os níveis que o estado trouxer) | Estado (enquanto postos) | Motor/VLAB |
| Flanquear esse alvo (**sanduíche**: do lado oposto, um aliado dela **ou um objeto grande**) | +1 Vant. | Declaração (contra o alvo marcado) | Regra 7 + palavra dele (06/11 09:23) — confronto em §4.4 |
| Terreno elevado (ela em cima, o alvo embaixo) | +1 Vant. | Declaração (contra o alvo marcado) | Palavra dele (06/11 09:23) — perguntas P-VD-2/3/4 |
| Figura na linha do tiro | +3 Desv. **cada** | Declaração de tiro | C-42, Q3 |
| Obstáculo de cenário na linha (pedra, tronco) | +3 Desv. **cada** | Declaração de tiro | C-42 + palavra dele (D-07, 06/11) |
| Aliado dela colado ao alvo | +3 Desv. **cada** | Declaração de tiro | C-42, Q4 |
| Inimigo colado a ela | +3 Desv. (condição, uma vez) | Declaração de tiro | C-42, Q5 |
| Tiro concentrado (banda estendida) | +3 Desv. | Declaração de tiro | C-42, Q1 |
| Mirar | +2 Vant. | Declaração de tiro | C-42, Q6 |
| **Cobertura total** (obstáculo grande que cobre o alvo **por completo**) | — (não são níveis) | **Fora da conta:** não há rolagem à distância contra esse alvo — a caixa não entra em declaração contra ele | Palavra dele (06/11 09:38) — EM-VD-19, §4.5 |

Notas de fronteira:

- A união por figura do tiro (E-05) vale na caixa como vale no
  recibo: a mesma figura nunca paga duas vezes somando as fontes
  posicionais; figuras distintas somam. É a mesma função que decide
  (§7.1) — a caixa não reimplementa a união.
- **Corpo-a-corpo:** não há livro do tiro; entram o estado e o
  flanco contra o alvo marcado. **Rolagens de reacção:** o ataque
  de oportunidade tem **+1 Vantagem própria** (Regra 3) — fonte
  **viva**: o adaptador da casca alimenta-o hoje (§7.1). O
  **contra-ataque** também tem +1 Vantagem no cânone (Regra 4),
  mas hoje é fonte **por ligar** (EM-VD-03): a casca **nunca
  consome** `contraAtaquePendente` (**0 ocorrências** em
  `jogo.js` REF_7), `vlabFichaAlvo` nunca declara
  `alvo.contraAtaque`, e a sugestão do motor usa a chave
  `vantagem` (`contextoSugerido`, `vlab:923–930`) onde
  `resolverAtaque` lê `niveisVantagem` — quem um dia ligar o fio
  copiando a sugestão à letra aplica **zero** em silêncio
  (armadilha lavrada). Até o fio existir, a caixa não lê
  contra-ataque nenhum: ele está enumerado **por ligar**, como o
  terreno elevado (§4.5). As fontes de reacção são da rolagem no
  momento em que a reacção acontece: entram na mesma conta e o
  recibo mostra-as, mas a caixa **não as pré-anuncia** em repouso,
  porque a reacção não se declara — acontece.
- A caixa **nunca antecipa** fontes de um ataque que ela não pode
  declarar (fora de alcance, sem acção): sem declaração, não há
  modo declaração.

### 4.3 Quando muda (por evento)

A caixa actualiza-se nos mesmos momentos em que o estado e os
recibos mudam hoje — sem relógio próprio: a figura cai ou levanta-se;
entra ou sai de Fraca; a bandeira `desvantagemAtaque` muda; ela marca
ou desmarca um alvo; liga ou desliga o Mirar; escolhe o tiro
concentrado; a vez muda. Cada mudança dispara o realce breve de §1.5.

### 4.4 O flanco — a definição dele contra a que existe (confronto lavrado)

A palavra dele de 06/11 (09:23) governa: **flanquear é o inimigo
estar em sanduíche** — o atacante de um lado e, do lado oposto, **um
aliado do atacante ou um objeto grande** (uma pedra grande, uma
árvore). Não precisa de dois aliados, não precisa de cercar lados
nenhuns. Confrontada com o que existe, a definição muda **cinco**
coisas, com nome (EM-VD-07) — quatro contra o código da função que
o jogo usa hoje, `vlabFlanqueandoSobre` (`jogo.js:839–850`, REF_7),
e uma contra o texto do cânone:

1. **O objeto grande entra** *(código).* A função só aceita **outra
   figura** exactamente no quadrado oposto ao alvo — o cenário não
   tem ocupação na grelha (a mesma falta que a D-07 fechou para o
   tiro) e uma árvore nunca flanqueia ninguém hoje. Com a palavra
   dele, o objeto grande declarado pelo mapa/peça passa a fechar o
   sanduíche como um aliado fecha.
2. **«Encurralado» cai** *(texto do cânone — não é diferença de
   código).* A Regra 7, na página dele, pedia ao objeto que
   estivesse «a encurralar» o inimigo — embora a mesma regra
   esclareça que «não é necessário deixar o inimigo completamente
   sem saída». A palavra dele apaga o requisito do encurralamento:
   a geometria do sanduíche basta, para o objeto como para o
   aliado. A função de hoje **nunca testou** encurralamento nenhum:
   neste item, quem muda é a página, não o código — a v1 misturava
   os dois planos numa lista só; ficam separados.
3. **O lado oposto tem dono** *(código).* A função aceita
   **qualquer** figura do elenco no quadrado oposto, sem perguntar
   de quem ela é aliada. A definição dele nomeia o lado oposto:
   aliado **do atacante** (ou o objeto grande) — uma figura inimiga
   do atacante parada atrás do alvo não lhe dá flanco.
4. **A fiação é assimétrica — o flanco hoje só existe contra ela**
   *(código, e é o buraco maior).* O único sítio que chama a função
   é o adaptador, e só neste sentido: `atacanteId !== PROPRIA &&
   alvoId === PROPRIA` (`jogo.js:875–876`) — o flanco serve hoje
   apenas para o monstro a flanquear a **ela**. Para os ataques
   **dela**, `contexto.flanqueando` nunca é posto: nem o sanduíche
   novo, nem o caso simples de aliado no lado oposto chega à conta
   dela. A v1 confrontava a geometria da função e não via a
   direcção do fio.
5. **A figura oposta não precisa de estar viva nem de pé — e a
   geometria é mais estrita que a página** *(código).* A função
   não testa `vivo` nem estado da figura do lado oposto: um
   cadáver fecha o sanduíche hoje. E exige o quadrado
   **exactamente** oposto, a distância 1 — a página dele só pede o
   inimigo «entre o personagem e um aliado/objeto»: um aliado no
   lado oposto mas não no quadrado-espelho flanquearia na leitura
   da página e não flanqueia na função.

**O dono da correcção, com nome (EM-VD-08 — condição):** corrigir
a função é da frente do motor/casca — e fica lavrado o facto: **nenhuma
tranche existente a tem**. Os passos do capítulo do tiro (C42-0…C42-6)
não tocam em `vlabFlanqueandoSobre` — a D-10 do tiro até veda
alimentar `flanqueando` à distância, sem tratar do corpo-a-corpo —
e este desenho é só papel. **O dono de abrir a tranche é a
coordenação** (atribuir a frente do motor/casca e fazê-la entrar na
fila); «a coordenação propaga», sem mais, não é dono — é o que esta
emenda corrige. Até a tranche existir e fechar, a correcção tem
dono e estado, não tem prazo fingido.

**O período intermédio, declarado:** enquanto a função não souber
o sanduíche inteiro, a caixa mostra o flanco que o motor sabe dar
hoje — e, pela diferença 4, para os ataques dela isso é **nenhum**.
Fica registado sem disfarce: **em declaração corpo-a-corpo, a caixa
pode mostrar flanco a menos do que o cânone dele manda, até ao
fecho da tranche.** A caixa lê o flanco **da mesma função que o
motor usa** (§7.1) — no dia em que a função aprender o sanduíche
inteiro, a caixa mostra-o sem uma segunda leitura; até lá, este é
o registo da diferença, da sua medida e de quem a fecha.

### 4.5 Dever de completude — todas as fontes, uma a uma

Ordem dele (06/11 09:23): «a gente tem que garantir que o jogo
consiga reconhecer todas as possibilidades de desvantagem e
vantagens». Este desenho cumpre-a por enumeração: varredura inteira
da página «Sistema de Combate» e do motor homologado, fonte a fonte,
cada uma com o seu destino na caixa. Nenhuma fonte de Vantagem/
Desvantagem de rolagem fica de fora sem nome e sem razão.

**Dentro — a caixa lê (da mesma conta, §7.1):**
Caída (+1 Desv., estado) · Fraca (+1 Desv., estado) ·
`desvantagemAtaque` (+N Desv., estado do VLAB) · flanco-sanduíche
(+1 Vant., declaração — §4.4, com o período intermédio lá
declarado) · livro do tiro inteiro (+3 cada: figuras na linha,
cenário na linha, aliados colados ao alvo, inimigo colado,
concentrado; Mirar +2 Vant.) · ataque de oportunidade (+1 Vant.,
na rolagem da reacção — fio vivo, §4.2).

**Por ligar — enumeradas, com o fio que falta nomeado:**
terreno elevado (+1 Vant., declaração — o motor não o sabe
aplicar; perguntas P-VD-2/3/4 por fechar, §9) · contra-ataque
(+1 Vant., Regra 4 — a casca não consome `contraAtaquePendente`
e a armadilha da chave `vantagem` × `niveisVantagem` está lavrada
em §4.2, EM-VD-03).

**Fora — com nome e razão (não é esquecimento, é fronteira):**

- **Alvo desprevenido** (Regra 3): a Desvantagem é da **rolagem de
  defesa** de quem foi surpreendido (a reacção defensiva dele), não
  de uma rolagem de ataque. A caixa é desenhada para rolagens de
  ataque; esta fica **enumerada e de fora por nome** — se a casa
  quiser a caixa a falar também quando ela é o alvo surpreendido,
  é uma extensão para a bancada decidir, não um silêncio deste
  desenho.
- **Salvaguarda** (`resolverSalvaguarda`, o outro resolvedor do
  motor homologado — EM-VD-04): consome níveis próprios —
  `ctx.vantagem/desvantagem`, com **tecto próprio** de ±4
  (`vlab:1259`) — e fica **fora da caixa** pelo mesmo critério do
  item anterior: é a rolagem **do alvo** (a defesa de quem é
  atacado), não uma rolagem de ataque dela. Fica nomeada para a
  varredura do motor fechar inteira — na casca de hoje nem fio tem
  (`vlabResolverSalvaguarda`, `jogo.js:1047`, nunca é chamada). O
  seu tecto é o segundo tecto de §6.
- **Cobertura total** (palavra dele, 06/11 09:38 — EM-VD-19):
  estado **«fora da conta»** — nem fonte nem contra-fonte. Onde um
  obstáculo realmente grande cobre o inimigo **por completo** (o
  inimigo protegido «como atrás de uma parede»), tudo o que vem de
  longe — **magia, arco e arremesso** — bate no obstáculo: contra
  esse alvo **não há rolagem nenhuma**. Sem rolagem não há
  líquido: a caixa não mostra número de um tiro que não existe e
  o painel não lista os obstáculos dele (§5.2). Abaixo do total,
  nesta conta os obstáculos seguem o livro normal — fontes de +3
  cada (D-07). A fronteira é o tamanho da cobertura, não o tipo
  de ataque.
- **Vantagem Elemental** (Regra 11): é **bónus de dano**, não
  níveis de rolagem — não entra num contador de Vantagem/
  Desvantagem de rolagem, como não entra no recibo de ataque.
- **Críticos e falhas críticas** (Regra 6): têm verificação própria
  (3d6 sequencial) e não são níveis de Vantagem/Desvantagem.

**A prova futura:** a bateria de aceitação (§10) inclui um caso por
cada fonte «dentro», os casos negativos das fronteiras (cobertura
total incluída) e declara os casos das fontes «por ligar» como
não-prováveis enquanto o fio não existir — a completude prova-se
caso a caso, não por declaração.

## 5. A explicação — o porquê, fonte a fonte

É o coração da ideia dele: a caixa diz **quanto**; a explicação diz
**porquê**.

### 5.1 Como abre e fecha — e a geometria do painel

- **Com rato:** o painel abre com o cursor por cima da caixa
  (hover) e fecha quando o cursor sai.
- **Com o dedo (celular):** tocar na caixa abre; tocar outra vez na
  caixa, ou tocar fora do painel, fecha. «Só apertar» — nenhum gesto
  escondido.
- Fecha também, sempre: quando ela age, quando a vez muda, quando a
  caixa muda de modo (repouso↔declaração) com o painel aberto — o
  painel nunca fica a explicar uma conta velha.
- O painel **não é modal**: não pausa o jogo, não cobre o centro do
  mundo. É um cartão ancorado à caixa, a abrir para cima e para
  dentro do ecrã; em retrato nunca para fora da margem.

**Geometria do painel — números, não intenções (EM-VD-12):** a v1
não dava medida nenhuma ao painel; ficam lavradas:

- **Largura:** no máximo **280 px**; em ecrãs mais estreitos que
  300 px, `largura do ecrã − 20 px` (margem de 10 px de cada lado).
  O painel nunca sai do ecrã.
- **Âncora:** a base do painel fica **8 px acima do topo da caixa**.
  Na horizontal, alinha à esquerda da caixa e desloca-se para
  dentro só o preciso para caber com a margem; em retrato apertado,
  alinha à margem esquerda da plaquinha — nunca para fora.
- **Altura máxima:** o painel cresce para cima **no máximo até à
  linha do meio do ecrã — nunca a cruza**; o que não couber **rola
  dentro do painel** (a lista de fontes é rolável). Com isto o
  painel vive na metade de baixo, sobre a banda da plaquinha:
  o centro do mundo fica livre, a faixa nunca é tapada (o painel
  fica acima dela) e a ficha não é o seu caminho (abre para o lado
  do mundo; com a ficha aberta em retrato apertado governa a regra
  da caixa, §2).
- **Camada (z-index): 26** (EM-VD-13) — acima da ficha (25),
  abaixo do cfgpop (27) e da faixa (30): a explicação nunca fica
  meio enterrada quando abre legitimamente.

A prova desta geometria é por render medido, cobrada em §10
(EM-VD-11) — nos mesmos 320/360/390 px da caixa.

### 5.2 O que o painel diz

Três blocos, em palavras do mundo — **só o mundo do jogo, nada de
bastidor** (sem nomes de funções, sem IDs, sem texto de teste):

1. **As fontes, uma a uma**, cada uma com os seus níveis e o lado.
   Os nomes são os do mundo — os mesmos que a gaveta do tiro já usa
   (C-42 §6): «caída», «fraca», «flanco», «estás por cima dele»,
   «2 figuras no caminho»,
   «uma pedra no caminho», «um aliado teu colado ao alvo», «inimigo
   colado a ti», «a mirar», «tiro concentrado».
2. **A anulação, visível**, quando há os dois lados: «a Vantagem 2
   anula 2 da Desvantagem 6».
3. **A linha do líquido:** «Fica: **DESVANTAGEM 4**» — com a palavra
   e a cor da caixa.

Exemplo completo (o exemplo dele de 19:36, com Mirar por cima):
obstáculo no caminho (+3) e aliado em melée com o alvo (+3), ela a
mirar (+2 de Vantagem):

> **DESVANTAGEM 4**
> — 1 figura no caminho do tiro · Desvantagem 3
> — um aliado teu colado ao alvo · Desvantagem 3
> — a mirar · Vantagem 2
> — a Vantagem 2 anula 2 da Desvantagem 6
> — Fica: Desvantagem 4

**A leitura da Regra 5 deste exemplo, declarada (EM-VD-06 —
condição):** a Regra 5 tem **duas** frases de tecto — «limite
máximo de 4 níveis **para cada lado**» e «depois do cancelamento,
aplica-se o limite máximo de 4 níveis **restantes**». Este exemplo
segue a leitura **«depois do cancelamento»**: anula sobre os 6
crus e fecha em 4. Na outra leitura («por lado primeiro»), a
Desvantagem capava a 4 **antes** de anular e o mesmo caso
mostraria **Desvantagem 2**. Nos casos mistos acima de 4, as duas
leituras dão **números mostrados diferentes** — a v1 já tinha
decidido entre elas em silêncio, neste exemplo; fica declarado, e
a escolha entre as leituras é parte do que a P-VD-1 carrega
(§6, §9).

**Cobertura total não aparece no painel (EM-VD-19):** se o alvo
está completamente coberto, não há declaração contra ele e não há
painel de um tiro que não existe (§4.5). O painel lista obstáculos
de tiros que acontecem — fontes de +3 (D-07) — nunca «explica» uma
rolagem que não vai nascer.

Em **repouso**, o painel lista as fontes de estado e fecha com uma
linha honesta em palavras do mundo: «O flanco e o que estiver no
caminho contam quando escolheres um alvo.» — a caixa de repouso
nunca finge uma conta que ainda não existe.

### 5.3 Privacidade do painel

O painel só existe para a caixa dela e só fala dos níveis **dela**
(como a fórmula da rolagem dela já é dela). Nomear figuras no
caminho («1 figura no caminho») é facto do mundo, visível a olho —
não é número de ninguém. Nenhum painel de jogadora menciona níveis,
Vida, Alma ou técnica de outra figura; painéis de criaturas só
existem no ecrã do Mestre.

## 6. A tensão do tecto — o que a caixa MOSTRA × o que a rolagem APLICA

Este desenho não esconde a contradição que vive no cânone. As duas
fontes, citadas:

- **A página «Sistema de Combate» (Regra 5):** «Vantagens e
  Desvantagens são acumulativas, com limite máximo de **4 níveis**
  para cada lado» — e, depois da anulação: «Depois do cancelamento,
  **aplica-se o limite máximo de 4 níveis restantes**.» As tabelas da
  página param no 4 (5 rolagens, ±8).
- **A palavra dele no capítulo do tiro (04/11, 19:36):** fontes
  distintas **somam-se** — e o exemplo dele soma 3+3 = **6** no mesmo
  tiro; os recibos de prova do desenho do tiro correm com líquidos
  de **−3, −6 e −9** (casos A-03/A-04/A-07), sem tecto à vista.

São duas afirmações dele, e apontam para sítios diferentes. Este
desenho separa-as com nome, em vez de as fundir:

- **MOSTRA (a caixa):** a caixa mostra a **aritmética inteira** — a
  soma das fontes e o líquido depois da anulação, **sem tecto**.
  E lavra-se a atribuição certa (EM-VD-18): mostrar a soma inteira
  é **decisão de apresentação deste desenho** — na palavra dele
  das 09:17, a enumeração pára no 4 («um, dois, três, quatro»);
  ninguém lhe ouviu pedir o 5, o 6, o 9. A decisão defende-se —
  uma caixa que escondesse fontes mentia sobre o porquê, e o
  porquê é a ideia dele — mas é da casa, não é citação dele. A v1
  vestia-a de pedido dele («é o que ele pediu para ver»); fica
  corrigido.
- **APLICA (a rolagem):** quantos níveis a rolagem usa de facto
  quando o líquido passa de 4 é a pergunta que **só ele fecha**
  (§9, P-VD-1). Este desenho não decide por ele nem pelo motor.

**Facto medido no motor (06/11):** há uma terceira ponta, e ela
inclina a balança sem a fechar — o motor homologado (VLAB) aplica
**hoje** o tecto: a sua própria doutrina (D3) escreve «líquido
limitado a ±4» e o código prende o líquido entre −4 e +4
(`vlab:781`). Ou seja: a página diz 4, o motor faz 4, e os recibos
de −6/−9 vivem no capítulo do tiro **por construir** (C42-2/C42-3).

**O facto completo da P-VD-1, medido (EM-VD-05 — condição).** A v1
apresentava a pergunta como virgem e despachava a consequência
como «a conta do motor, que é de outra frente». Medido, o facto
que acompanha a pergunta é este:

- **Uma bancada já respondeu no capítulo vizinho.** A bancada do
  tiro decidiu **D-15 — «sem tecto também no líquido»**, e a sua
  emenda **E-01** manda levantar o clamp de `vlab:781` na tranche
  **C42-3** e re-lavrar as suites do motor. Portanto: responder
  **«usa todas» confirma** uma sentença de bancada registada;
  responder **«pára em 4» derruba-a** — e reescreve os recibos de
  prova do tiro (A-03/A-04/A-07). Esconder-lhe isto ao perguntar
  seria decidir por omissão.
- **O custo mecânico de «usa todas» não é «só a conta».** Sem
  tecto, o número de conjuntos de uma rolagem é `1 + |líquido|`
  (`vlab:782`), **sem limite**: o caso A-07 (líquido −9) já são
  **10 conjuntos** e ajuste de **−18** por rolagem — contra as CA
  típicas da casa, erro garantido salvo o crítico que força acerto.
  Um tiro pior (3 figuras na linha + 2 aliados colados ao alvo +
  inimigo colado + concentrado = 21 de Desvantagem bruta) daria
  líquido −19: **20 conjuntos**. Pode ser exactamente o mundo que
  ele quer — mas é consequência de equilíbrio e de custo, medida
  e mostrada, não despachada.
- **Há um segundo tecto, e a pergunta não o cobre sem o dizer.**
  O resolvedor de salvaguarda prende o seu líquido a ±4 por
  código próprio (`vlab:1259`, §4.5). A P-VD-1, tal como
  formulada, fala da rolagem de ataque: o destino do tecto da
  salvaguarda fica **fora do âmbito da pergunta tal como está
  escrita** — nomeado aqui para a apresentação lho dizer, não
  para este desenho o decidir por ele.

**E a leitura da Regra 5 (EM-VD-06 — condição):** a página traz as
duas frases de tecto — por lado · restantes depois do
cancelamento — e elas **não são a mesma regra** nos casos mistos
acima de 4: mudam o número **mostrado** (no exemplo de §5.2: 4
numa leitura, 2 na outra). A P-VD-1 tem de ser apresentada com as
duas leituras à vista: decidir «o tecto» sem dizer qual das frases
governa os casos mistos deixaria metade da resposta por dar. Este
desenho regista qual segue nos seus exemplos («depois do
cancelamento», §5.2) e não decide entre elas.

A P-VD-1 é portanto também uma pergunta sobre o capítulo do tiro:
se ele mandar usar todas, **confirma** D-15/E-01 e motor e
capítulo alinham-se pelo «sem tecto» na tranche C42-3; se mandar
parar em 4, **derruba** D-15 e é o capítulo do tiro que tem de
aprender o tecto nos seus recibos.

E para os dois mundos conviverem sem mentira, uma regra de
apresentação: **se a resposta dele for «a rolagem pára em 4», o
painel ganha uma quarta linha**, em palavras do mundo — «a rolagem
usa 4, o máximo» — sempre que o líquido passar de 4. A caixa
continua a mostrar a soma inteira; a diferença entre o que se vê e
o que se rola fica **escrita**, nunca escondida. Se a resposta for
«a rolagem usa todas», caixa e rolagem coincidem e a linha não
existe. O critério de igualdade da construção (§10) está escrito
nestes dois ramos (EM-VD-02): igualdade plena num, caixa-mostra ×
recibo-aplica no outro.

## 7. Interacções — uma só matemática

### 7.1 A caixa lê a conta do motor, nunca uma segunda conta

- Em **declaração de tiro**, a caixa lê o livro da função única da
  casca — `contextoDeTiro(atacanteId, alvoId)` (C-42) — somado pelo
  mesmo adaptador que alimenta o motor nos quatro sítios de
  resolução (a declaração, o Confirmar, os ataques dos monstros e o
  ataque de oportunidade).
- As **fontes de estado** (Caído, Fraco, `desvantagemAtaque`,
  flanco) vêm do sítio onde nascem — o motor e o seu
  `desvantagemAtaque` — que é onde o recibo as vai buscar (E-05 do
  tiro: o livro não as contém precisamente porque nascem no motor,
  uma só vez).
- **Proibido, lavrado:** a caixa contar casas, traçar linhas ou
  somar fontes por código próprio. Se a conta mudar no motor ou no
  livro, a caixa muda com ela — e a igualdade caixa↔recibo é
  critério de aceitação da construção (§10).

### 7.2 H10 e a Superfície do Mestre

- No **cartão do briefing** (a vez da besta), a caixa da besta
  aparece para a **acção proposta**: o mesmo número que a execução
  vai usar se ele carregar em [Continuar] — lido da mesma conta que
  os ataques dos monstros já chamam. O painel dele lista o livro
  inteiro da proposta. Isto **não viola** a regra do briefing («o
  cartão nunca mostra o futuro»), e a precisão fica lavrada
  (EM-VD-15): o número é **estado presente da proposta** — nasce da
  posição e das condições já postas no momento em que o Juiz
  interno propõe; não é dano previsto, não é probabilidade, não é
  resultado de dados ainda não rolados. **Mas não é neutro como a
  intenção:** cada nível vale **±2 e uma rolagem** — o número é um
  **componente directo da chance de sucesso** da jogada proposta, e
  quem o lê sabe que ela está fortemente penalizada ou favorecida
  antes de autorizar. É exactamente esse peso que o torna útil no
  briefing — e é legítimo mostrá-lo **porque o briefing é só do
  Mestre**. A v1 defendia-o com a frase larga («um facto da
  proposta como a intenção e o alvo»), que subestimava esse peso;
  fica substituída por esta. Direcção da fuga: nenhuma — o cartão
  é superfície dele, e durante toda a janela de decisão os ecrãs
  da Party não recebem nada da proposta (§3).
- Fora do briefing, no ecrã dele, a caixa segue a figura da vez ou
  a seleccionada (§3). O registo do Juiz interno (a acta) não muda:
  a caixa é apresentação, não é uma segunda acta.

### 7.3 O recibo continua a existir

A caixa é do **estado**; o recibo é do **acto**. A frase da rolagem
mantém a fórmula dela e a nota de Vantagem/Desvantagem, como hoje —
a caixa não substitui o recibo, e o recibo não substitui a caixa.
Os dois dizem o mesmo líquido porque bebem da mesma conta (§7.1).

### 7.4 Costura com a prévia de tiro e magia (frente das 09:18)

A prévia que ele pediu a seguir (ver o caminho e o alvo antes de
confirmar) é **outra frente**, com desenho próprio. Aqui fica só a
costura lavrada: os obstáculos que a prévia mostrar no caminho são
as fontes do mesmo livro — quando a prévia existir, ela e esta
caixa lêem a mesma conta, e o painel desta caixa é a explicação
desses obstáculos. Nada da prévia se desenha neste ficheiro.

### 7.5 C-43 e a tela vermelha

Sem interacção: o machucado visível pinta a **figura**; esta caixa
vive na **HUD**. Nenhum dos dois escreve no sítio do outro. A
distinção dos vermelhos está em §1.4.

## 8. Configuração — um interruptor, na ⚙

As configurações vivem na engrenagem ⚙ (regra dele) — e esta caixa
só propõe **um** interruptor, no pop-up de configurações rápidas,
junto aos interruptores de apresentação que já lá vivem (ajuda do
grid, números de dano):

- **«Contador de Vantagem» — Ligado / Desligado. Nasce Ligado**
  (é ideia dele; desligar é preferência de ecrã de cada um, no seu
  aparelho).
- **Desligado esconde a caixa e o seu painel** (EM-VD-14) — o
  painel abre a partir da caixa (§5.1); sem caixa, não fica órfão
  a abrir de outro sítio. Nenhuma informação de regra se perde: a
  explicação continua a existir em palavras na gaveta do ataque
  (C-42 §6) e o líquido continua no recibo de cada rolagem.
- **Âmbito na Superfície, com nome (EM-VD-14):** o interruptor
  governa as caixas de **apresentação** — a da jogadora no aparelho
  dela e a do Mestre a seguir a figura da vez/seleccionada fora do
  briefing. **A caixa dentro do cartão do briefing fica sempre
  visível:** é instrumento da decisão dele (autorizar ou não a
  jogada proposta, com os níveis dela à vista, §7.2), não
  apresentação — uma preferência de ecrã não pode degradar a
  decisão H10. O âmbito lavra-se aqui, na sede da emenda; a frente
  da Superfície é dona parcial e pode emendá-lo na sua frente, com
  registo.
- **Sem interruptor de cor nem de tamanho:** a cor é o significado
  (verde/vermelho são a regra, não um tema) e o tamanho é o da
  caixa desenhada. Configurar a cor era poder desligar o sentido.

## 9. As perguntas que sobram para ele

Quatro: a do tecto (§6) e três do terreno elevado. Formulações
simples, prontas a apresentar:

> **P-VD-1 — Quando as desvantagens somam mais de 4** — por exemplo
> 9, com figuras e uma pedra no caminho do tiro — **a rolagem usa
> as 9 todas, ou pára no máximo de 4** que está escrito na Regra 5?
>
> - «Usa todas» — a rolagem soma sem tecto, como os recibos do tiro.
> - «Pára em 4» — a Regra 5 governa; a caixa mostra a soma inteira
>   e o painel diz «a rolagem usa 4, o máximo» (§6).

A caixa está desenhada para as duas respostas: nenhuma das duas
obriga a redesenhar. Mas a resposta **não é leve**, e o facto que a
acompanha quando ela lhe for apresentada é o de §6 (EM-VD-05/06),
aqui lavrado ao lado da pergunta para nunca se perder dele: uma
bancada já respondeu no capítulo vizinho (**D-15/E-01** da bancada
do tiro: «sem tecto») — «usa todas» **confirma-a**, «pára em 4»
**derruba-a** e reescreve os recibos A-03/A-04/A-07; «usa todas»
deixa os conjuntos em `1+|líquido|` sem limite (A-07: 10 conjuntos,
−18 por rolagem); a Regra 5 tem **duas leituras** que mudam o
número **mostrado** nos casos mistos (4 ou 2, no exemplo de §5.2);
e o **segundo tecto** (a salvaguarda, §4.5/§6) fica fora do âmbito
da pergunta tal como formulada. A v1 despachava isto com «muda só
a linha do painel e a conta do motor, que é de outra frente» —
fica corrigido: facto completo não é resposta adiantada; a decisão
continua a ser **a mesma pergunta** e continua a ser **dele**.

As outras três nasceram com o terreno elevado (§4.2) — formulações
simples, prontas a apresentar, sem resposta inventada:

> **P-VD-2 — A partir de que altura é que o terreno conta como
> elevado?** Um degrau qualquer já chega, ou é preciso uma altura
> a sério — por exemplo 1,5 metros (a altura de uma casa)?
>
> **P-VD-3 — Quem está embaixo, quando ataca para cima, fica com
> Desvantagem?** Ou é só quem está em cima que ganha a Vantagem, e
> o de baixo ataca normal?
>
> **P-VD-4 — O terreno elevado vale para tudo** — corpo-a-corpo,
> tiro e magia — **ou só para corpo-a-corpo?**

Enquanto não responder, o desenho trata o terreno elevado como
fonte de cânone **por ligar**: está enumerado (§4.5), o painel tem
nome para ele (§5.2), e a caixa lê-o da mesma conta no dia em que o
motor o souber aplicar — este desenho não inventa a medida nem a
leitura.

**RESPONDIDAS (2026-11-17, questionário — registo da coordenação):**
as quatro perguntas desta secção foram respondidas por ele. A
**P-VD-1** é a Q1: «Usam-se todas, sem tecto» — o ramo «usa todas»
é o que fica (a bancada do tiro, D-15/E-01, fica confirmada). A
**P-VD-2** é a Q2: escolha «Conta a partir de 1,5 m (a altura de
uma casa do mapa)» + texto «Uma casa a cima já é vantagem,
independente do 1m, 1,5m ou 2m» — **a unidade do critério é a
CASA (o degrau do mapa), não o metro**: o texto descola o
critério do valor em metros que a casa tiver (convergência com o
«1 casa acima» do cânone F-37; leitura completa no MAPA das
respostas de 2026-11-17, T2, e registo na linha F-37 da FILA). A
**P-VD-3** é a Q3: «O de baixo ataca normal — só quem está em
cima ganha» — não há penalidade simétrica. A **P-VD-4** é a Q4:
«Vale para tudo (corpo-a-corpo, tiro e magia)» + a regra nova
«Vantagem para magia pode aumentar a cd em 2 para cada vantagem»
(registada na especificação do jogo, adenda §7.4). O terreno
elevado deixa de ser fonte «por ligar»: as quatro medidas estão
fechadas por ele.

## 10. Bateria de aceitação proposta (para a construção, quando vier)

- **Igualdade caixa↔recibo, verificável (EM-VD-02 — condição).**
  Superfícies de leitura nomeadas: o número da caixa lê-se **da
  própria caixa renderizada** — o valor visível na página, o mesmo
  que a jogadora vê; o líquido do recibo lê-se da superfície
  **`rolagem`** do recibo, a mesma que a frase pública da rolagem
  já usa. **Conferente: quem não executou** a construção (regra da
  casa), nomeado no acto da prova. **Pré-condição declarada:** este
  caso só é testável **depois de C42-2 (o livro) e de C42-3
  (levantar o tecto)** — `contextoDeTiro` não existe no vivo REF_7
  (0 ocorrências); antes disso o caso declara-se **não-provável
  por pré-condição**, nunca prova fingida. **Dois ramos, conforme
  a P-VD-1 (§6):** se «usa todas», **igualdade plena** nos casos de
  prova do tiro (A-03, A-04 — o exemplo dele dos 6; A-05 — Mirar
  contra 2 obstáculos = líquido 4 de Desvantagem; A-07 —
  concentrado+colado+1 obstáculo = 9): o número da caixa em
  declaração é **igual** ao líquido do recibo da mesma rolagem. Se
  «pára em 4», o critério é **caixa-mostra × recibo-aplica**: a
  caixa mostra a soma inteira (9 em A-07), o recibo aplica 4, e a
  linha do painel de §6 está presente. (A v1 exigia igualdade
  incondicional e «rolagem conforme a resposta» no mesmo §10 —
  impossíveis juntos no ramo do tecto; fica um critério só, com
  dois ramos.)
- **Três vistas, retrato e paisagem (render, nunca só parse):**
  a dona (a sua caixa), outra jogadora (caixa alheia **ausente**),
  o Mestre (caixa da besta no briefing; nenhuma caixa de criatura
  em ecrã de jogadora durante a vez dela).
- **Janela de decisão H10 (EM-VD-15):** com um briefing pendente,
  o ecrã da jogadora não mostra alvo assinalado, caixa de criatura
  nem painel — **nada da proposta, durante toda a janela** (regra
  em §3).
- **Ser alvo (EM-VD-16):** jogadora alvo de besta com Desvantagem
  **≥ 6** → a caixa **dela não muda** e **nenhum painel dela
  aparece**. É o caso que prova a fronteira «número de quem ataca
  ≠ número de quem sofre» (§3).
- **Eventos:** cair, levantar, entrar/sair de Fraca e marcar alvo
  mudam a caixa no mesmo instante em que mudam o estado/recibo.
- **Painel:** a aritmética dos exemplos de §5.2 e da Regra 5
  (2 Vant. + 1 Desv. = 1 Vant.; 3+3 = rolagem normal → NEUTRO 0) —
  com a leitura da Regra 5 declarada no exemplo (§5.2, EM-VD-06).
- **Completude (§4.5), um caso por fonte «dentro»:** flanco por
  sanduíche com aliado · flanco por sanduíche com **objeto grande**
  (e o caso negativo: objeto não-declarado-grande ou figura
  inimiga do atacante no lado oposto **não** dão flanco) · terreno
  elevado, quando o motor o ler (com a P-VD-2 respondida) · o
  líquido do recibo do ataque de oportunidade (a Vantagem da
  reacção lá dentro, como a Regra 3 manda). **Contra-ataque —
  caso adiado por desenho (EM-VD-03):** a fonte é «por ligar»
  (§4.2); o caso só entra na bateria quando o fio existir, e até
  lá declara-se **não-provável por falta de fio** — como o terreno
  antes da P-VD-2 — em vez de se exigir um recibo que hoje não
  pode nascer.
- **Cobertura total (EM-VD-19) — o caso negativo:** alvo
  **completamente coberto** por um obstáculo grande → não há
  declaração de tiro, magia ou arremesso contra ele: a caixa não
  mostra líquido para esse alvo e o painel **não lista obstáculo
  nenhum** desse «tiro». E a fronteira, no mesmo caso: o mesmo
  obstáculo a cobrir **parcialmente** → os obstáculos entram como
  fontes de +3 normais (D-07) e a declaração nasce.
- **Interruptor:** desligado esconde a caixa **e o painel** e não
  esconde a explicação na gaveta; a **caixa do briefing continua
  visível** com o interruptor desligado (§8, EM-VD-14); ligado
  repõe a caixa no mesmo estado.
- **Tecto:** com a resposta dele à P-VD-1, o caso «líquido 9»
  mostra a caixa a 9 e a rolagem conforme a resposta (todas, ou 4
  com a linha do painel de §6) — é o ramo correspondente do caso
  de igualdade acima, não um segundo critério.
- **Forma visual, por render (EM-VD-11 — condição) — nunca só
  parse nem afirmação:** (i) **geometria** da caixa e do painel por
  render medido em **320/360/390 px retrato e paisagem**, ficha
  aberta e fechada — a caixa a ~113–122 px, a regra de retrato de
  §2 (a ficha cobre a caixa) e a geometria do painel de §5.1
  (nunca cruza a linha do meio) conferidas no render; (ii)
  **contraste medido** dos dois tons sobre o fundo efectivo da
  caixa (denso, §1.3): **palavra ≥ 4,5:1 · número ≥ 3:1**;
  (iii) **os dois vermelhos juntos**: render com a tela vermelha
  acesa (Vida <10%, Fraca) + caixa DESVANTAGEM + a barra de vida
  da plaquinha ao lado — a distinção de §1.4 lida no render, não
  afirmada.

## 11. O que este desenho NÃO faz

- Não escreve código nem mexe na página — é papel para a bancada.
- Não decide o tecto de 4 (é a P-VD-1, palavra dele).
- Não desenha a prévia de tiro e magia (frente própria, §7.4).
- Não dá número nenhum de criatura a ecrã de jogadora, em caso
  nenhum (§3).
- Não toca na tela vermelha, na barra de vida nem no machucado
  visível (§1.4, §7.5).
- Não estende a cobertura para lá da palavra dele (09:38): total =
  sem rolagem; parcial = fontes de +3 nesta conta (D-07). O desenho
  da intercepção em si é da frente da prévia/do tiro (§7.4) — aqui
  vive só a fronteira para a conta (§4.5).

## Apêndice de adopção — onde vive cada emenda nesta v2

A v1 foi adoptada **com emendas** pela bancada do desenho do
Contador de V/D (2 críticos rigorosos + juiz; sentença
`SENTENCA-CONTADOR-VD.md`, SHA-256 `e567cc2b920544dd1876fec28baabc8f586fb8564dc3c6bd252f7b777bafa7d8`,
ADOPTA COM EMENDAS). Conjunto único da sentença: **EM-VD-01…18**
(origem entre parênteses é rasto, não segundo conjunto), das quais
**7 condições** (02 · 05 · 06 · 08 · 09 · 10 · 11). Junta-se a
**EM-VD-19**, extra-bancada, da palavra do Mestre posterior à
sentença. A arquitectura adoptada fica — nenhuma emenda redesenha
a caixa, a sede ou a conta única.

| Emenda | Origem | Sede(s) nesta v2 | O que entrou |
|---|---|---|---|
| EM-VD-01 | Sentença (ex-EM-C1-01) | §4.1 · §4.2 | Definição em **dois líquidos** nomeados: de estado (repouso) e da rolagem declarada (declaração). |
| EM-VD-02 | Sentença (ex-EM-C1-02) · **CONDIÇÃO** | §10 · §6 | Igualdade caixa↔recibo **verificável**: superfícies nomeadas (caixa renderizada · recibo `rolagem`), conferente ≠ quem executou, pré-condição C42-2 + C42-3, critério em **dois ramos** conforme a P-VD-1. |
| EM-VD-03 | Sentença (ex-EM-C1-03) | §4.2 · §4.5 · §10 | Contra-ataque reclassificado **«por ligar»**, com a armadilha lavrada (0 ocorrências de `contraAtaquePendente`; chave `vantagem` × `niveisVantagem`); caso da bateria adiado até o fio existir. |
| EM-VD-04 | Sentença (ex-EM-C1-04) | §4.5 | **Salvaguarda enumerada**: `resolverSalvaguarda`, `ctx.vantagem/desvantagem`, tecto próprio (`vlab:1259`) — fora da caixa, rolagem do alvo. |
| EM-VD-05 | Sentença (ex-EM-C1-05) · **CONDIÇÃO** | §6 · §9 | **Consequência do tecto medida**: D-15/E-01 já respondeu «sem tecto» («usa todas» confirma · «pára em 4» derruba e reescreve A-03/A-04/A-07); custo `1+|líquido|` sem limite (A-07: 10 conjuntos, −18); âmbito sobre o segundo tecto. Facto enriquecido — a P-VD-1 fica intacta. |
| EM-VD-06 | Sentença (ex-EM-C1-06) · **CONDIÇÃO** | §5.2 · §6 · §9 | **Leitura da Regra 5 declarada**: o exemplo segue «depois do cancelamento» (4); a outra leitura dá 2 nos casos mistos >4 — a escolha é parte da P-VD-1. |
| EM-VD-07 | Sentença (ex-EM-C1-07) | §4.4 | §4.4 ganha a **4.ª** (fiação assimétrica, `jogo.js:875–876`) e a **5.ª** diferenças (figura oposta sem teste de `vivo`; geometria exacta × página); o item 2 («encurralado») muda de plano: texto do cânone, não código. |
| EM-VD-08 | Sentença (ex-EM-C1-08) · **CONDIÇÃO** | §4.4 | **Dono efectivo do sanduíche**: nenhuma tranche existente o tem (C42-0…6 não tocam na função); o dono de abrir a tranche é a **coordenação**. Período intermédio declarado: em declaração corpo-a-corpo a caixa pode mostrar flanco a menos que o cânone, até ao fecho. |
| EM-VD-09 | Sentença (ex-EM-C2-01) · **CONDIÇÃO** | §1.1 · §2 | **Largura verdadeira** ~113–122 px (não 72 px) e sede re-medida; regra de retrato apertado com nome: **a ficha cobre a caixa**. |
| EM-VD-10 | Sentença (ex-EM-C2-02) · **CONDIÇÃO** | §1.1 · §1.3 | Fundo da caixa **`--painel-denso`** (alfa ≥ .95); tons dele intactos; garantia medida: vermelho 3,04 → 5,40:1, verde 4,54 → 8,07:1. |
| EM-VD-11 | Sentença (ex-EM-C2-03) · **CONDIÇÃO** | §10 · §1.3 · §1.4 | **Bateria visual por render**: geometria (320/360/390, retrato e paisagem, ficha aberta/fechada), contraste medido (palavra ≥ 4,5:1 · número ≥ 3:1), os dois vermelhos juntos em render. |
| EM-VD-12 | Sentença (ex-EM-C2-04) | §5.1 | **Geometria do painel em números**: largura ≤ 280 px, base 8 px acima da caixa, altura máxima até à linha do meio do ecrã com rolagem interna. |
| EM-VD-13 | Sentença (ex-EM-C2-05) | §1.1 · §2 · §5.1 | **Z-index lavrado**: caixa **20**, painel **26** — contra danos 15, tela vermelha 18, ficha 25, cfgpop 27, faixa 30. |
| EM-VD-14 | Sentença (ex-EM-C2-06) | §8 | **Interruptor**: Desligado esconde a caixa **e o seu painel**; a caixa do **briefing fica sempre visível** (instrumento de decisão, não apresentação). |
| EM-VD-15 | Sentença (ex-EM-C2-07) | §3 · §7.2 · §10 | **Janela de decisão H10** lavrada (nada da proposta nos ecrãs da Party) + caso na bateria; em §7.2 a frase larga trocada pela precisão: o número é componente directo da chance, legítimo porque o briefing é só dele. |
| EM-VD-16 | Sentença (ex-EM-C2-08) | §10 (regra em §3) | Caso **«ser alvo»** na bateria: alvo de besta com Desvantagem ≥ 6 → a caixa dela não muda, nenhum painel dela aparece. |
| EM-VD-17 | Sentença (ex-EM-C2-09) | §3 | **Nota do protótipo honesta**: no vivo REF_7 não há `mestre.html`; a caixa do Mestre vive quando a Superfície existir. |
| EM-VD-18 | Sentença (ex-EM-C2-10) | §6 | A frase do **MOSTRA**: a soma inteira sem tecto atribuída à **decisão de apresentação deste desenho** — a enumeração dele das 09:17 pára no 4. |
| EM-VD-19 | **Palavra do Mestre, 06/11/2026 09:38** (extra-bancada) | §4.2 · §4.5 · §5.2 · §10 | **Cobertura total**: obstáculo realmente grande que cubra o inimigo por completo bloqueia tudo o que vem de longe (magia, arco, arremesso) — sem rolagem, sem caixa nem painel para esse alvo; enumerada nas fontes com o estado **«fora da conta»** e caso negativo na bateria. Abaixo do total, obstáculos = fontes de +3 (D-07). |

**Perguntas P-VD-1…4:** textualmente **intactas** em §9 e
**por responder** — continuam do Mestre. As EM-VD-05/06 só
enriqueceram o facto que acompanha a P-VD-1 (§6 e o parágrafo ao
lado da pergunta em §9); nenhuma emenda fixa limiar de altura,
simetria ou âmbito do terreno elevado (P-VD-2/3/4 saem como
entraram).

**Registo:** a v1 (`DESENHO-CONTADOR-VD.md`, 29.380 B, SHA-256
`818ee1d2…`) fica intacta como registo da adopção; **esta v2 é o
desenho governante da frente C-VD**. Nada se constrói por esta
incorporação — a construção só virá por despacho próprio, contra
a bateria do §10 já emendada.

*— Desenho do Contador de Vantagem/Desvantagem (C-VD), v2,
2026-11-06. A ideia e a forma são do Mestre (09:17 + refinamento
das 09:20 + as regras de cânone das 09:23: terreno elevado e
flanco em sanduíche + cobertura total das 09:38); a arquitectura
é a da v1 adoptada; as emendas EM-VD-01…19 vivem onde o apêndice
diz.*
