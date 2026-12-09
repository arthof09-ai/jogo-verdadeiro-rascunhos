# CONFIG-OCR — configuração fixada do leitor dos números de dano

**Versão: 2** · fixada a 2026-12-09 · ordem «CONFIG-OCR v2: busca na sede da F3 + §2 em torno do RapidOCR»
(conferência config-ocr, 640, que não aprovou a v1; a sentença 795 já o mandava).
Base: ponta `bf7eab8` de `fable/integracao-50`. A v1 está no commit `aaf2090`.

## 0. A regra (do coordenador, desta ordem em diante)

1. **Toda a bateria futura de leitura dos números de dano** (OCR ou tinta) **cita este ficheiro** no seu relatório,
   com a versão (§ cabeçalho), o commit onde foi lido e o SHA-256 dos bytes cometidos
   (`git show <commit>:provas/vc7-numeros-dano/CONFIG-OCR.md | sha256sum`). Sem esta citação a bateria não conta.
2. **A configuração fica fixada POR ESCRITO antes da bateria.** Mudar qualquer valor deste ficheiro obriga a uma
   **versão nova** (o número no cabeçalho sobe, e há uma linha no §6 a dizer o que mudou e porquê), cometida **antes**
   da bateria nova.
3. **Afinar o leitor a meio de uma bateria anula-a.** A bateria recomeça do zero com a versão nova. As fotos e as
   leituras anteriores à mudança não se juntam às novas nem entram em comparação nenhuma.
4. O guião que lê (o `ocr.ps1` e o `conferir-ocr.py` do §2.3) é **parte da configuração**. Antes de correr a 1.ª
   bateria com esta versão, os dois são cometidos nesta pasta e o relatório cita o SHA-256 de cada um. Se o guião,
   escrito para a v1, não conseguir fazer exactamente o que o §2 diz, isso é uma mudança de configuração (regra 2),
   não um ajuste.

## 1. De onde veio esta configuração: o que se recuperou

**A v1 fixou o motor errado.** A régua da F3 foi o **RapidOCR 1.4.4** sobre a **captura inteira**. O OCR do Windows
foi tentado primeiro e ficou como registo descartado. A v1 não tinha os leitores e partiu do comentário do
`fotos_plano2_f3.gd` (l. 11, «o OCR do Windows corre fora»), que ficou desactualizado depois da troca de motor.

**Os leitores da F3 recuperaram-se.** A busca desta ordem (2026-12-09) encontrou os três na pasta `ferramentas/` da
sede da F3, no PC onde a F3 correu. Foram cometidos **byte a byte**, sem edição, em `leitores/` desta pasta:

| ficheiro (em `provas/vc7-numeros-dano/leitores/`) | data na sede | SHA-256 (igual na sede e no commit) |
|---|---|---|
| `ocr.ps1` (OCR do Windows: registo histórico, §2.5) | 2026-12-08 06:21 | `6a5ecd560735365612ca3934a8c721796403a431f9fd35561d2c4b317c1feb36` |
| `conferir-ocr.py` (RapidOCR, **com** classificador de ângulo) | 2026-12-08 06:29 | `738257b4f317f01cd4b293997c6134e60ef6a9055fa5d6df6209ede02ecf4503` |
| `conferir-ocr2.py` (RapidOCR, **sem** classificador por omissão: **o leitor oficial**) | 2026-12-08 22:11 | `ce1fbdba08f5df092f9c65892f5147cbac7d5a4679b11b60cdd91a51412478dd` |

Onde se procurou e o que se achou:
- **sede da F3**, pasta inteira (`ferramentas/`, `tmp/`, `fotos*/`, `repo/`): os três estão em `ferramentas/`, um
  exemplar de cada. Na mesma sede está também `tmp/rapid.py` (SHA-256
  `f1be4804648867250f68d2ff25e9df8a32f0c65368564651402f4887e817fcd7`), um ensaio de 6 linhas que só imprime o texto
  lido. Não confere nada e não entra na configuração;
- **Drive, área 13** («Trabalho das cadeiras»), todas as subpastas: **nenhum** `ocr*.ps1`, `conferir-ocr*` nem
  `*ocr*.py`. Não há casa da F3 na área 13.

Os números da F3 vêm dos resultados que estão na sede, e esta ordem voltou a obtê-los com os leitores cometidos: a
leitura oficial saiu igual byte a byte (§2.6).

