# VC7 item 2: prova real dos números de dano (28–36 px)

A prova «28–36 px» da Volta 4 era só aritmética: `tamanho_numero_dano × hud._escala`. Aqui o número mede-se no que a janela desenha.

Guião: `rascunhos/cliente/testes/medir_numero_dano.gd`. Corre com janela e na arena a sério (arena.tscn, HUD, Estado e Rede, sem servidor). Foi corrido em Godot 4.7.2 no PCDANASA (RTX 4060, gl_compatibility). O ecrã do SO é 1024×768, mas a janela e a textura chegam a cada resolução pedida, e o guião confere isso.

## Método
1. A janela passa para 1280×720, 1920×1080 e 2560×1440. O número «7» chega pelo evento `dano`, por `hud._ao_dano`, e o tempo fica parado para o número não se mexer.
2. **Rasterização.** Só durante a medida, o preenchimento passa a uma cor-sonda (magenta). A forma, a fonte, o `font_size` e o contorno continuam os do jogo. A tinta do «7» é a maior componente ligada de píxeis magenta dentro do rectângulo real do rótulo. Mede-se a largura e a altura em píxeis reais (máscaras em `tinta-x8-*.png`).
3. **Referência.** O mesmo «7» (Open Sans SemiBold, magenta, sobre a cor do contorno) é desenhado num SubViewport 1:1, sem escala, a cada tamanho de 20 a 44 px. O tamanho medido é o **intervalo** de tamanhos da referência cuja tinta casa. Como 30 e 31 dão os dois 15×22, conta-se o intervalo inteiro, sem desempate, e exige-se que caiba todo em 28–36.
4. **Controlo.** Junto ao HUD, na mesma escala do ecrã, desenha-se o mesmo «7» sem contorno. Isto separa o efeito da rasterização do efeito do contorno.
5. **Reforço sobre `hud._escala`.** Verifica-se que `hud._escala` é a escala que o ecrã aplica de facto (`root.get_final_transform()`) e que `font_size × _escala` bate com a medida (±1 px).

Porque não se usou «com e sem o número»: sobre o chão creme, o preenchimento creme não muda o píxel. Além disso, o anti-aliasing do contorno sobre o chão claro deixa pontos soltos com a cor do preenchimento. As primeiras corridas deram 41–43 px por causa disso. Era um artefacto da medida e foi abandonado.

## Resultado
| janela | font_size × _escala | tinta do «7» | medido (px) | 28–36 |
|---|---|---|---|---|
| **antes** 1280×720 | 42 × 0,6667 = 28,00 | 13×18 | **26** | **NÃO** |
| antes 1920×1080 | 36 × 1 = 36,00 | 17×26 | 36 | sim |
| antes 2560×1440 | 27 × 1,3333 = 36,00 | 17×26 | 36 | sim |
| **depois** 1280×720 | 47 × 0,6667 = 31,33 | 15×22 | **30–31** | sim |
| depois 1920×1080 | 34 × 1 = 34,00 | 17×25 | **34** | sim |
| depois 2560×1440 | 25 × 1,3333 = 33,33 | 16×22 | **30–33** | sim |

Dados completos: `medidas-antes.txt`, `medidas-depois.txt` e os logs `medir_numero_dano.janela*.log` (depois: 21 de 21; antes: 19 de 21).

**Achado.** A 1280×720 a prova aritmética dizia 28,0 px, mas o número lia-se como **26 px**. O controlo sem contorno dá 27 px, o que sugere que a fonte rasteriza a 27 (42 × 0,6667 = 27,9999, truncado). O contorno de 4,67 px come mais um píxel ao preenchimento visível. Com o alvo nas bordas (28/36), o desenho saía da gama por baixo.

**Correcção.** `apresentacao.gd` ganhou `NUMERO_DANO_ALVO_MIN_PX = 31` e `NUMERO_DANO_ALVO_MAX_PX = 34`, e `hud.gd` `tamanho_numero_dano` passa a visar o meio da gama. A gama de aceitação continua 28–36. O `feedback_golpe` continua 16/16, headless e com janela («7» = 31,3 px a 1280×720; as 9 janelas da conta continuam em 28–36).

## Ficheiros
- `numero-*.png`: recorte do ecrã à volta do número, com as cores do jogo. `rotulo-x8-*.png`: o rectângulo do rótulo ampliado ×8. `tinta-x8-*.png`: a máscara da tinta medida, ×8.
- `ecra-1280x720.jpg`: o ecrã inteiro a 1280×720 no momento da medida.
- Headless, o guião sai com 0 e diz que não mediu (não há píxeis). Por isso não entra no CI, que é headless.
- `CONFIG-OCR.md`: a configuração fixada dos leitores dos números de dano. A v2 usa o RapidOCR 1.4.4 sobre a captura inteira (variante V-SEM-CLS). O §3 é o leitor de tinta desta prova.
- `leitores/`: os leitores do OCR da F3, cometidos byte a byte da sede da F3, com os SHA-256 no §1 do `CONFIG-OCR.md`: `conferir-ocr2.py` (o oficial), `conferir-ocr.py` (com o classificador de ângulo, só registo) e `ocr.ps1` (o OCR do Windows, registo histórico).
