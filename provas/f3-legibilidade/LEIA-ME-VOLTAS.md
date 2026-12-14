# F3 — legibilidade dos números de dano (opção A): as voltas de estilo e o fecho

Continua o `LEIA-ME.md` desta pasta (passo 1, v0 = 9/20), que fica como estava. O ponto de partida é o 9/20 da
ponta actual, como mandam a ORDEM-RETOMA e a ORDEM-RETOMA2. O leitor é o mesmo: CONFIG-OCR v2, V-SEM-CLS,
`conferir-ocr2.py` SHA-256 `ce1fbdba…78dd`, venv da F3, `python -I`, sem rede. A leitura primária é a captura
inteira 1920×1080 e o critério é 20/20. Os recortes servem só de diagnóstico. A captura é a do guião do jogo
`testes/fotos_plano2_f3.gd`, sem mudanças. O `ESPERADO.json` das voltas é igual byte a byte ao da v0.

## As voltas (bateria canónica, captura inteira)

| volta | o que mudou na apresentação (sobre a anterior) | **inteira** | recortes | falham | pasta |
|---|---|---|---|---|---|
| v0 | — (ponta `a969542`) | 9/20 | 18/20 | 11 | `v0-ponta/` |
| v1 | contorno `maxi(4, fonte×0,35)` → `maxi(6, fonte×0,6)` | 12/20 | 17/20 | 8 | `voltas/v1-contorno/` |
| v2 | + folga entre as partes do golpe `fonte×0,6` → `fonte×0,2` | 18/20 | 20/20 | 09-agua, 12-sombra | `voltas/v2-folga/` |
| v3 | + halo (sombra escura 0,6) — **desfeito** | 17/20 | 20/20 | 04, 12, 14 | `voltas/v3-halo/` |
| v4 | sem halo; contorno `maxi(8, fonte×0,8)` — **desfeito** (volta-se à v2) | 17/20 | 20/20 | 09, 12, 14 | `voltas/v4-contorno08/` |
| **v5** | v2 + **negrito** (`FontVariation.variation_embolden` 1,0 sobre a letra do tema) + teto do alvo **34 → 36 px** | **20/20** | 20/20 | — | `voltas/v5-negrito36/` |
| v5b | repetição da v5 (mesma ponta `a088944`), para ver se é estável | **20/20** | 20/20 | — | `voltas/v5b-negrito36-repete/` |

Em cada pasta há `RESULTADO-OCR-sem-cls.json`, o log do leitor (`bateria-*.log`) e o log da captura (`fotos-*.log`,
onde o caminho da sede aparece como `<sede>/`).

## Porque é que a v5 resolve (diagnóstico; nada disto é critério)

1. **O leitor lê o NEGATIVO da captura.** O `conferir-ocr2.py` passa o caminho do ficheiro ao RapidOCR 1.4.4. O
   `load_img` do RapidOCR, quando recebe um PNG RGBA (as capturas do Godot são RGBA com alfa 255), chama
   `cvt_four_to_three`. Como a média da imagem é > 0, essa função faz `bitwise_not`. O motor vê, portanto, números
   escuros com contorno branco. Isto é o comportamento do leitor e fica como está. Só serve para perceber a medição.
2. **O que se perdia era a caixa do detector, não a leitura.** Nos falhanços da v2, o detector DB não dá caixa
   nenhuma para o número (`diag/lote.py`: o número não aparece na lista de recortes). No negativo, o contorno da
   caixa do número tem score 0,36, abaixo do `box_thresh` 0,5. Sem inverter, a mesma caixa tem 0,83
   (`diag/det2.py`).
3. **O que pesa é a altura.** Numa captura que falhava, ampliar só a zona do número 12 % já faz o detector vê-lo.
   Esticá-la só na horizontal não chega (`diag/escala.py`).
4. **Variantes no arnês** (`diag/_diag_f3leg.gd.txt`, um guião de diagnóstico que **não** entra no jogo; conta
   só o dano, com a mesma regra do leitor). O fundo de água e de sombra muda de captura para captura, por isso a
   mesma variante dá ±1–2. Resultados (`diag/diag-variantes-r*-ocr.log`):
   - v2 sozinha: 17, 18, 17, 18;
   - anel exterior branco: 12; cinzento: 16;
   - só negrito 0,6 / 0,8 / 1,0: 18–19 / 16–18 / 19, 19;
   - negrito 1,2: 18;
   - placa escura do golpe: 19, e com negrito: 19–20;
   - **negrito 1,0 + 36 px: 20, 20, 20, 19**;
   - negrito + 36 + placa: 18, 18, 18;
   - negrito + 36 com contorno 0,7: 18, 18.

   A escolha é a variante que mais acerta e que menos muda o estilo (sem placa, sem anel).

## O que mudou no cliente (commit `a088944`)

- `dados/apresentacao.gd`: novo `NEGRITO_DANO := 1.0`. `NUMERO_DANO_ALVO_MAX_PX` passa de 34 para 36, a borda de
  cima da gama V1.2 (28–36). O mínimo (31) não muda.
- `hud/hud.gd` (`_ao_dano`):
  - a letra do número é a do tema com o traço engrossado (`_fonte_dano()`, uma `FontVariation` por HUD);
  - o contorno passa a `maxi(6, fonte×0,6)` e a folga entre as partes do golpe a `fonte×0,2` (ambos da v2).
- **Fica igual:** as cores por tipo de dano, a cor do contorno (preto; vermelho-escuro quando o golpe é em mim), a
  subida e o desvanecer, o sítio onde o número nasce e os valores do dano.
- **Medição real** (`testes/medir_numero_dano.gd`, com janela e sem mudanças, rc=0): 1280×720 → 29–31 px,
  1920×1080 → **36 px**, 2560×1440 → 34–35 px. Tudo dentro de 28–36. A 1920×1080 o número fica na borda de cima da
  gama.
- Testes do cliente (`rodar_testes.gd`, headless) na ponta: **399/399, rc=0**.

## Fotos antes/depois (captura inteira 1920×1080, a mesma cena)

- `antes-ocr-01-relva-1920x1080.png` (v0, já cometida) e `depois-ocr-01-relva-1920x1080.png` (v5). Dano 5 + 9 →
  «59». Correcção ao `LEIA-ME.md`: lá está escrito «5 e 0 → «50»», mas o `ESPERADO.json` diz `["5", "9"]`.
- `antes-ocr-12-sombra-1920x1080.png` (v0) e `depois-ocr-12-sombra-1920x1080.png` (v5). Dano 6 + 1 → «61». É o caso
  que falhava em todas as voltas de v0 a v4.

## SHA-256 dos ficheiros novos desta pasta

Estão em `SHA256-novos.txt`. O `retoma-i0004/depois.txt` e o `MANIFESTO-SHA256.txt` foram refeitos com
`actualizar-listas.py`: `hud.gd` e `apresentacao.gd` têm o SHA novo e não há ficheiros novos em `rascunhos/`.
