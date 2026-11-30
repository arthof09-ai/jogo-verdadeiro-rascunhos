#!/bin/bash
# FU-1 VOLTA 3, Parte A, item 3: N rondas. Cada ronda = o teste do ecrã do Mestre completo (ecra_mestre_retrato.gd) sem
# mutação + o mesmo teste com a mutação m8 da volta 2 (os botões das listas a parar o dedo: muda só um `mouse_filter`).
# Aceite: sem mutação, todas as verificações; com a m8, só chumba o R1 (os botões) — nenhum `fora`, nenhum nome.
# uso: GODOT=<godot 4.7.2> [SAIDA=<pasta>] rondas.sh [n]
cd "$(git rev-parse --show-toplevel)/rascunhos/cliente"
G="${GODOT:?defina GODOT com o executável do Godot 4.7.2}"
O="${SAIDA:-/tmp/fu1v3}/rondas"; mkdir -p "$O"
F=cenas/mestre/mestre.gd
n=${1:-10}
BOM=$(mktemp)  # a cópia boa do mestre.gd, única deste processo
cp "$F" "$BOM"
trap 'cp "$BOM" "$F"; rm -f "$BOM"' EXIT  # parado a meio, o ficheiro volta ao que era
for i in $(seq 1 $n); do
  # a ronda limpa corre com o mestre.gd do commit (nada mutado por baixo)
  git diff --quiet HEAD -- "$F" || { echo "ronda $i: o mestre.gd não é o do commit"; exit 4; }
  "$G" --headless --path . -s res://testes/ecra_mestre_retrato.gd > "$O/ronda-$i-limpo.log" 2>&1
  e1=$?
  cp "$F" "$BOM"
  python - "$F" <<'PY'
import sys
p = sys.argv[1]
s = open(p, 'rb').read().decode('utf-8')
a = '\t\tb.mouse_filter = Control.MOUSE_FILTER_PASS'
assert s.count(a) == 1, s.count(a)
open(p, 'wb').write(s.replace(a, '\t\tpass').encode('utf-8'))
PY
  [ $i -eq 1 ] && diff -u --label "a/rascunhos/cliente/$F" --label "b/rascunhos/cliente/$F" "$BOM" "$F" > "$O/m8-botoes-das-listas-param-o-dedo.diff"
  "$G" --headless --path . -s res://testes/ecra_mestre_retrato.gd > "$O/ronda-$i-m8.log" 2>&1
  e2=$?
  cp "$BOM" "$F"
  cmp -s "$BOM" "$F" || { echo "m8 NÃO REPOSTA"; exit 3; }
  outras=$(grep -a "FALHA" "$O/ronda-$i-m8.log" | grep -av "R1: os .* botões das listas" | wc -l)
  fora=$(grep -a "FALHA" "$O/ronda-$i-limpo.log" "$O/ronda-$i-m8.log" | grep -ac "passa da borda")
  echo "ronda $i :: limpo exit=$e1 $(grep -a 'verificações passaram' "$O/ronda-$i-limpo.log") :: m8 exit=$e2 $(grep -a 'verificações passaram' "$O/ronda-$i-m8.log") (falhas além do R1: $outras; falhas de fora nas duas: $fora)"
done
