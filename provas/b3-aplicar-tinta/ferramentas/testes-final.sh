#!/bin/sh
# Os passos Godot do job «cliente» do testes.yml, na árvore final (repo/). Um log por passo + resumo.
G=/c/Users/txcga/godot-472/Godot_v4.7.2-stable_win64.exe
S=/d/RPG_Local/b3-aplicar-tinta-1/med/testes-final; mkdir -p $S; R=$S/resumo.txt; : > $R
cd /d/RPG_Local/b3-aplicar-tinta-1/repo/rascunhos/cliente
echo "árvore: $(git rev-parse HEAD) + $(git status --short | tr '\n' ' ')" >> $R
echo "import: omitido (projecto já importado; a VC8 corre em paralelo no mesmo .godot)" >> $R
for t in abrir_scripts rodar_testes abrir_clareira medir_painel_config abrir_mestre pecas_mestre medir_mestre ecra_mestre_retrato; do
  MESTRE_COMANDOS=$S/comandos-$t.jsonl timeout 240 $G --headless --path . -s res://testes/$t.gd > $S/$t.log 2>&1; rc=$?
  e=$(grep -cE "SCRIPT ERROR|Parse Error|Compile Error|SHADER ERROR" $S/$t.log)
  echo "$t rc=$rc erros_script_shader=$e" >> $R
done
tr -d '\r' < $S/rodar_testes.log | grep -E "verificações passaram" >> $R
tr -d '\r' < $S/medir_mestre.log | grep -xF "ecrã do Mestre: 0 falha(s), 0 sem medida" >> $R || echo "medir_mestre: linha de 0 falhas AUSENTE" >> $R
cat $R
