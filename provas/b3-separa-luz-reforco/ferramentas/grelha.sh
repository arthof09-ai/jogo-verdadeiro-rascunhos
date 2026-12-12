#!/bin/sh
R=<SEDE>
G=""; for a in 37.5 38.0 38.5 39.0 39.5 40.0 40.5 41.0 41.5 42.0 42.5; do G="$G,$a/0/0/0.25"; done; G=${G#,}
sh $R/ferr/corre.sh repo medir_b3_horas.gd grelha-1 --etiqueta=grelha-1 --luas=0,14 --horas=19.5,19.75,22,5.25 --res=1920x1080 --sem-fotos --reforcos=$G
