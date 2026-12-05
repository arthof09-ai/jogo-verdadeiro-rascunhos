#!/bin/bash
# FU-1 volta 7: as 6 corridas da volta 6 + o mutado-l1, no export da volta 6 (o jogo não mudou), com o orçamento antes de cada uma
CASA=$(cd "$(dirname "$0")/../../../.." && pwd)  # a pasta-mãe do clone, relativa a este script (provas/<volta>/ferramentas/)
S=$CASA/_scripts-fu1v7; F=$CASA/build-ecra-mestre-fu1v6-final/web; M=$CASA/build-ecra-mestre-fu1v6-mutado-l1/web
espera() { while :; do l=$(powershell -NoProfile -ExecutionPolicy Bypass -File "$(cygpath -w "$CASA")\_scripts-fu1v7\orcamento.ps1"); echo "$l" >> $S/orcamento.log; [[ $l == *" DENTRO "* ]] && break; sleep 60; done; }
espera; $S/corrida.sh final-gpu-1 $F --gpu --grelha
espera; $S/corrida.sh final-swiftshader-1 $F --grelha
espera; $S/corrida.sh final-swiftshader-2 $F
espera; $S/corrida.sh final-gpu-3 $F --gpu
espera; $S/corrida.sh final-gpu-4 $F --gpu
espera; $S/corrida.sh final-gpu-2 $F --gpu
espera; $S/corrida.sh mutado-l1-gpu $M --gpu
echo FIM-LOTE
