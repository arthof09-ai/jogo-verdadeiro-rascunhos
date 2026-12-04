#!/bin/bash
S=/c/Users/txcga/fable-mapa/_scripts-fu1v6; F=/c/Users/txcga/fable-mapa/build-ecra-mestre-fu1v6-final/web
$S/corrida.sh final-gpu-1 $F --gpu --grelha
$S/corrida.sh final-swiftshader-1 $F --grelha
$S/corrida.sh final-gpu-2 $F --gpu
$S/corrida.sh final-swiftshader-2 $F
$S/corrida.sh final-gpu-3 $F --gpu
$S/corrida.sh final-gpu-4 $F --gpu
echo FIM-SEIS
