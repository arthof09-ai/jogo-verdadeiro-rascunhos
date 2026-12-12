#!/bin/sh
# cadeia.sh <arvore repo|base> <pref> — diferencial completo (4 h, 2 res., com vermelho), capturas das 5,25 h, VC5, VC8 56
C=<SEDE>/ferr/corre.sh
L=<SEDE>/med/cadeia.log
A=$1; P=$2
echo "$(date +%H:%M:%S) $P 1 diferencial" >> $L
sh $C $A medir_b3_sombra_diferencial.gd dif-$P --etiqueta=dif-$P || exit 3
echo "$(date +%H:%M:%S) $P 2 capturas 5,25 h" >> $L
sh $C $A medir_b3_sombra_diferencial.gd dif525-$P --etiqueta=dif525-$P --horas=5.25 --sem-vermelho || exit 3
echo "$(date +%H:%M:%S) $P 3 vc5" >> $L
sh $C $A medir_b3_horas.gd vc5-$P --etiqueta=vc5-$P || exit 3
echo "$(date +%H:%M:%S) $P 4 vc8" >> $L
sh $C $A medir_b3_horas.gd vc8-$P --etiqueta=vc8-$P --luas=0,7,14,21 --horas=19.25,19.5,19.75,22,5.25,5.5,5.75 --res=1920x1080,873x393 || exit 3
echo "$(date +%H:%M:%S) $P FIM" >> $L
