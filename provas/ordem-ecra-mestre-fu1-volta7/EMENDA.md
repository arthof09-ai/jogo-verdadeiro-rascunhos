# EMENDA À ORDEM — FU-1 VOLTA 7: PRIMEIRO A LIMPEZA DOS 9 CAMINHOS (BLOQUEANTE)

Lê esta emenda ANTES de qualquer commit. Ela vem da conferência da volta 6 (NÃO APROVADO 968, sentença `~/workspace/conferencias/correccao-ecra-mestre-fu1-volta6/SENTENCA.md` — a conferência é a autoridade aqui).

## A falha que tens de corrigir primeiro

A Sonda de privacidade está **vermelha** na ponta `df052e7` (run 47332014598): **9 caminhos reais do PC** entraram nos scripts no commit de provas `f8c64fe` desta volta — o nome de utilizador real do cunhado num repositório público. As 9 linhas (localizadas pela conferência no repo em `df052e7`):

- `ferramentas/corrida.sh` — linhas 3 e 4
- `ferramentas/lote2b.sh` — linhas 3 e 4
- `ferramentas/lote3b.sh` — linhas 2, 3, 5 e 6
- `ferramentas/seis.sh` — linha 2

Os caminhos têm a forma `<casa-gitbash>/...` e `<casa-windows>\...`. (A linha de base do repo já tem 347 ocorrências antigas — essas NÃO são tuas e NÃO se tocam; só as 9 novas.)

## O trabalho (antes da porta)

1. **Limpar as 9 linhas** — trocar cada caminho absoluto do PC por um caminho relativo (ao repo ou à sede). Não inventar outra forma sem justificar no ESTADO-FINAL.
2. **Confirmar zero fugas** — procurar no repo inteiro (scripts + tudo o que esta volta tocou) por `<utilizador>`, `C:\` + `Users` e `/c/` + `Users`: o resultado tem de ser **0 ocorrências novas** face à linha de base. Escreve o número no fecho.
3. **Commit separado de limpeza** — um commit só com a limpeza dos 9 caminhos (mensagem clara: «limpeza dos 9 caminhos do PC — Sonda»), empurrado para o ramo `fable/integracao-50`.
4. **Verificar a Sonda verde na ponta nova** — esperar o CI correr e confirmar: Sonda de privacidade **verde** + **0 `failure`** nos check-runs da ponta. Se a Sonda continuar vermelha, lê o log dela e corrige o que faltar — não se avança com a porta enquanto a Sonda estiver vermelha.
5. **Só depois** fazer o trabalho da porta (a ordem principal) — e **nunca commitar scripts com caminhos do PC**: antes de cada commit, correr a procura do ponto 2.

## Entrega desta emenda

- No `ESTADO-FINAL-FU1-VOLTA7.md`: uma secção «Limpeza dos 9 caminhos» com as 9 linhas (ficheiro + linha + antes/depois), o resultado da procura (0 ocorrências novas) e o run da Sonda verde na ponta nova (número + estado).
- SHAs completos (64 hex) em todas as citações — o ESTADO-FINAL da volta 6 trazia o SHA do `index.pck` truncado (16 hex + «…»); não se repete.

Critério: a emenda fecha quando a Sonda está verde na ponta com a limpeza e 0 `failure` nos check-runs. A porta só se fecha com a guarda 6/6 como diz a ordem principal.
