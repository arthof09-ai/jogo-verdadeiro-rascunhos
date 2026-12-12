#!/bin/sh
# vc8parte.sh <res> <lua> <horas> <id> — UMA parte da VC8 no par final (repo) e na base (base/), em paralelo, e ESPERA
# pelas duas (primeiro plano; retoma de 12/12: nada de cadeias em segundo plano à espera de notificação).
# Verificação ÚNICA da GPU (<90 %) antes de lançar; uma árvore que já tenha rc=0 nesta parte não se repete;
# tentativas recusadas ficam em _gpu-ocupada-*.
R=<SEDE>
RES=$1; LUA=$2; H=$3; ID=$4; ARV=""
for a in final base; do
  D=$R/med/vc8-$a/$ID
  if grep -q '^rc=0' $D/tempo.txt 2>/dev/null; then continue; fi
  [ -d $D ] && mv $D $R/med/vc8-$a/_gpu-ocupada-$(date +%H%M%S)-$ID
  ARV="$ARV $a"
done
[ -z "$ARV" ] && { echo "parte $ID já completa"; exit 0; }
ESPERA_MAX=0 sh $R/ferr/espera_gpu.sh | tail -1 | grep -q LIVRE || { echo "GPU ocupada"; exit 3; }
echo "$(date +%H:%M:%S) vc8 parte $ID ($RES lua $LUA h $H) inicio:$ARV" >> $R/med/cadeia-retoma.log
for a in $ARV; do
  T=repo; [ $a = base ] && T=base
  SEM_ESPERA=1 sh $R/ferr/corre.sh $T medir_b3_horas.gd vc8-$a/$ID --etiqueta=vc8-$a-$ID --luas=$LUA --horas=$H --res=$RES &
done
wait
for a in final base; do
  echo "== $a $ID: $(tail -1 $R/med/vc8-$a/$ID/tempo.txt) json=$(ls $R/med/vc8-$a/$ID/*.json 2>/dev/null | wc -l)"
  grep -s '^\[b3\] {' $R/med/vc8-$a/$ID/corrida.log | python -c "
import sys,json
for l in sys.stdin:
    m=json.loads(l[5:]); print('  lua %g %5gh %s sil %5.1f%% min %.3f L* %.1f >=90 %.2f%%'%(m['lua'],m['hora'],m['res'],m['silhueta_%_ok'],m['silhueta_min'],m['fig_L_mediana'],m['fig_px_L90_%']))"
done
echo "$(date +%H:%M:%S) vc8 parte $ID fim" >> $R/med/cadeia-retoma.log
grep -q '^rc=0' $R/med/vc8-final/$ID/tempo.txt && grep -q '^rc=0' $R/med/vc8-base/$ID/tempo.txt
