#!/bin/sh
# Os 18 guiões Godot do testes.yml (job cliente), na árvore repo/. Sem os 2 passos de mutação (editam ficheiros do
# repo enquanto a VC8 corre na mesma árvore; ficam para o CI).
G=<PASTA_UTILIZADOR>/RPG_Local/ferramentas/Godot_4.7.2/Godot_v4.7.2-stable_win64_console.exe
S=${SAIDA:-<SEDE>/med/testes}; mkdir -p $S; R=$S/resumo.txt; [ -n "$ACRESCENTA" ] || : > $R
cd <SEDE>/repo/rascunhos/cliente
echo "árvore: $(git rev-parse --short HEAD) + $(git status --short | tr '\n' ' ')" >> $R
for t in ${TESTES:-abrir_scripts rodar_testes abrir_clareira medir_painel_config abrir_mestre pecas_mestre medir_mestre ecra_mestre_retrato hud_acoes caixa_jogadora camera_segue plano2_f3 feedback_golpe figuras_no_lago caixa_janela canario_privacidade e2e_mestre foto_mestre}; do
  MESTRE_COMANDOS="$(cygpath -m $S)/comandos-$t.jsonl" timeout 300 $G --headless --path . -s res://testes/$t.gd > $S/$t.log 2>&1; rc=$?
  e=$(grep -cE "SCRIPT ERROR|Parse Error|Compile Error|SHADER ERROR" $S/$t.log)
  p=$(tr -d '\r' < $S/$t.log | grep -E "verificações passaram|falha\(s\)|passaram" | tail -1)
  echo "$t rc=$rc erros=$e | $p" >> $R
done
cat $R
