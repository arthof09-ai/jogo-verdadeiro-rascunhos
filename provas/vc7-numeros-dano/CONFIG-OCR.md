# CONFIG-OCR — configuração fixada do leitor dos números de dano

**Versão: 1** · fixada a 2026-12-09 · ordem «Configuração do leitor OCR dos números de dano» (vem da conferência da F3, sentença 795).
Base: ponta `a4abf17` de `fable/integracao-50`.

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

## 1. De onde veio esta configuração: o que se recuperou e o que não se recuperou

**Lido com franqueza: a configuração do OCR não se recupera dos ficheiros cometidos nesta pasta.**

- `provas/vc7-numeros-dano/` (18 ficheiros na ponta) tem só logs, imagens e textos (`LEIA-ME.md`, `ERRATA-VC7-ITEM2.md`).
  **Nenhum script.** A prova da VC7 **não usa OCR**: mede a tinta do «7» ao píxel, com o guião
  `rascunhos/cliente/testes/medir_numero_dano.gd`. Esse leitor de tinta recupera-se por inteiro e fica fixado no §3.
- A bateria de **OCR** dos números de dano é a da F3 (critério do `PLANO-2-FECHO-DO-JOGO.md` l. 151: «O OCR lê o
  dano e a fórmula em 20 de 20 capturas a 500 ms, sobre 4 fundos (P3 §B3)»). A parte do Godot está cometida:
  `rascunhos/cliente/testes/fotos_plano2_f3.gd` tira as fotos, faz os recortes e escreve o `ESPERADO.json`.
  **O leitor propriamente dito não está cometido.** O guião diz (l. 11): «o OCR do Windows corre fora,
  `ferramentas/ocr.ps1` + `conferir-ocr.py` da sede». Procurei:
  - em todos os ramos remotos (`git grep` por `conferir-ocr`, `OcrEngine` e `Windows.Media.Ocr`): só aparece a menção
    no `fotos_plano2_f3.gd`;
  - no PC desta ordem, na pasta do utilizador até 7 níveis de profundidade, incluindo todas as sedes locais:
    nenhum `ocr.ps1` nem `conferir-ocr.py`.
  A sede da F3 não está neste PC.

O que segue é a configuração **fixada a partir do script existente mais próximo** (`fotos_plano2_f3.gd`). Cada valor
traz a origem:
- **[R]** recuperado de código cometido (com o ficheiro e a linha);
- **[F]** fixado por esta ordem porque o original se perdeu. É uma escolha e não uma reconstrução: não se sabe se a
  corrida da F3 o usou assim.

Ficheiros de onde se recuperou (SHA-256 dos bytes cometidos na ponta `a4abf17`):

| ficheiro | último commit | SHA-256 |
|---|---|---|
| `rascunhos/cliente/testes/fotos_plano2_f3.gd` | `745ac39` | `25ca101e43e6f1be954f1730393c4fe7e611be1b517280c68567a998d948b7ac` |
| `rascunhos/cliente/testes/medir_numero_dano.gd` | `c3a594b` | `a37f9710b2ef25a785a12c7462763f1b8331f034e50cf85873fc1ffee40fd3a5` |
| `rascunhos/cliente/hud/formula_dado.gd` | `745ac39` | `ad0cf432461c82dd78c428253e93edf87b156996b81d905ccf789e18f11ee8ed` |

Se algum destes ficheiros mudar, a bateria seguinte corre com uma configuração diferente: precisa de uma versão nova
deste ficheiro (regra 2).

## 2. Leitor OCR (bateria da F3: dano e fórmula, 20 fotos)

### 2.1 Captura: o que vai ao OCR [R]

