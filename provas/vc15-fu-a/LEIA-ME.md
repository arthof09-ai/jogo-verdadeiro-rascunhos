# FU-A da VC15 — intervalo do nome da vez no estado inicial (retrato)

**O defeito (declarado na VC15).** No Mestre em retrato na web, no início da batalha (ordem vazia, com `vezId`), o
nome da vez no cartão deitado encostava ao texto «A ordem forma-se…» («Heroína T…A ordem forma-se»): **0,75 px CSS**
entre os glifos.

**A correcção** (`rascunhos/cliente/hud/caixa_ordem.gd`, `_largura_vazia`). Com o cartão deitado, o rótulo do texto
vazio leva uma margem à esquerda de ¼ de letra (`INTERVALO_VAZIA_DEITADO_EM_LETRAS`), **dentro** do rótulo:
- com `encher_largura` (retrato), a largura do rótulo continua a que a caixa deixa e o intervalo sai da largura do
  texto. A largura não muda e nada passa da faixa. A tentativa da VC15 somava o intervalo **por fora** da conta,
  e o texto passava 1,31 px CSS da caixa (30 falhas de «fora»);
- sem `encher_largura` (paisagem), o intervalo soma-se ao mínimo, por isso o texto fica com as mesmas 6 letras;
- com o cartão em pé (HUD da jogadora, Mestre fora da web) não há intervalo e o rótulo fica como era.

O texto continua em 2 linhas e a faixa continua com 108,75 px CSS. A guarda da D-AUD-03 (`vez_mostrada = …`),
`na_vez`, `proximos`/`sequencia` e os testes não mudaram.

## Medida (px CSS, `geometria.log`)

| | glifos do nome | glifos do texto | **intervalo** | linhas do texto | rótulo do texto | faixa |
|---|---|---|---|---|---|---|
| antes (`aaf2090`) | 57,56–137,06 | 137,81–335,63 | **0,75** | 2 | 137,81–343,50 | 108,75 |
| depois | 57,56–137,06 | 142,31–340,13 | **5,25** | 2 | 137,81–343,50 | 108,75 |

`ecra_mestre_retrato` **855/855**, `fora` 0,00 em todas as medidas. As 68 medidas do tabuleiro são iguais, linha a
linha, às da VC15 `a4abf17`, que eram iguais às da base `4067520`.

## Ficheiros
- `caixa-antes.png`, `caixa-depois.png`: recorte da caixa da ordem (px de aparelho, DPR 3).
- `ecra-retrato-antes.jpg`, `ecra-retrato-depois.jpg`: o ecrã inteiro, 1080×1920 (= 360×640 CSS).
- `geometria.log`: as linhas `GEOMETRIA-FU-A` antes/depois, o resultado do `ecra_mestre_retrato` e as suas 68 medidas.
- `ferramentas/intervalo.gd`: a sonda que mede o intervalo e tira as fotos (corre com render):
  `godot --path rascunhos/cliente -s ../../provas/vc15-fu-a/ferramentas/intervalo.gd -- --saida=<pasta> --foto`.
  Sem `--foto` corre em `--headless` e só mede.
