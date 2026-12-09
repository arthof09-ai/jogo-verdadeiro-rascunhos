# ERRATA ao ESTADO-FINAL da Volta de Código 4
Data: 2026-12-08. Escrita na Volta de Código 7 (item 3), PC do cunhado, conta 1. O original `ESTADO-FINAL-VOLTA-CODIGO-4.md` não foi editado.

## A frase errada (secção «Item 1B — Errata»)
> A errata foi escrita antes de existir o commit do F137 e diz que ele fechou em `62707b6`.

Isto é impossível: um texto escrito antes de um commit não pode citar o hash desse commit.

## O que aconteceu
A errata da Volta 2 foi escrita **depois** do commit do F137:
- o commit `62707b600586cf2002ac835fbece11571139f35f` tem data de autor e de commit **2026-12-08 01:27:32 -0300** (`git log`);
- `D:\RPG_Local\volta-codigo-2\ERRATA-ESTADO-FINAL-VOLTA-CODIGO-2.md` tem mtime **2026-12-08 01:27:46 -0300**, 14 s depois. O sha256 continua `453730d3…a6fd5f` e a linha 17 cita `62707b6`.

Frase corrigida: «A errata foi escrita logo depois do commit do F137 (14 s depois, pelo mtime) e diz que ele fechou em `62707b6`.»

Só esta frase muda. O resto do ESTADO-FINAL da Volta 4 não é tocado por esta errata.