| parâmetro | valor | origem |
|---|---|---|
| guião | `fotos_plano2_f3.gd`, ponto 3 («a bateria do OCR») | l. 270–326 |
| motor de jogo | Godot 4.7.x com janela. Sem janela não há píxeis. | l. 13 |
| janela | 1920×1080 (`root.size`) | l. 271 |
| fundos (4) | `relva` (24,24), `agua` (35,10), `sombra` (16,22), `colina` (36,37). O orc fica na casa ao lado (+1,0). | l. 275 |
| fotos | 5 por fundo, 20 no total, `ocr-NN-<fundo>.png` | l. 294–310 |
| espera | 0,5 s depois do evento (`ESPERA_S`), mais `frame_post_draw` | l. 17, l. 307–308 |
| conteúdo | cada foto tem um ataque que acerta: dano partido em 2 partes (`cortante` 4–8, `fogo` 1–9) e a fórmula. A 4.ª foto de cada fundo leva Desvantagem 1 (2 conjuntos). | l. 294–306 |
| recorte da fórmula | rectângulo real de `_hud._aviso`, alargado **6 px** para cada lado, cortado à imagem | l. 315 |
| recorte do dano | caixa de **500×160 px** reais, centrada no centro da união dos rótulos de `_hud._numeros`, sem folga | l. 316–318 |
| ampliação | cada recorte ×**2**, `Image.INTERPOLATE_CUBIC`, gravado em PNG | `_recorte`, l. 70–78 |
| o que se espera ler | `ESPERADO.json`, uma entrada por foto: `danos` (os valores das partes, em texto), `formula` (a expressão, p. ex. `1d20+3`), `total` (`Total N`), `faces`, `aviso` (o texto inteiro do Aviso), `recorte_dano`, `recorte_formula`, `ficheiro`, `fundo` | l. 134, l. 315–326 |

**Discrepância no próprio guião [R]:** o comentário do cabeçalho (l. 10) diz que os 4 fundos são «dia, noite, neve,
nevoeiro». O código usa 4 **sítios** do mapa com luz de dia (l. 273–275, «o evento `ambiente` não muda a luz da
arena da jogadora»). **A v1 fixa os fundos do código** (relva, água, sombra, colina). Se a conferência quiser os
fundos de luz e clima, isso é uma v2, com o guião mudado antes da bateria.

### 2.2 Motor de OCR

| parâmetro | valor v1 | origem |
|---|---|---|
| ferramenta | **OCR do Windows**: `Windows.Media.Ocr.OcrEngine` (WinRT), chamado de Windows PowerShell 5.1 | [R] o motor (l. 11, l. 316, «o OCR do Windows»); [F] a chamada por PowerShell 5.1 (o nome `ocr.ps1` sugere-a, mas o guião perdeu-se) |
| versão | o motor vem com o Windows e não tem versão própria. **A versão é a build do SO**, que o relatório da bateria regista. Referência deste PC à data: Windows build **26300.10075** (26H2), `MaxImageDimension` = 10000. | [F] |
| língua | **`pt-BR`** (`OcrEngine.TryCreateFromLanguage`). Se a língua não estiver instalada, o guião pára com erro; não cai para outra língua nem para `TryCreateFromUserProfileLanguages`. Neste PC estão instaladas `en-US`, `it-IT` e `pt-BR`. | [F]: não se sabe que língua a F3 usou |
| entrada | o PNG do recorte (§2.1), **tal como foi gravado**: descodificado com `BitmapDecoder` para `SoftwareBitmap` (BGRA8) | [F] |
| pré-processamento | **nenhum** além do ×2 cúbico feito no Godot (§2.1): sem binarização, sem limiar, sem inversão, sem mais escala, sem nitidez nem filtros | [R] o ×2; [F] «nada mais» |
| PSM / modo de página | **não se aplica**: o OCR do Windows não tem PSM (isso é do Tesseract). O motor detecta as linhas sozinho. | — |
| limiares de confiança | **não se aplica**: o `OcrResult` do Windows não dá confiança por palavra. Não se filtra nada por confiança. | — |
| ângulo | `OcrResult.TextAngle` regista-se mas não se usa | [F] |

### 2.3 Procedimento de leitura

Para cada uma das 20 entradas do `ESPERADO.json`, pela ordem do ficheiro:

1. **Ler.** `ocr.ps1` faz o OCR de `recorte_dano` e de `recorte_formula`, uma vez a cada um (sem repetições nem
   «melhor de N»). Guarda, por recorte, o texto bruto: as `OcrLine.Text` pela ordem do motor, unidas por `\n`.
   O texto bruto vai inteiro para o relatório.
2. **Normalizar** (no `conferir-ocr.py`, igual para os dois recortes):
   - Unicode NFC;
   - tirar **todos** os espaços em branco (o motor parte `1d20+3` em `1d20 +3` conforme o espaçamento);
   - **sem substituição de caracteres**: `O` por `0`, `l` por `1`, `S` por `5` e as outras trocas **não** se corrigem.
     Uma troca destas é leitura errada;
   - maiúsculas e minúsculas: mantêm-se (o `d` de `1d20` e o `Total` comparam-se tal como estão).
