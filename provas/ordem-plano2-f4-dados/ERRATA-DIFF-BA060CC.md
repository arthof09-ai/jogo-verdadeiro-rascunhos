# Errata (2026-12-08) — composição real do diff de `ba060cc` em `dados-fisicos.js`

Esta pasta não tinha LEIA-ME; a errata fica aqui, junto do ESTADO-FINAL da F4 §3.

O commit `ba060cc` (follow-ups da F4 §3) mexeu em `rascunhos/servidor/nucleo/dados-fisicos.js` com **+11 / −0
linhas**, e só isto:

1. **Item 4 da ordem dos follow-ups (semântica registada)** — 6 linhas de comentário (`// SEMÂNTICA REGISTADA …`)
   imediatamente antes do JSDoc de `conferirFacesFisicas`: recusa só quando a face está fora em TODAS as leituras
   possíveis do motor; mais permissiva do que a letra; decisão estrita = [DECISÃO DO MESTRE].
2. **Item 5 (tecto de sanidade, ponte schema↔código)** — 4 linhas de comentário sobre o tecto e
   `export const TECTO_SANIDADE_FACE = 1000000;` (1 linha), depois de `FACES_DESGRACA`.

**Zero mudança de comportamento em `dados-fisicos.js`:** nenhuma linha existente alterada ou apagada; das 11 linhas
acrescentadas, 10 são comentário e 1 é a declaração de uma constante nova que nenhuma função deste ficheiro lê.
Conferível com:

```
git diff ba060cc^ ba060cc -- rascunhos/servidor/nucleo/dados-fisicos.js | grep '^[+-]' | grep -v '^+++\|^---' | grep -v '^+//'
# → única linha: +export const TECTO_SANIDADE_FACE = 1000000;
```

(Para contexto: no mesmo commit, `sala.js` passou a importar a constante e a usá-la no lugar do literal `1000000` em
`dadosFisicosBemFormados` — mesmo valor, mesma comparação `Math.abs(x) <= …`, logo também sem mudança de
comportamento. Nenhum commit posterior a `ba060cc` mexeu em `dados-fisicos.js` até `1f0f878`.)
