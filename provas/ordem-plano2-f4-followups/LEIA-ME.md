# Provas — Plano 2, F4 §3: follow-ups da conferência (2026-12-08)

Ordem que executa os follow-ups da sentença da F4 §3 (dados físicos validados; APROVADA COM RESSALVAS, 870/1000,
ponta conferida `d2e7091`). Os logs em `logs/` têm os caminhos do PC ocultados (`<SEDE>`).

## Semântica da validação dos dados físicos (registada; NÃO mudada)

`conferirFacesFisicas` (`rascunhos/servidor/nucleo/dados-fisicos.js`) recusa uma lista de faces **só quando a face
está fora do intervalo em TODAS as leituras possíveis do motor** — 1 a 5 conjuntos de ataque, seguidos do dano ou do
d100 da desgraça + dano derivado. O servidor não sabe qual é a leitura verdadeira (é o motor que sabe).

Isto é **mais permissivo do que a letra «validada contra a expressão»**: uma face fora do dado na leitura verdadeira,
mas dentro noutra leitura possível, passa ao cartão do Mestre. Exemplo testado: num ataque `1d20`, a 2.ª face aceita
até 100 mesmo depois de um 17 (sem falha crítica), porque se pode ler como o d100 da desgraça; só 101+ é recusado.

**A decisão de tornar a validação estrita é [DECISÃO DO MESTRE].** Esta ordem não mudou a semântica: regista-a aqui
e num comentário junto a `conferirFacesFisicas`.

## Fronteiras exactas (o que os testes ENCONTRARAM)

Testes em `rascunhos/servidor/testes/dados-fisicos.test.mjs`, bloco «fronteiras» (função pura e na sala):

| Caso | Quem recusa | Registo |
|---|---|---|
| face ±1.000.000 (= `TECTO_SANIDADE_FACE`) | a forma **passa**; o **intervalo** recusa (`acao_invalida`) | **sim**: recibo RECUSADA gravado, `recusa` ao Mestre com `DADOS_FISICOS_FORA_DO_INTERVALO`, a jogadora não vê o detalhe |
| face ±1.000.001 | a **forma** recusa (`formato`, `rejeicaoNaoGravada`) | **não**: a consulta do recibo não diz RECUSADA e o Mestre não recebe `recusa` (a vez não se gasta) |
| 10 faces | a forma **passa**: numa técnica com dados que cheguem (`1d20` + `9d6`) vai ao cartão do Mestre; no chicote (`1d20`/`1d6`) o intervalo recusa com registo («faces a mais: 10») | sim (no caso recusado) |
| 11 faces | a **forma** recusa (`formato`), mesmo quando as 11 caberiam nos dados (1 + d100 + 9d6 na falha crítica) | **não** |
| `2d6` com a 2.ª face fora (7 ou 0) | o intervalo recusa (`acao_invalida`); a posição 2 é o 2.º d6 do ataque em todas as leituras | sim |
| «posição 2» num ataque `1d20` | aceita até 100 (leitura d100), com ou sem 1 natural antes; 101 recusa com registo | sim (101) |

Nota encontrada: o detalhe ao Mestre nomeia a **primeira** leitura com o desvio mais tardio — para `[17, 101]` diz
`1..6 (posição 2)` (o d6 do dano), não `1..100`. Fica como está.

## Tecto de sanidade: a ponte schema↔código

O schema do protocolo (`rascunhos/protocolo/v2/comum.schema.json`, `dadosFisicos.faces.items`, ±1.000.000) **não é
aplicado em runtime**: o servidor valida a forma à mão (`sala.js`, `dadosFisicosBemFormados`, com
`TECTO_SANIDADE_FACE`). A ponte é `rascunhos/servidor/testes/tecto-faces-schema.test.mjs`, corrido no job `protocolo` do CI (passo
«Recolher o tráfego dos testes do servidor», que corre `servidor/testes/*.test.mjs` sem `--permission` em cada push).
No job `servidor` (leitura limitada a `rascunhos/servidor/*`) salta, e falha se alguma vez saltar com
`GITHUB_JOB=protocolo`. (O `testes.yml` não foi mexido: o token do PC não tem a permissão `workflow`.) Falha se o número do schema divergir da constante do código, ou se a sala não aceitar a
forma no tecto do schema e a recusar (`formato`) um passo acima. Prova por mutação em `logs/mutacao-tecto.log`.
