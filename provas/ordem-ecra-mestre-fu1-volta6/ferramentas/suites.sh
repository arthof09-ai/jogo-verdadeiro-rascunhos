#!/bin/bash
# PAISAGEM VOLTA 2 (item 6), reusado na FU-1 VOLTA 4 e 5: as suites no PC, cada log com o `git rev-parse HEAD` na 1.ª linha.
# uso: GODOT=<godot 4.7.2> SAIDA=<pasta> suites.sh
cd "$(git rev-parse --show-toplevel)/rascunhos/cliente"
G="${GODOT:?}"; OUT="${SAIDA:?}"; mkdir -p "$OUT"; H=$(git rev-parse HEAD)
sujo=$(git status --porcelain -- . ../servidor | grep -v '^??' | wc -l)
for t in ecra_mestre_retrato rodar_testes pecas_mestre abrir_mestre medir_mestre aparelhos_f2 hud_acoes caixa_jogadora caixa_janela camera_segue canario_privacidade abrir_scripts medir_painel_config abrir_clareira; do
  echo "# git rev-parse HEAD: $H (ficheiros seguidos mudados em rascunhos/cliente e servidor: $sujo)" > "$OUT/$t.log"
  "$G" --headless --path . -s res://testes/$t.gd >> "$OUT/$t.log" 2>&1
  e=$?; echo "exit=$e" >> "$OUT/$t.log"
  echo "$t exit=$e :: $(grep -aE 'verificações passaram|== [0-9]+ de [0-9]+ ==|falha\(s\)|scripts, ' "$OUT/$t.log" | tail -1)"
done
cd ../servidor && { echo "# git rev-parse HEAD: $H"; npm test 2>&1; echo "exit=$?"; } > "$OUT/servidor.log"; echo "servidor :: $(grep -aE '^ℹ (pass|fail) |^exit=' "$OUT/servidor.log" | tr '\n' ' ')"
