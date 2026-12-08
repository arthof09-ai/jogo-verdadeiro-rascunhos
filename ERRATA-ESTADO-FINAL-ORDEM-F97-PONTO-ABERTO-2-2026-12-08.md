# Errata datada (08/12/2026) ao `ESTADO-FINAL-ORDEM-F97-REDE-REDACCAO.md`: o ponto aberto 2 está encerrado

**Data:** 2026-12-08. **Autoridade:** a sentença da conferência da Volta de Código 1 (conferência 830, 2026-12-08),
follow-up 4. Registada na Volta de Código 3, item 3. O documento original não foi editado; esta nota fica ao lado dele.

## O ponto aberto 2 da F97

O §8 do ESTADO-FINAL da F97 deixou por decidir o alvo da reprodução da F51 (`reproduzir-redaccao-f25.sh`). Depois da
regeneração do registo da COBERTURA-CORRECOES-6, o guião dava 10/11 contra a ponta. As duas saídas possíveis eram:

- **(a)** o guião passa a comparar com `081304e:<registo>`, o registo limpo que a F25 cometeu. Fica assim comparado o
  par exacto da redacção da F25: o pai de `081304e` (antes) contra `081304e` (limpo);
- **(b)** o registo da COBERTURA-CORRECOES-6 passa a ter a excepção escrita.

## A decisão

A F122 (`f4ed3f0`) aplicou a opção **(a)**. O `reproducao-f25.log` regenerado dá 11 de 11 iguais byte a byte. A
conferência da Volta de Código 1 (830, 2026-12-08) **ratificou a opção (a)**. Com isso, **o ponto aberto 2 do
ESTADO-FINAL da F97 está encerrado** por decisão dessa conferência. A opção (b) não se aplica.

O guião congelado na história deixou um efeito: já nada vigiava os registos como estão na ponta (follow-up 1 da
mesma sentença). Isso trata-se à parte, no `provas/ordem-f51-mutacao/vigiar-registos-ponta.sh` (Volta de Código 3,
item 1), e não reabre este ponto.

Os pontos abertos 1, 3, 4 e 5 da F97 não são tocados por esta errata.
