# B3-SEPARA-LUZ-REFORCO — separação da luz da sombra (1,40 : 37,0) + reforço da figura 37,5 → 38,0

Conta 1, 2026-12-12. Caminho (b) da sentença da conferência B3-SEPARA-LUZ (900/1000): manter a separação com o par
fixo e repor o contraste do lado da figura com `reforco_noite_ambiente`, **sem baixar nenhum critério nem limiar**.
Base de comparação («antes»): 08596a6 sem patch. «Depois»: 08596a6 + o patch da separação (`ciclo_dia.gd`,
`EXPO_ENTARDECER` 1,4 · `EXPO_NOITE` 37,0) + `reforco_noite_ambiente` 38,0 (`campo_floresta.gd`).

## O que muda no código
- `rascunhos/cliente/mapa/floresta/ciclo_dia.gd` — o patch da separação (2.132 B), aplicado limpo, sem edição.
- `rascunhos/cliente/mapa/floresta/campo_floresta.gd` — `reforco_noite_ambiente` 37,5 → **38,0**. Só esta alavanca;
  `reforco_noite_compensa_fase` 0, `reforco_noite_lua` 0 e `reforco_noite_piso` 0,25 intocados.
- `rascunhos/servidor/dados/terreno-floresta.json` — refeito com `exportar_terreno.gd`: o pacote leva o SHA de cada
  fonte do terreno e `campo_floresta.gd` é uma delas. Diff estrutural: muda SÓ
  `cabecalho/fontes/mapa/floresta/campo_floresta.gd`; o terreno é igual (`logs/exportar-terreno.log`).

## Degraus do reforço (declarados antes de afinar: +0,5 a partir de 37,5; avaliação sequencial)
`medicoes/tabela-degraus.md` (das linhas `[b3]` cruas de `logs/grelha-1.corrida.log`). 37,5: lado (i) falha
(lua 0 · 19,5 h 93,8 %; lua 14 · 22 h 93,8 %). **38,0: primeiro degrau que cumpre (i) (100 % · 96,9 %) sem violar (ii)
(L\* máx. 69,7; 0 % px ≥ 90).** 38,5 já toca 70,0 na lua 14 · 5,25 h — os degraus acima ficam só como custo.

## Critérios (todos herdados sem edição) — no par final
| critério | resultado | fonte |
|---|---|---|
| Sombra p5 L\* ≥15 (18,5 h) / ≥10 (22 h), 2 res., `p5_aceso` nas 8 linhas | **4/4** (16,7 · 15,1 · 11,0 · 10,0) | `medicoes/tabela-sombra-8-linhas.md`, `medicao-dif-final.json` |
| Matiz 230–320°, croma ≥6 | **8/8** | idem |
| VC5 MEDIDA no par final | **0/8 regressões** | `medicoes/guarda-vc5.md`, `medicao-vc5-{final,base}.json` |
| VC8 (silhueta ≥2,0 em ≥95 %; L\* ≤70; px ≥90 ≤1 %) | **56/56** (base: 56/56) | `medicoes/tabela-vc8-final.md`, `medicao-vc8-final.json` |
| Nenhuma célula acima de L\* 70 | máx. **69,7** (lua 14 · 5,25 h · 1920) | idem |
| Testes headless | **372/372** + 15 guiões verdes | `logs/testes-final.resumo.txt` |

A VC8 (4 luas × 7 horas × 2 res. = 56 células, 96 quadros-figura cada) foi medida em 16 partes com JSON próprio
(`logs/vc8-*-r*.corrida.log`) e fundida por `ferramentas/funde_vc8.py`, que confere as 56 células sem repetidos.

## Ponto 6 — terceiro consumidor (`cenas/arena/clima_arena.gd`): MEDIDO
Ferramenta `ferramentas/clima_horas.gd` (modo `renders` do `neve_no_mapa.gd`, horas 15 · 18,5 · 19,5 · 22 · 5,25,
nevasca F=1 e limpo) + `compara_clima.gd`. Δclima = (nevasca − limpo)\_depois − (nevasca − limpo)\_antes, píxel a
píxel (`medicoes/clima-compara-final.md`): 15 h +0,45 (controlo) · 18,5 h +3,0 · **19,5 h +5,9 (b\* −8,2)** ·
22 h +1,9 · **5,25 h +5,3 (b\* −7,6)**. O «clamp mínimo do shader» NÃO prende. A neve da arena fica mais clara e mais
azul ao crepúsculo e de noite. Não há critério na ordem para esta camada: vai em capturas (`capturas/clima/`) para o
olho do Mestre. O reforço 38,0 quase não mexe aqui (= 37,5 a ±0,03, `medicoes/clima-compara-37.5.md`).

## Capturas
- `capturas/sombra/` — antes/depois às 18,5 h, 22 h e 5,25 h, 1920×1080 e 873×393 (quadro do jogo, rumo 0).
- `capturas/figura/` — a figura às 22 h e 5,25 h, lua 0 e lua 14, nas 2 resoluções, antes/depois.
- `capturas/clima/` — nevasca e limpo (sem flocos) às 18,5 · 19,5 · 22 · 5,25 h, antes/depois.

Motor Godot 4.7.2 oficial, AMD Radeon RX 7900 XTX, janela fora do ecrã; GPU <90 % no arranque de cada medição.
Caminhos e nomes de máquina redigidos (`<SEDE>`, `<PASTA_UTILIZADOR>`, `<MAQUINA>`).
