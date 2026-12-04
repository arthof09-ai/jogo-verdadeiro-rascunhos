# ORDEM — ECRÃ DO MESTRE, FU-1 VOLTA 7 (a porta da jogadora: trocar a espera fixa de 4 s)

Sede nova: `<casa>\fable-mapa\repo\provas\ordem-ecra-mestre-fu1-volta7\`
Base: ponta do ramo `fable/integracao-50` = `df052e7` (entrega da volta 6).
Ordem de código — trabalho leve (corridas da guarda headless); lança-se com o PC em uso leve, dentro do orçamento de 90% de GPU (a presença do Daniel não bloqueia; se um jogo abrir a meio, a corrida pára e regista — regra da casa).

## O problema (medido, não é opinião)

A porta da jogadora (a entrada dela na sala) falha em **3 de 6** corridas da guarda no PC — `final-gpu-1`, `mutado-l1-gpu`, `guarda145ed9b-mutado-l1-gpu` — e passa no CI. A causa, já identificada na sentença da volta 5 (follow-up 7) e confirmada na conferência da paisagem-volta3 (follow-up 5): é uma **espera fixa de 4 s** depois do `ROOM_SNAPSHOT` que às vezes não chega a tempo.

Não toca no ecrã do Mestre: nas 3 corridas em falha, «falhas do Mestre: []». Por isso é trabalho de robustez da guarda, não correcção do jogo — mas a guarda tem de passar 6 de 6, senão o sinal dela não vale nada.

## O trabalho

1. **Achar a espera** — lê o código da guarda/scripts (`ferramentas/corrida.sh`, `lote2b.sh`, `lote3b.sh`, `seis.sh` e o que eles chamam) e diz NO ESTADO-FINAL onde vive a espera fixa de 4 s (ficheiro + linha) e o que é o `ROOM_SNAPSHOT` que ela espera.
2. **Trocar a espera fixa por espera pela porta assente** — em vez de dormir 4 s, esperar (com tecto generoso, ex.: 30 s) até a porta estar assente, e só aí avançar. Se a espera pela porta assente não for exequível no sítio onde a espera vive, alarga o tecto e **justifica por escrito** porque é que a espera assente não dava ali.
3. **Re-correr a guarda até a porta passar em 6 de 6** — o mesmo conjunto de corridas da volta 6 (final-gpu-1, final-swiftshader-1, final-swiftshader-2, final-gpu-3, final-gpu-4, final-gpu-2 + mutado-l1-gpu). Cada corrida com o seu `prova-web.json` guardado (regra da casa). Se alguma corrida falhar por outra razão, regista a razão exacta — não se esconde falha atrás da porta.
4. **Não-regressão:** suites do ecrã 855/855 + servidor 459/0 (recontados por programa, não por leitura); grelha 132/132; CI verde nos 3 runs no código final; o comportamento do ecrã do Mestre **não muda** (a espera é da guarda, não do jogo — se alguma linha do jogo tiver de mudar, nomeia-a e justifica).

## Entrega

- `ESTADO-FINAL-FU1-VOLTA7.md` na sede: onde vivia a espera, o que mudou (antes/depois, com as linhas), a tabela das corridas (cada uma com a porta: passou/falhou e o tempo de espera medido), suites e CI.
- Commits de trabalho + papel separados; ponta empurrada no ramo `fable/integracao-50`; `git status` limpo.
- ESTADO.md actualizado a cada etapa; escrita em partes (≤ ~8.000 B) com leitura da cauda antes de declarar o fecho.

## Critério de fecho

A volta fecha quando: a espera fixa de 4 s não existe em lado nenhum do caminho da porta; a porta passa **6 de 6** nas corridas da guarda; suites e CI verdes; e o ESTADO-FINAL traz os números todos. A conferência do coordenador mede tudo outra vez por conta própria — os teus números são a afirmação, não a prova.
