#!/bin/bash
# retoma 04/12: as 3 corridas que faltam, dentro do orçamento; se o dono abrir um jogo a meio, mata a corrida, põe-na de lado e refaz depois
S=${CASA:?a pasta-mãe do clone, na forma do Git Bash}/_scripts-fu1v6; F=${CASA:?a pasta-mãe do clone, na forma do Git Bash}/build-ecra-mestre-fu1v6-final/web; M=${CASA:?a pasta-mãe do clone, na forma do Git Bash}/build-ecra-mestre-fu1v6-mutado-l1/web
med() { powershell -NoProfile -ExecutionPolicy Bypass -File "$(cygpath -w "$CASA")\_scripts-fu1v6\orcamento.ps1" | tr -d '\r'; }
espera() { while :; do l=$(med); echo "$l" >> $S/orcamento.log; [[ $l == *" DENTRO "* ]] && break; sleep 60; done; }
mata() { powershell -NoProfile -Command "Get-CimInstance Win32_Process -Filter \"Name='node.exe'\" | ? { \$_.CommandLine -like '*prova-web.mjs*_scripts-fu1v6*' } | % { taskkill /T /F /PID \$_.ProcessId }" >> $S/orcamento.log 2>&1; }
uma() { N=$1; shift
  while :; do
    espera; echo "$(date '+%F %T') arranca $N" >> $S/orcamento.log
    $S/corrida.sh $N "$@" >> $S/lote2b.log 2>&1 & P=$!; pausou=0
    while kill -0 $P 2>/dev/null; do sleep 30; l=$(med); [[ $l == *" PAUSA "* ]] && { echo "$l — mato $N" >> $S/orcamento.log; pausou=1; mata; wait $P; break; }; done
    wait $P 2>/dev/null
    if [ $pausou = 1 ]; then t=$(date +%H%M); for f in $S/prova-web-$N $S/prova-web-$N.txt $S/passo-ci-$N.txt; do [ -e $f ] && mv $f $S/pausada-$t-$(basename $f); done; continue; fi
    break
  done; }
uma final-gpu-4 $F --gpu
uma final-gpu-2 $F --gpu
uma mutado-l1-gpu $M --gpu
echo FIM-LOTE2 >> $S/lote2b.log
