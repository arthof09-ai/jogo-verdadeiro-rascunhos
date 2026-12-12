#!/bin/sh
# vc8tenta.sh <res> <lua> <horas> <id> [orçamento_s=330] — primeiro plano: repete vc8parte até a parte ficar completa
# nas duas árvores, dentro do orçamento de espera; senão sai rc=3 e volto a chamar.
R=<SEDE>; T=${5:-330}; t0=$(date +%s)
while [ $(( $(date +%s) - t0 )) -lt $T ]; do
  sh $R/ferr/vc8parte.sh $1 $2 $3 $4 > /tmp/vc8p.$$ 2>&1; rc=$?
  grep -q "GPU ocupada" /tmp/vc8p.$$ || cat /tmp/vc8p.$$
  [ $rc -eq 0 ] && exit 0
  sleep 15
done
echo "GPU ocupada todo o orçamento ($T s)"; exit 3