Cada valor do §2 traz a origem:
- **[R]** recuperado de código ou de resultado da F3 (com o ficheiro e a linha);
- **[F]** fixado por esta ordem. É uma escolha e não uma reconstrução.

Ficheiros do jogo de onde se recuperou (SHA-256 dos bytes cometidos; não mudaram de `a4abf17` até `bf7eab8`):

| ficheiro | último commit | SHA-256 |
|---|---|---|
| `rascunhos/cliente/testes/fotos_plano2_f3.gd` | `745ac39` | `25ca101e43e6f1be954f1730393c4fe7e611be1b517280c68567a998d948b7ac` |
| `rascunhos/cliente/testes/medir_numero_dano.gd` | `c3a594b` | `a37f9710b2ef25a785a12c7462763f1b8331f034e50cf85873fc1ffee40fd3a5` |
| `rascunhos/cliente/hud/formula_dado.gd` | `745ac39` | `ad0cf432461c82dd78c428253e93edf87b156996b81d905ccf789e18f11ee8ed` |

Se algum destes ficheiros ou dos três leitores mudar, a bateria seguinte corre com uma configuração diferente e
precisa de uma versão nova deste ficheiro (regra 2).

## 2. Leitor OCR (bateria da F3: dano e fórmula, 20 fotos) — RapidOCR 1.4.4 sobre a captura inteira

### 2.1 Captura: o que vai ao OCR [R]

| parâmetro | valor | origem |
|---|---|---|
| guião | `fotos_plano2_f3.gd`, ponto 3 («a bateria do OCR») | l. 270–326 |
| motor de jogo | Godot 4.7.x com janela. Sem janela não há píxeis. | l. 13 |
| janela | 1920×1080 (`root.size`) | l. 271 |
| fundos (4) | `relva` (24,24), `agua` (35,10), `sombra` (16,22), `colina` (36,37). O orc fica na casa ao lado (+1,0). | l. 275 |
| fotos | 5 por fundo, 20 no total, `ocr-NN-<fundo>.png`. **Esta é a leitura primária: a captura inteira, 1920×1080, sem recorte.** | l. 294–310; `conferir-ocr2.py` l. 5, l. 31 |
| espera | 0,5 s depois do evento (`ESPERA_S`), mais `frame_post_draw` | l. 17, l. 307–308 |
| conteúdo | cada foto tem um ataque que acerta: dano partido em 2 partes (`cortante` 4–8, `fogo` 1–9) e a fórmula. A 4.ª foto de cada fundo leva Desvantagem 1 (2 conjuntos). | l. 294–306 |
| recortes (**só diagnóstico**) | fórmula: rectângulo real de `_hud._aviso` alargado 6 px; dano: caixa de 500×160 px reais à volta dos rótulos de `_hud._numeros`; os dois ampliados ×2 (`INTERPOLATE_CUBIC`). **Lêem-se e registam-se, mas não entram no critério** (§2.3 ponto 5). | l. 70–78, l. 315–318; `conferir-ocr2.py` l. 32, l. 34, l. 45 |
| o que se espera ler | `ESPERADO.json`, uma entrada por foto: `danos`, `formula`, `total`, `faces`, `aviso`, `recorte_dano`, `recorte_formula`, `ficheiro`, `fundo` | l. 134, l. 315–326 |

**Discrepâncias no próprio guião [R]:**
- o comentário do cabeçalho (l. 10) diz que os 4 fundos são «dia, noite, neve, nevoeiro», mas o código usa 4 **sítios**
  do mapa com luz de dia (l. 273–275). A v2, como a v1, fixa os fundos do código (relva, água, sombra, colina);
- o comentário da l. 11 («o OCR do Windows corre fora, `ferramentas/ocr.ps1` + `conferir-ocr.py`») e o da l. 316
  ficaram de antes da troca de motor. Valem os leitores cometidos (§1), não esses comentários. Corrigir os comentários
  mexe no guião cometido e não é preciso para a bateria.

### 2.2 Motor de OCR [R]

