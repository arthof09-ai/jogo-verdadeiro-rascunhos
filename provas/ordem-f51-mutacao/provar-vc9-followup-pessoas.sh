#!/bin/bash
# VC9 follow-up (conferência 765): prova de que o redigir-nomes.mjs, com a lista NOMES_PESSOAS, acusa ≥1 redacção em
# cada um dos dois artefactos da VC9 que traziam o nome do dono da máquina («PC do … (conta 1)»).
#   bash provas/ordem-f51-mutacao/provar-vc9-followup-pessoas.sh > provas/ordem-f51-mutacao/prova-vc9-followup-pessoas.txt
# Escreve só contagens, n.ºs de linha, rc e as linhas JÁ redigidas (o nome nunca sai). Sai com 0 se os dois acusam ≥1.
cd "$(dirname "$0")/../.." || exit 9
F=provas/ordem-caixa-relato/ferramentas/redigir-nomes.mjs
echo "VC9 follow-up (conferência 765) — «nome de pessoa» na lista NOMES_PESSOAS do redigir-nomes.mjs"
echo "base: $(git rev-parse --short HEAD) (antes do commit desta prova); node: $(node --version)"
echo "auto-teste: $(node "$F" --auto-teste | tail -1) (rc=${PIPESTATUS[0]})"
ok=0
for a in provas/ordem-f51-mutacao/vc9-canario/corrida.txt provas/ordem-f51-mutacao/vigia-ponta-negativa-vc3.rc.txt; do
  node "$F" "$a" --saida=/tmp/redigido-$$.txt 2> /tmp/redigir-$$.txt; rc=$?
  # as substituições «pessoa n.º N» que a ferramenta fez (o resumo da ferramenta não muda de formato)
  n=$(( $(grep -o 'pessoa n\.º [0-9]*' /tmp/redigido-$$.txt | wc -l) - $(grep -o 'pessoa n\.º [0-9]*' "$a" | wc -l) ))
  echo
  echo "== $a (rc=$rc)"
  sed 's#^redigir-nomes: ##' /tmp/redigir-$$.txt
  echo "linhas redigidas (já com a redacção):"
  diff "$a" /tmp/redigido-$$.txt | grep '^>' | sed 's/^> /  /'
  [ "$rc" = 0 ] && [ "${n:-0}" -ge 1 ] && { ok=$((ok + 1)); echo "aceitação: ≥1 redacção — SIM ($n substituição(ões) «pessoa n.º N»)"; } || echo "aceitação: ≥1 redacção — NÃO"
done
rm -f /tmp/redigir-$$.txt /tmp/redigido-$$.txt
echo
echo "ficheiros com ≥1 redacção: $ok de 2"
[ "$ok" = 2 ]
