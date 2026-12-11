#!/bin/sh
C=/d/RPG_Local/b3-aplicar-tinta-1/ferr/corre.sh
L=/d/RPG_Local/b3-aplicar-tinta-1/ferr/cadeia.log
echo "$(date +%H:%M:%S) 1 diferencial tinta" >> $L
sh $C repo medir_b3_sombra_diferencial.gd dif-tinta --etiqueta=b3-aplicar-tinta
echo "$(date +%H:%M:%S) 2 diferencial antes 15/22 1920" >> $L
sh $C base medir_b3_sombra_diferencial.gd dif-antes --etiqueta=b3-antes --horas=15,22 --res=1920x1080 --sem-vermelho
echo "$(date +%H:%M:%S) 3 vc5 tinta" >> $L
sh $C repo medir_b3_horas.gd vc5-tinta --etiqueta=vc5-tinta
echo "$(date +%H:%M:%S) 4 vc5 antes" >> $L
sh $C base medir_b3_horas.gd vc5-antes --etiqueta=vc5-antes
echo "$(date +%H:%M:%S) 5 vc8 tinta" >> $L
sh $C repo medir_b3_horas.gd vc8-tinta --etiqueta=vc8-tinta --luas=0,7,14,21 --horas=19.25,19.5,19.75,22,5.25,5.5,5.75 --res=1920x1080,873x393
echo "$(date +%H:%M:%S) FIM" >> $L
