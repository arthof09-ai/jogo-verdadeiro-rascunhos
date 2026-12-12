#!/bin/sh
# Convivência: a GPU (soma dos motores 3D, contadores do Windows; placa AMD, sem nvidia-smi) tem de estar
# dentro do orçamento de 90 % da casa. Acima disso, esperar em ciclos de 10 min até 2 h; persistindo, rc=3.
t0=$(date +%s)
while true; do
  u=$(powershell -NoProfile -ExecutionPolicy Bypass -File "$(cygpath -w <SEDE>/ferr/gpu.ps1)" | tr -d '\r' | tr ',' '.')
  echo "$(date +%H:%M:%S) gpu3d=$u%"
  if [ -n "$u" ] && awk "BEGIN{exit !($u < 90)}"; then echo LIVRE; exit 0; fi
  [ $(( $(date +%s) - t0 )) -ge ${ESPERA_MAX:-7200} ] && { echo "OCUPADA: parar"; exit 3; }
  sleep ${ESPERA_CICLO:-600}
done