| parâmetro | valor | origem |
|---|---|---|
| ferramenta | **RapidOCR**, pacote `rapidocr-onnxruntime` **1.4.4**, chamado em Python por `RapidOCR()` com a configuração do pacote | `conferir-ocr2.py` l. 3, l. 10, l. 14 |
| ambiente | um **venv local** só para o OCR, corrido com `python -I`, **sem rede**: os modelos vêm dentro do pacote e não se descarregam. No venv da F3: Python 3.12.10, `onnxruntime` 1.32.0, `opencv-python` 5.1.0.95, `numpy` 2.5.5, instalados a 2026-12-08 às 06:28, antes de todas as leituras da F3 | `conferir-ocr2.py` l. 2–3; venv da sede da F3 (`pip list`, `pyvenv.cfg`) |
| modelos (ONNX, dentro do pacote) | detecção `ch_PP-OCRv4_det_infer.onnx` (SHA-256 `d2a7720d45a54257208b1e13e36a8479894cb74155a5efe29462512d42f49da9`); reconhecimento `ch_PP-OCRv4_rec_infer.onnx` (`48fc40f24f6d2a207a2b1091d3437eb3cc3eb6b676dc3ef9c37384005483683b`); classificador de ângulo `ch_ppocr_mobile_v2.0_cls_infer.onnx` (`e47acedf663230f8863ff1ab0e64dd2d82b838fceb5957146dab185a89d6215c`) | venv da F3 |
| parâmetros | os do `config.yaml` do pacote, **sem mudança nenhuma** (SHA-256 `bf94a1da4cba828e67b1d61e27cee14d9e7da27c9f272e04048a17e41ae97332`): `text_score` 0,5; det `thresh` 0,3, `box_thresh` 0,5, `unclip_ratio` 1,6, `limit_side_len` 736 (`min`); `max_side_len` 2000; cls `cls_thresh` 0,9. Só `use_cls` muda, e só por chamada (§2.4). | venv da F3; `conferir-ocr2.py` l. 14, l. 20 |
| entrada | o caminho do PNG, que o RapidOCR abre sozinho | `conferir-ocr2.py` l. 20 |
| pré-processamento | **nenhum** da nossa parte: a captura inteira vai como foi gravada | `conferir-ocr2.py` l. 20, l. 31 |
| língua | não se escolhe: o modelo de reconhecimento é o do pacote (chinês e latim, algarismos incluídos) | pacote |

### 2.3 Procedimento de leitura [R] (`conferir-ocr2.py`, sem opções)

O §0 (regra 4) fala do «`ocr.ps1` e do `conferir-ocr.py`» porque o texto vem da v1 sem mudança. Na v2, o guião que
lê a bateria é o **`conferir-ocr2.py`**. Os três leitores estão cometidos em `leitores/` (§1), e o relatório cita o
SHA-256 do `conferir-ocr2.py`.

Para cada uma das 20 entradas do `ESPERADO.json`, pela ordem do ficheiro:

1. **Ler a captura inteira** (`ficheiro`), uma vez (l. 31). O resultado é a lista dos textos que o motor devolve,
   um por caixa detectada, pela ordem do motor. A lista inteira fica no relatório (`inteira.lido`).
2. **Normalizar:** só se tiram os espaços em branco de cada texto (l. 17, l. 24). **Mais nada:** sem trocar `O` por
   `0`, `l` ou `I` por `1`, sem mudar maiúsculas, sem juntar caixas diferentes.
3. **Fórmula** (l. 25): é lida se **um mesmo texto** (uma caixa) contém, como sub-cadeias, a `formula` (p. ex.
   `1d20+3`), o `total` (`TotalN`) e cada conjunto de faces como `[f]`.
4. **Dano** (l. 26): é lido se **um texto (uma caixa) é exactamente igual** aos algarismos das partes, juntos e por
   ordem (danos `5` e `9` → a caixa tem de ser `59`, ou `5 9` antes de tirar os espaços).
   **Não há tokens soltos.** Um algarismo que aparece noutra caixa (o «Orc 1» do rótulo do alvo, um número de outra
   HUD) **não conta como leitura** do dano, nem sozinho nem junto com outro. Esses textos aparecem no `lido` só
   porque o `lido` guarda tudo o que o motor devolveu: não são uma leitura parcial e não vão para nenhuma contagem.
5. **Recortes, só para diagnóstico** (l. 32, l. 34): o mesmo procedimento corre sobre `recorte_formula` +
   `recorte_dano` e é registado em `recortes`. **Não entra no critério nem no código de saída** (l. 45).
6. **Classificar a foto:** passa se a fórmula **e** o dano foram lidos na captura inteira (l. 35).
7. **Critério:** a bateria passa com **20 de 20 fotos** a passar na **captura inteira**, como na F3 (PLANO-2 l. 151:
   «O OCR lê o dano e a fórmula em 20 de 20 capturas»). Código de saída 0 só nesse caso (l. 45). Não há segunda
   leitura nem outra variante para «salvar» uma foto. As contagens de fórmula e de dano em separado ficam no
   relatório, mas não substituem o critério.
