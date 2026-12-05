#!/bin/bash
# uso: corrida.sh <nome> <export web> [--gpu] [--grelha]   — uma corrida da guarda, numa pasta própria (nada por cima)
CASA=$(cd "$(dirname "$0")/../../../.." && pwd)  # a pasta-mãe do clone, relativa a este script (provas/<volta>/ferramentas/)
S=$CASA/_scripts-fu1v7; N=$1; E=$2; shift 2
cd $CASA/repo/rascunhos/servidor
[ -e "$S/prova-web-$N" ] && { echo "já existe $N"; exit 2; }
echo "# $(date '+%F %T') HEAD $(git rev-parse --short HEAD) export $(sha256sum $E/index.pck | cut -c1-16) args $*" > $S/prova-web-$N.txt
node aparelhos/prova-web.mjs --estatica=$E --saida=$S/prova-web-$N "$@" >> $S/prova-web-$N.txt 2>&1; echo "exit=$?" >> $S/prova-web-$N.txt
cd $S
node -e "$(cat passo-ci-mestre.js)" prova-web-$N/prova-web.json > passo-ci-$N.txt 2>&1; echo "exit=$?" >> passo-ci-$N.txt
if [[ " $* " == *" --grelha "* ]]; then node -e "$(cat passo-ci-grelha.js)" prova-web-$N/prova-web.json > passo-ci-grelha-$N.txt 2>&1; echo "exit=$?" >> passo-ci-grelha-$N.txt; fi
python -I nomes-por-estado.py prova-web-$N/prova-web.json > prova-web-$N/nomes-por-estado.txt 2>&1
echo "$N: $(grep -E '^PROVA WEB|^exit' prova-web-$N.txt | tr '\n' ' ') | passo-ci $(tail -1 passo-ci-$N.txt)"
