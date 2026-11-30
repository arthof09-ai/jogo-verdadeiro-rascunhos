#!/bin/bash
# Corre a sonda N vezes com a cura tirada (a arena volta a arrumar os nomes ANTES da câmara).
cd "$(git rev-parse --show-toplevel)/rascunhos/cliente"
G="${GODOT:?defina GODOT com o executável do Godot 4.7.2}"
O=${SAIDA:-/tmp/fu1v3}/antes
mkdir -p $O
F=cenas/mestre/arena_mestre.gd
cp $F ${SAIDA:-/tmp/fu1v3}/arena_mestre.gd.bom
python - <<'PY'
p='cenas/mestre/arena_mestre.gd'
s=open(p,'rb').read()
a=b'\tprocess_priority = camera.process_priority + 1'
assert s.count(a)==1
s=s.replace(a,b'\tpass  # m9 (FU-1 volta 3): sem a cura da ORDEM PAISAGEM')
open(p,'wb').write(s)
PY
git diff --no-color $F > $O/m9-sem-a-cura.diff
for i in $(seq 1 ${1:-10}); do
  "$G" --headless --path . -s res://testes/sonda_intermitente_zoom3.gd > $O/corrida-$i.log 2>&1
  echo "corrida $i exit=$? :: $(grep -a 'verificações passaram' $O/corrida-$i.log) :: $(grep -a FALHA $O/corrida-$i.log | head -2 | cut -c1-200)"
done
cp ${SAIDA:-/tmp/fu1v3}/arena_mestre.gd.bom $F
git diff --stat $F
