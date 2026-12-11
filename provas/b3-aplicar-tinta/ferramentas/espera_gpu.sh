#!/bin/sh
# espera: sem sessões NVENC, sem javaw, GPU < 15 %, 3 leituras seguidas (1 min)
ok=0
while true; do
  s=$(nvidia-smi --query-gpu=encoder.stats.sessionCount,utilization.gpu --format=csv,noheader,nounits | tr -d ' ')
  ses=${s%,*}; u=${s#*,}
  j=$(tasklist | grep -ci javaw)
  echo "$(date +%H:%M:%S) enc=$ses gpu=$u javaw=$j"
  if [ "$ses" = "0" ] && [ "$j" = "0" ] && [ "$u" -lt 15 ]; then ok=$((ok+1)); else ok=0; fi
  [ $ok -ge 3 ] && { echo LIVRE; exit 0; }
  sleep 20
done
