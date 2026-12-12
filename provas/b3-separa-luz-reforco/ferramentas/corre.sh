#!/bin/sh
# corre.sh <arvore repo|base> <script> <saida> [args...]  — janela fora do ecrã (nada no ecrã do dono)
G=<PASTA_UTILIZADOR>/RPG_Local/ferramentas/Godot_4.7.2/Godot_v4.7.2-stable_win64_console.exe
R=<SEDE>
A=$1; SC=$2; S=$R/med/$3; shift 3; mkdir -p $S
[ -n "$SEM_ESPERA" ] && echo "verificada antes (vc8parte)" > $S/espera.log || sh $R/ferr/espera_gpu.sh > $S/espera.log || { echo "rc=GPU_OCUPADA" > $S/tempo.txt; exit 3; }
cd $R/$A/rascunhos/cliente
echo "inicio $(date +%H:%M:%S) arvore=$(git rev-parse --short HEAD) $(git status --short | tr '\n' ' ')" > $S/tempo.txt
timeout 4200 $G --windowed --position -30000,-30000 --resolution 320x180 --path . -s res://cenas/arena/ferramentas/$SC -- --pasta="$(cygpath -m $S)" "$@" > $S/corrida.log 2>&1
echo "rc=$? fim $(date +%H:%M:%S)" >> $S/tempo.txt