8. **Relatório** (cometido com a bateria): a versão e o SHA-256 deste ficheiro; os SHA-256 do `conferir-ocr2.py`, do
   `fotos_plano2_f3.gd` e do `ESPERADO.json`; as versões do RapidOCR, do `onnxruntime`, do `opencv-python`, do `numpy` e
   do Python, e os SHA-256 do `config.yaml` e dos 3 modelos; o commit do jogo; a versão do Godot e o renderizador;
   o `RESULTADO-OCR-sem-cls.json` inteiro.

Uso: `python -I conferir-ocr2.py <pasta-das-fotos>` → `RESULTADO-OCR-sem-cls.json`.

### 2.4 Variantes do classificador de ângulo (nomeadas)

O RapidOCR tem um classificador que decide se cada caixa está a 0° ou a 180° e, se lhe parecer 180°, vira-a antes de
ler. O HUD do jogo **nunca desenha texto rodado**.

| variante | como se corre | estado | resultado na F3 (`fotos-7`, captura inteira) |
|---|---|---|---|
| **V-SEM-CLS** | `conferir-ocr2.py <pasta>` (por omissão: `use_cls=False`, l. 15, l. 20) | **OFICIAL** | fórmula **20/20**, dano 8/20, fotos que passam 8/20 |
| V-COM-CLS | `conferir-ocr.py <pasta>` (configuração do pacote, `use_cls` ligado), ou `conferir-ocr2.py <pasta> --com-cls` | registo; não conta | fórmula 19/20 (a `ocr-19-colina` lida rodada 180°), dano 8/20, fotos que passam 8/20 |

A escolha da V-SEM-CLS é da F3: é a «fórmula 20/20» do `ESTADO-FINAL-F3-NUCLEO`, e esta versão fixa-a por escrito.
Daqui em diante, correr a V-COM-CLS numa bateria é **outra variante** e não conta para o critério. Trocar de variante
a meio de uma bateria anula-a (regra 3).

### 2.5 OCR do Windows: só registo histórico

O `ocr.ps1` (`Windows.Media.Ocr.OcrEngine` em Windows PowerShell; `TryCreateFromUserProfileLanguages`, e `en-US` se
falhar, l. 10–11) foi **o primeiro leitor tentado** na F3. O ESTADO da F3 registou-o com **`pt-BR`**: é um facto da
corrida da F3 e não uma escolha desta configuração. Lia a fórmula mas **não lia os algarismos soltos** nem o «Orc 1»
sobre a relva. Na leitura da F3 (`fotos-5`), o dano ficou vazio nas 20 fotos e passaram 0 de 20. Por isso a F3
**descartou-o como régua**. Fica cometido para se saber o que foi tentado. **Não é leitor de nenhuma bateria desta
configuração.** A leitura `fotos-5` foi conferida por uma versão anterior do conferidor, que a versão de 06:29 do
`conferir-ocr.py` substituiu na sede (a leitura é de 06:25). Essa versão não se recupera, mas não faz falta, porque
o motor foi descartado.

### 2.6 Números da F3: a referência da decisão pendente [R]

Estes números são a **referência válida** da decisão que está à espera do Mestre e do coordenador. Ou se aceita o
estilo actual dos números e se reformula o critério do dano, ou se muda a legibilidade dos números e se repete a
bateria (`ESTADO-FINAL-F3-NUCLEO`, §OCR). Medem a mesma captura com o mesmo leitor que esta v2 fixa.

| leitura da F3 (sede da F3) | SHA-256 do resultado | fórmula (inteira) | dano (inteira) | passam (inteira) | recortes: fórmula · dano · passam |
|---|---|---|---|---|---|
| `fotos-7` · V-SEM-CLS (`conferir-ocr2.py`) · **oficial** | `78062b886cdd044ba4b101f403b7e25d0d3805c1121abede14dd9c220a0814df` | **20/20** | **8/20** | **8/20** | 20 · 18 · 18 |
| `fotos-7` · V-COM-CLS (`conferir-ocr.py`) | `7c2b8e67c53b7a12ab1ac5b9e549d53741efcf4901e52fcb43a280ef6b2ea21f` | 19/20 | 8/20 | 8/20 | 17 · 18 · 16 |
| `fotos-6` · V-COM-CLS (antes da ponta cometida) | `a78c6cc7dc51d4ae0175b38d43e0a5550406cf8b734121b8b46a984b9d4df2c5` | 19/20 | 9/20 | 9/20 | 18 · 17 · 15 |
| `fotos-5` · OCR do Windows (registo, §2.5) | `83262603f83245f8f9a5cf60b998dc2333d9aaa6a87a29f4a38a996e0a98bc54` | — | 0/20 (vazio) | 0/20 | — |

