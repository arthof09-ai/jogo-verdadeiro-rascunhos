# SHA-256 completo da cópia da sede (fecha a reconciliação sede↔repo da F4 §3)

Ficheiro: `plano2-f4-dados-1\ESTADO-FINAL-PLANO2-F4-DADOS.md` — a cópia exacta da sede antiga da F4 §3 (dados físicos),
neste PC (conta 1), não mexida, **4.183 B**.

```
49f8b37c47ce6eef2b763483a7afde66d04fde52d82a77c1b3fe5d567556d8a4  ESTADO-FINAL-PLANO2-F4-DADOS.md
```

- Medido pelo coordenador na cópia descarregada por SFTP: `49f8b37c47ce6eef2b763483a7afde66d04fde52d82a77c1b3fe5d567556d8a4`.
- Medido nesta ordem (2026-12-08, `sha256sum` do Git Bash no ficheiro da sede antiga, `wc -c` = 4183): **igual**, os 64 hex.

Com isto, o `sha256 49f8b37c…56d8a4` abreviado na tabela de `ESTADO-FINAL-PLANO2-F4-FOLLOWUPS.md` (linha da sede
antiga) fica com o valor completo cometido, e a reconciliação sede↔repo — que assentava no `cmp` do executor — fica
fechada por um hash verificável por terceiros.

## CI no fecho deste papel

A Sonda de privacidade falhou na ponta deste papel (`655bc4d`) com **a mesma** e única ocorrência nova que já falhava
na base `1f0f878` (`ESTADO-FINAL-VOLTA-CODIGO-9.md:3`, forma 2) — falha pré-existente, não introduzida aqui. Extractos
cometidos: `logs/sonda-1f0f878-base.extracto.log` e `logs/sonda-655bc4d-papel.extracto.log`. O coordenador corrigiu-a
em `3323a4c` (Sonda verde). Nesta ordem tirou-se também o nome da máquina deste ficheiro, em linha com `3323a4c`.
