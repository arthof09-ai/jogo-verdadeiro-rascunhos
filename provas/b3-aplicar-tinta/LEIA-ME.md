# B3-APLICAR-TINTA: a tinta da sombra (`tingir_sombra()`) aplicada ao jogo

Conta 1 (PC do cunhado), 2026-12-10/11. Decisão (d) da conferência B3-CORRECAO-SOMBRA: aplicar já o candidato
`provas/b3-correcao-sombra/candidato/candidato-luz_floresta.patch`. A exposição da noite (p5 das 18,5 h e 22 h) é
outra ordem; aqui NÃO se afinou nada.

## O que muda no jogo
Só `rascunhos/cliente/mapa/floresta/shaders/luz_floresta.gdshaderinc` (+25/−2): a função `tingir_sombra()` e a sua
chamada em `luz_pintada()`. O `git diff` é byte a byte igual ao `git apply` do patch candidato (conferido com `cmp`).

## Medição diferencial com a tinta (`medicao/`)
Ferramenta `cenas/arena/ferramentas/medir_b3_sombra_diferencial.gd` (a do B3-DIFERENCIAL), limiar ΔL\* 3,
8 rumos × 3 amostras = 24 quadros (mediana), 4 horas × 2 resoluções. 256/256 reposições ok.
`compara-candidato.md`: lado a lado com `provas/b3-correcao-sombra/candidato/medicao-candidato.json`.

| hora | res. | p5 L\* (pior) · limiar | p5 candidato | croma | matiz | p5 | croma ≥6 | matiz 230–320° |
|---|---|---|---|---|---|---|---|---|
| 6,5 | 1920x1080 | 17,0 (16,1) · ≥15 | 17,0 | 10,4 | 277,9° | ✔ | ✔ | ✔ |
| 15 | 1920x1080 | 20,2 (17,0) · ≥15 | 20,2 | 15,8 | 270,1° | ✔ | ✔ | ✔ |
| 18,5 | 1920x1080 | 14,3 (13,5) · ≥15 | 14,3 | 10,2 | 285,6° | ✘ (esperado) | ✔ | ✔ |
| 22 | 1920x1080 | 3,6 (3,1) · ≥10 | 3,6 | 20,0 | 284,8° | ✘ (esperado, tecto) | ✔ | ✔ |
| 6,5 | 873x393 | 15,1 (14,7) · ≥15 | 15,1 | 10,4 | 278,1° | ✔ | ✔ | ✔ |
| 15 | 873x393 | 18,6 (16,5) · ≥15 | 18,6 | 14,7 | 269,6° | ✔ | ✔ | ✔ |
| 18,5 | 873x393 | 13,0 (12,5) · ≥15 | 13,0 | 10,2 | 285,6° | ✘ (esperado) | ✔ | ✔ |
| 22 | 873x393 | 3,7 (3,2) · ≥10 | 3,7 | 19,3 | 284,6° | ✘ (esperado, tecto) | ✔ | ✔ |

Matiz 8/8 · croma 8/8 · p5 igual ao candidato nas 8 linhas (Δ 0,0). O p5 das 18,5 h e 22 h fica abaixo do limiar
pelo tecto teórico (`provas/b3-correcao-sombra/candidato/tecto-rumo0.txt`) — é da ordem da exposição.

`antes/`: a mesma ferramenta no código sem tinta (32c42f9), 15 h e 22 h a 1920×1080, para as capturas.
`capturas/`: `antes_*` / `depois_*` (sombras ligadas, rumo 0) às 15 h e 22 h.

## Guardas (`guardas/`)
- **VC5** (silhueta, `medir_b3_horas.gd`, 4 horas × 2 res.): tinta vs antes (32c42f9) — 0 de 8 linhas com regressão
  da % de quadros-figura ≥ 2,0 (`guardas/vc5/guarda-vc5.md`).
- **VC8** (56 células: 4 luas × 7 horas × 2 res., critérios de `provas/vc8-noite-fases/LEIA-ME.md`):
  **56/56** células passam (silhueta ≥ 2,0 em ≥ 95 %, sem lavar: 0,00 % px L\* ≥ 90, L\* fig. ≤ 69,6); 0 células com %
  abaixo de `provas/vc8-noite-fases/medicao-depois.json`; mínimos a ±0,05 da referência (`guardas/vc8/guarda-vc8.md`).

## Testes headless (`testes/`)
Os 8 passos Godot do job «cliente» do `testes.yml` na árvore final: todos rc=0, 0 erros de script/shader.
`rodar_testes` 372/372 · `abrir_scripts` 132 scripts, 0 falhas · `abrir_clareira` 22/22 · `abrir_mestre` 67/67 ·
`pecas_mestre` 337/337 · `ecra_mestre_retrato` 855/855 · `medir_mestre` 0 falhas · `medir_painel_config` 0 falhas.

## Ferramentas (`ferramentas/`)
`cadeia.sh` (a sequência das medições), `corre.sh`/`espera_gpu.sh` (correr com a GPU livre), `tabela.py`,
`compara.py` (vs candidato), `guardas.py` (VC5/VC8), `testes-final.sh`. Correr os .py com `PYTHONIOENCODING=utf-8`
no Windows.
