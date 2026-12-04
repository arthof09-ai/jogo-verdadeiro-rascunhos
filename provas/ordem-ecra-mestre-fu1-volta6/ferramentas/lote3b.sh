#!/bin/bash
S=/c/Users/txcga/fable-mapa/_scripts-fu1v6; G=/c/Users/txcga/godot-472/Godot_v4.7.2-stable_win64.exe
espera() { while :; do l=$(powershell -NoProfile -ExecutionPolicy Bypass -File "C:\Users\txcga\fable-mapa\_scripts-fu1v6\orcamento.ps1"); echo "$l" >> $S/orcamento.log; [[ $l == *" DENTRO "* ]] && break; sleep 60; done; }
until grep -q FIM-LOTE2 $S/lote2b.log 2>/dev/null; do sleep 30; done
espera; cd /c/Users/txcga/fable-mapa/repo && GODOT=$G SAIDA=$S/suites bash provas/ordem-ecra-mestre-fu1-volta6/ferramentas/suites.sh
espera; for d in final-gpu-1 final-gpu-2 final-gpu-3 final-gpu-4 final-swiftshader-1 final-swiftshader-2 mutado-l1-gpu; do "$G" --headless -s $S/png-para-jpg.gd -- "C:/Users/txcga/fable-mapa/_scripts-fu1v6/prova-web-$d" > /dev/null 2>&1; echo "jpg $d $(ls $S/prova-web-$d/*.jpg | wc -l)"; done
echo FIM-LOTE3
