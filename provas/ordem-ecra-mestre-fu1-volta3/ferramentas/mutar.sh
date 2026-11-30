#!/bin/bash
# uso: mutar.sh <nome> <ficheiro> <python-replace-old> <new> <script de teste> [n]
# aplica uma troca exacta, guarda o diff (com --label), corre o teste n vezes, repõe.
cd "$(git rev-parse --show-toplevel)/rascunhos/cliente"
G="${GODOT:?defina GODOT com o executável do Godot 4.7.2}"
O=${SAIDA:-/tmp/fu1v3}/mutacoes; mkdir -p $O
nome=$1; f=$2; velho=$3; novo=$4; teste=$5; n=${6:-1}
cp "$f" /tmp/mut-bom
python - "$f" "$velho" "$novo" <<'PY'
import sys
p,a,b=sys.argv[1:4]
s=open(p,'rb').read().decode('utf-8')
a=a.replace('\t','\t'); b=b.replace('\t','\t')
assert s.count(a)==1, ('ocorrencias', s.count(a))
open(p,'wb').write(s.replace(a,b).encode('utf-8'))
PY
[ $? -ne 0 ] && { echo "troca falhou"; exit 2; }
diff -u --label "a/rascunhos/cliente/$f" --label "b/rascunhos/cliente/$f" /tmp/mut-bom "$f" > $O/$nome.diff
for i in $(seq 1 $n); do
  "$G" --headless --path . -s res://testes/$teste.gd > $O/$nome-$i.log 2>&1
  echo "$nome corrida $i exit=$? :: $(grep -a 'verificações passaram' $O/$nome-$i.log)"
  grep -a "FALHA" $O/$nome-$i.log | head -4 | cut -c1-260
done
cp /tmp/mut-bom "$f"
git diff --quiet -- "$f" 2>/dev/null; echo "reposto: $(cmp -s /tmp/mut-bom $f && echo sim)"
