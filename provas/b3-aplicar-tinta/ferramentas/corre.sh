#!/bin/sh
# corre.sh <arvore repo|base> <script> <saida> [args...]
G=/c/Users/txcga/godot-472/Godot_v4.7.2-stable_win64.exe
A=$1; SC=$2; S=/d/RPG_Local/b3-aplicar-tinta-1/med/$3; shift 3; mkdir -p $S
sh /d/RPG_Local/b3-aplicar-tinta-1/ferr/espera_gpu.sh > $S/espera.log
cd /d/RPG_Local/b3-aplicar-tinta-1/$A/rascunhos/cliente
echo "inicio $(date +%H:%M:%S)" > $S/tempo.txt
timeout 4200 $G --path . -s res://cenas/arena/ferramentas/$SC -- --pasta=$S "$@" > $S/corrida.log 2>&1
echo "rc=$? fim $(date +%H:%M:%S)" >> $S/tempo.txt