`ESPERADO.json` de `fotos-7`: SHA-256 `7729103dd79b82f895890549a9f35ffdb52745176d70b3090e90720232595fdd`.
Dano na captura inteira por fundo (V-SEM-CLS): água 4/5, sombra 2/5, colina 2/5, relva 0/5.

**Pelo critério do §2.3, a bateria da F3 não passa:** 8 de 20. A fórmula cumpre, o dano não.

**Repetição por esta ordem (2026-12-09).** Os leitores cometidos em `leitores/` correram outra vez, no venv da F3, sobre
uma cópia das 60 imagens `ocr-*` e do `ESPERADO.json` de `fotos-7`:
- `conferir-ocr2.py` (V-SEM-CLS) deu um `RESULTADO-OCR-sem-cls.json` **igual byte a byte** ao da F3 (o mesmo SHA-256,
  `78062b886cdd044ba4b101f403b7e25d0d3805c1121abede14dd9c220a0814df`);
- `conferir-ocr2.py --com-cls` (V-COM-CLS) deu os mesmos textos lidos que o `RESULTADO-OCR.json` da F3, nas 20 fotos e
  em todos os recortes, e as mesmas contagens. O ficheiro difere só pela chave `classificador_angulo` e pelo nome
  (SHA-256 `0e0c82cf77335644e906238c0773ab42902e0270ef9ca8670c5db832beb2184a`).

Isto não é uma bateria nova (§0): é a prova de que os leitores cometidos são os que produziram os números da F3.

## 3. Leitor de tinta da VC7 (não é OCR): tamanho do «7» em píxeis [R, tudo]

Fica aqui porque é o leitor das provas desta pasta. Recuperou-se por inteiro de `medir_numero_dano.gd` (`c3a594b`).
A `ERRATA-VC7-ITEM2.md` §1 já tinha declarado o limiar `dif <= 2`.

| parâmetro | valor | linha |
|---|---|---|
| janelas | 1280×720, 1920×1080, 2560×1440 | l. 24 |
| cor-sonda do preenchimento | magenta `Color(1, 0, 1)`; a forma, a fonte, o `font_size` e o contorno ficam os do jogo | l. 27 |
| tolerância por canal | `tol = 0.25` (cada canal R, G, B a ≤ 0,25 da cor-sonda) | l. 77, l. 85 |
| tinta | a maior componente ligada (vizinhança 8) dos píxeis marcados, dentro do rectângulo real do rótulo | l. 88–, l. 262 |
| referências | o mesmo «7» num SubViewport 1:1, tamanhos **20 a 44** px | l. 25–26, l. 146 |
| casamento | distância `|ΔL| + |ΔA|`; o resultado é o **intervalo** de todos os tamanhos à distância mínima, sem desempate | `_casar`, l. 161–173 |
| aceitação | `dif <= 2` **e** o intervalo inteiro dentro de 28–36 | l. 299 |
| controlo | o mesmo «7» sem contorno, sobre a cor do contorno, em `fundo.position + (0,4; 0,2) × font_size` | l. 275, l. 286–289 |
| imagens de prova | rótulo e máscara ampliados ×8, `INTERPOLATE_NEAREST` (só para ver; não entram na medida) | l. 310–312 |

Leitura **completa**: o guião mediu as 3 janelas, e o rc é 0 (21/21). Sem janela (headless), o guião sai com 0 sem ter
medido (LEIA-ME, «Ficheiros»). **Isso não conta como leitura.**

## 4. Lacunas declaradas

- **L1. Fechada na v2.** O `ocr.ps1`, o `conferir-ocr.py` e o `conferir-ocr2.py` **não se perderam**: estavam na sede
  da F3 e estão cometidos em `leitores/` com SHA-256 (§1). Na v1 a busca não chegou à sede da F3, que não estava
  naquele PC. Fica de fora só a versão do conferidor que leu `fotos-5` com o OCR do Windows (§2.5). Não é precisa,
  porque esse motor foi descartado.
