# AVERBAMENTO 1 à sentença da CORRECÇÃO DO ECRÃ DO MESTRE — PAISAGEM VOLTA 2

Averbado a 03/12/2026 pela conta 2, na FU-1 volta 6 do ecrã do Mestre (follow-up 8 da sentença da volta 5, que
retoma o follow-up 6 da sentença da volta 4). É uma errata formal: **a sentença não se reescreve**, fica como foi
dada (APROVADO 995/1000); este averbamento junta-lhe um facto que ela não tinha.

**O facto.** O CI verde do `d456bec` (o ESTADO-FINAL desta volta da paisagem; Aparelhos (F2), run `46399769292`,
`success`, 30/11/2026 10:24:58Z) passou **1 medida lida sem o ecrã assente**: Mestre em retrato, «abas escondidas
(câmara do jogo)», lida no tecto da espera (45 071 ms) com `assente=nao`. A guarda dessa altura ainda não exigia
`assente=sim` (passou a exigi-lo na FU-1 volta 4, follow-up 3 da sentença da volta 4, e o tecto subiu de 45 s a 120 s
no `ecb5ece`). Das 28 medidas que valiam, 27 eram de ecrã assente; o relatório não tinha falhas.

**Prova (recontada por programa, a partir do artefacto do CI):**
`provas/ordem-ecra-mestre-fu1-volta6/averbamento-d456bec/` — o `prova-web.json` do artefacto `prova-web`
(id `15370481705`) do run `46399769292` e a recontagem (`recontagem.txt`, feita com
`provas/ordem-ecra-mestre-fu1-volta6/ferramentas/recontar-assente.py`): «28 medidas que valem; lidas sem o ecrã
assente: 1 — ('retrato', 'abas escondidas (câmara do jogo)', 'nao', 45071)». O mesmo número já estava em
`provas/ordem-ecra-mestre-fu1-volta4/ci/ci-assente-tecto.txt` e no `ESTADO.md` da volta 4 (passo 4).

**O que muda na leitura da sentença:** nada no veredicto. A frase «CI verde» do `d456bec` lê-se com esta ressalva: o
verde não provava o ecrã assente nessa medida.
