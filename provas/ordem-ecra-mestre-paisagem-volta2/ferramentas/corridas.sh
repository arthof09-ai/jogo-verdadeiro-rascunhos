#!/bin/bash
# PAISAGEM VOLTA 2, item 4 (30/11/2026): N corridas completas do teste do ecrã do Mestre no código final, sem mutação.
# Cada log começa com o `git rev-parse HEAD` e a confirmação de que os ficheiros do ecrã do Mestre são os do commit.
# Por corrida: o total, o exit e o `fora` das medidas «abas escondidas, fixa nas figuras, zoom 3,0» (o intermitente da
# FU-1 volta 2), em retrato e em paisagem.
# uso: GODOT=<godot 4.7.2> SAIDA=<pasta> corridas.sh [n]
cd "$(git rev-parse --show-toplevel)/rascunhos/cliente"
G="${GODOT:?defina GODOT com o executável do Godot 4.7.2}"
O="${SAIDA:?defina SAIDA}"; mkdir -p "$O"
n=${1:-12}
for i in $(seq 1 $n); do
  L="$O/corrida-$i.log"
  git diff --quiet HEAD -- cenas/mestre testes/ecra_mestre_retrato.gd || { echo "corrida $i: há mudanças por commitar no ecrã do Mestre"; exit 4; }
  { echo "# git rev-parse HEAD: $(git rev-parse HEAD)"; echo "# ficheiros do ecrã do Mestre iguais ao commit: sim"; echo "# corrida $i de $n, $(date -u +%Y-%m-%dT%H:%M:%SZ)"; } > "$L"
  "$G" --headless --path . -s res://testes/ecra_mestre_retrato.gd >> "$L" 2>&1
  e=$?
  z=$(grep -a "  MEDIDA .*abas escondidas, fixa nas figuras, zoom 3,0: texto" "$L" | grep -aoE "^  MEDIDA [^:]*|fora [0-9.]+" | paste -d' ' - - | sed -E 's/^  MEDIDA //' | tr '\n' ';')
  echo "corrida $i exit=$e :: $(grep -a 'verificações passaram' "$L") :: zoom 3 abas escondidas: $z falhas de fora: $(grep -a 'FALHA' "$L" | grep -ac 'passa da borda')"
done