- **L2. Corrigida.** A v1 dizia que não se sabia a língua da F3 e escolhia `pt-BR` para o OCR do Windows. **É facto,
  não escolha:** o ESTADO da F3 registou o OCR do Windows com `pt-BR`. E o OCR do Windows já não é o leitor (§2.5).
  O RapidOCR não tem escolha de língua: o modelo é o do pacote (§2.2).
- **L3.** Não se sabe a versão do Godot nem o renderizador das capturas `fotos-7`. O ESTADO da F3 regista Godot 4.7.2
  nos testes do cliente, mas não diz o renderizador das capturas. A próxima bateria regista os dois (§2.3 ponto 8).
- **L4. Corrigida: a afinação a meio está documentada.** Na F3, o `conferir-ocr.py` (06:29, classificador de ângulo
  ligado, a configuração do pacote) leu a fórmula em **19/20**: a `ocr-19-colina` foi lida rodada 180°. O
  `conferir-ocr2.py` (22:11) é o mesmo leitor **sem o classificador** e leu **20/20** (§2.4). O resto do leitor (o
  motor, os modelos, a normalização e os critérios das l. 23–27) é igual nos dois ficheiros, linha a linha. Os
  números da F3 do §2.6 valem de novo como referência: foram medidos com o leitor que esta v2 fixa. As duas marcas de
  afinação do lado do jogo que a v1 citou (as setas «→» em `formula_dado.gd` l. 13 e a caixa 500×160 em
  `fotos_plano2_f3.gd` l. 316) são de antes da troca para o RapidOCR e não mudaram desde então.
- **L5. Fechada na v2.** A porta falsa da v1 (tokens de algarismos de rótulos alheios a casar com uma parte do dano, e
  os que sobravam «para o relatório») sai: o dano só é lido quando uma caixa inteira é exactamente os algarismos
  das partes (§2.3 ponto 4).
- **L6.** Os fundos do código não são os do comentário do guião (§2.1, «Discrepâncias»).
- **L7.** Os comentários do `fotos_plano2_f3.gd` (l. 11, l. 316) ainda nomeiam o OCR do Windows e o `conferir-ocr.py`
  (§2.1). Valem os leitores cometidos.
- **L8.** As versões do §2.2 são as do venv da F3 tal como estava a 2026-12-09. As pastas foram instaladas a
  2026-12-08 às 06:28, antes de todas as leituras da F3. Não há registo à parte das versões no momento da corrida.
- **L9.** Outro motor (o Tesseract, o OCR do Windows de volta, outro pacote ou outra versão do RapidOCR) ou outros
  parâmetros do `config.yaml` **não são afinação, são outro leitor.** Precisam de uma versão nova deste ficheiro,
  com tudo fixado antes da bateria.

## 5. Como citar

> Leitor: `provas/vc7-numeros-dano/CONFIG-OCR.md` v2, commit `<c>`, SHA-256 `<h>`; variante V-SEM-CLS;
> `conferir-ocr2.py` SHA-256 `ce1fbdba08f5df092f9c65892f5147cbac7d5a4679b11b60cdd91a51412478dd`;
> `rapidocr-onnxruntime` 1.4.4, `config.yaml` SHA-256 `bf94a1da4cba828e67b1d61e27cee14d9e7da27c9f272e04048a17e41ae97332`.

## 6. Histórico de versões

| versão | data | o que mudou | bateria recomeçada |
|---|---|---|---|
| 1 | 2026-12-09 | Primeira fixação, a partir de `fotos_plano2_f3.gd` e `medir_numero_dano.gd` (ponta `a4abf17`). Lacunas L1–L7. | — (nenhuma bateria corrida com a v1) |
| 2 | 2026-12-09 | Conferência config-ocr (640, v1 não aprovada). Os leitores da F3 foram achados na sede da F3 e cometidos em `leitores/` (L1 fechada). §2 reescrita em torno do RapidOCR 1.4.4: a leitura primária é a captura inteira; os recortes servem só para diagnóstico; o oficial é a variante V-SEM-CLS; o OCR do Windows passa a registo histórico. L2 e L4 corrigidas, L5 fechada (sem tokens soltos). Os números da F3 voltam a valer como referência. §0 e §3 iguais aos da v1. | — (nenhuma bateria corrida com a v1; a da F3 é a referência e não se junta a baterias novas) |
