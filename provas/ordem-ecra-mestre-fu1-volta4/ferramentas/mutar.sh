#!/bin/bash
# FU-1 VOLTA 3 (reusado na PAISAGEM VOLTA 2 e na FU-1 VOLTA 4): uma mutação de cada vez.
# uso: GODOT=<godot 4.7.2> [SAIDA=<pasta>] mutar.sh <nome> <ficheiro em rascunhos/cliente> <texto velho> <texto novo> <teste> [n]
# No texto velho/novo, «\n» e «\t» são a mudança de linha (a do ficheiro: CRLF ou LF) e o tab.
# Aplica a troca exacta (uma só ocorrência), guarda o diff (com --label, sem caminhos do PC), corre o teste n vezes e
# repõe o ficheiro (confere byte a byte).
cd "$(git rev-parse --show-toplevel)/rascunhos/cliente"
G="${GODOT:?defina GODOT com o executável do Godot 4.7.2}"
O="${SAIDA:-/tmp/paisv2}/mutacoes"; mkdir -p "$O"
nome=$1; f=$2; velho=$3; novo=$4; teste=$5; n=${6:-1}
cp "$f" /tmp/mut-bom
python - "$f" "$velho" "$novo" <<'PY'
import sys
p, a, b = sys.argv[1:4]
s = open(p, 'rb').read().decode('utf-8')
nl = '\r\n' if '\r\n' in s else '\n'
def troca(x):
    return x.replace('\\t', '\t').replace('\\n', nl)
a, b = troca(a), troca(b)
assert s.count(a) == 1, ('ocorrencias', s.count(a))
open(p, 'wb').write(s.replace(a, b).encode('utf-8'))
PY
[ $? -ne 0 ] && { echo "troca falhou"; exit 2; }
diff -u --label "a/rascunhos/cliente/$f" --label "b/rascunhos/cliente/$f" /tmp/mut-bom "$f" > "$O/$nome.diff"
for i in $(seq 1 $n); do
  "$G" --headless --path . -s res://testes/$teste.gd > "$O/$nome-$i.log" 2>&1
  echo "$nome corrida $i exit=$? :: $(grep -a 'verificações passaram' "$O/$nome-$i.log")"
  grep -a "FALHA" "$O/$nome-$i.log" | head -4 | cut -c1-260
done
cp /tmp/mut-bom "$f"
echo "reposto: $(cmp -s /tmp/mut-bom "$f" && echo sim || echo NAO)"