3. **Dano: quando a leitura está completa.** Os *tokens* são as sequências máximas de algarismos (`[0-9]+`) no texto
   normalizado do `recorte_dano`. A leitura está **completa** se cada valor de `danos` casa com um token **diferente**
   que tem exactamente esse valor (emparelhamento um-para-um). Assim um «12» não conta como «1» e «2», e dois
   valores iguais precisam de dois tokens. Os tokens que sobram **não chumbam**, mas vão para o relatório (ver §4,
   lacuna L5).
4. **Fórmula: quando a leitura está completa.** No texto normalizado do `recorte_formula` têm de aparecer, como
   sub-cadeias:
   - a `formula` sem espaços (p. ex. `1d20+3`);
   - cada face de cada conjunto, como `[N]`;
   - o `total` sem espaços (`TotalN`).
   O resto do `aviso` (o «com Desvantagem 1», o «-2 = 14», etc.) não se exige. O texto lido fica registado na mesma.
5. **Classificar cada foto:**
   - **completa**: o dano está completo **e** a fórmula está completa;
   - **parcial**: pelo menos um dos itens dos pontos 3–4 foi lido, mas não todos. O relatório diz quais faltaram;
   - **nula**: nenhum item lido, ou o OCR devolveu texto vazio.
6. **Critério.** Passa com **20 de 20 completas**, como diz o PLANO-2 l. 151. Uma parcial é chumbo. Não há segunda
   leitura, outra língua nem outro recorte para «salvar» uma foto.
7. **Relatório** (cometido com a bateria): a versão e o SHA-256 deste ficheiro; os SHA-256 do `ocr.ps1`, do
   `conferir-ocr.py`, do `fotos_plano2_f3.gd` e do `ESPERADO.json`; o commit do jogo; a build do Windows; a versão
   do Godot e o renderizador; o PC. Depois, por foto: o fundo, o texto bruto dos 2 recortes, os tokens, o que se
   esperava e a classificação.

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

- **L1.** O `ocr.ps1` e o `conferir-ocr.py` da F3 **perderam-se** (não estão cometidos nem neste PC). Não se sabe como
  a F3 os chamou nem como conferiu. Tudo o que no §2.2–2.3 está marcado [F] é escolha desta ordem.
- **L2.** **Não se sabe que língua do OCR a F3 usou.** A v1 fixa `pt-BR`.
- **L3.** Não se sabe a build do Windows, a versão do Godot nem o renderizador da corrida da F3. A VC7 diz Godot 4.7.2,
  gl_compatibility e PCDANASA, mas isso é a prova de tinta e não a do OCR.
- **L4.** **A afinação a meio que a conferência registou não se reconstitui.** Os comentários cometidos mostram duas
  marcas de afinação durante o desenvolvimento: «com "→" o OCR engolia as faces curtas» (`formula_dado.gd` l. 13) e
  «o OCR do Windows não lê 2 algarismos soltos num recorte justo», que levou à caixa de 500×160 (`fotos_plano2_f3.gd`
  l. 316). Não se sabe que valores tinha o leitor antes e depois. **Nenhum resultado da bateria da F3 se compara com
  baterias feitas com esta v1.**
- **L5.** O recorte do dano (500×160 à volta do alvo) pode apanhar outros algarismos: o nome «Orc 1», se estiver
  desenhado, e números de outras HUD. Como os tokens a mais não chumbam (§2.3 ponto 3), um «1» alheio pode casar com
  um `fogo` de valor 1. A v1 **não** resolve isto, porque mudar o recorte seria mudar o guião cometido. Os tokens a
  mais ficam no relatório para a conferência ver. Corrigir isto é trabalho de uma v2.
- **L6.** Os fundos do código não são os do comentário do guião (§2.1, «Discrepância»).
- **L7.** O OCR do Windows não tem PSM nem confiança. Se uma bateria futura quiser o Tesseract, isso não é afinar,
  é **outro leitor**: precisa de uma versão nova deste ficheiro, com a versão do Tesseract, o PSM, o OEM, a língua e
  o pré-processamento todos fixados.

## 5. Como citar

> Leitor: `provas/vc7-numeros-dano/CONFIG-OCR.md` v1, commit `<c>`, SHA-256 `<h>`; `ocr.ps1` SHA-256 `<…>`;
> `conferir-ocr.py` SHA-256 `<…>`.

## 6. Histórico de versões

| versão | data | o que mudou | bateria recomeçada |
|---|---|---|---|
| 1 | 2026-12-09 | Primeira fixação, a partir de `fotos_plano2_f3.gd` e `medir_numero_dano.gd` (ponta `a4abf17`). Lacunas L1–L7. | — (nenhuma bateria corrida com a v1) |
