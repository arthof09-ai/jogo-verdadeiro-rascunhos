#!/usr/bin/env bash
# FU-1 volta 2: aplica UMA mutação (sed sobre um ficheiro do cliente), corre o teste do retrato, guarda o resumo e o
# .diff (rótulos relativos: nada de caminhos do PC) e repõe o ficheiro. Uso (na raiz do repo):
#   correr-mutacao.sh <nome> <ficheiro relativo a rascunhos/cliente> <expressão sed>
set -u
nome="$1"; fich="$2"; expr="$3"
GODOT="${GODOT:-godot}"
aqui="$(cd "$(dirname "$0")" && pwd)"
cd rascunhos/cliente
cp "$fich" "$fich.orig"
sed -i "$expr" "$fich"
diff -u --label "a/rascunhos/cliente/$fich" --label "b/rascunhos/cliente/$fich" "$fich.orig" "$fich" > "$aqui/$nome.diff"
timeout 590 "$GODOT" --headless --path . -s res://testes/ecra_mestre_retrato.gd > "$aqui/$nome.log.tmp" 2>&1
saida=$?
mv "$fich.orig" "$fich"
{ echo "mutação: $nome (exit $saida)"; grep -E "FALHA|verificações passaram" "$aqui/$nome.log.tmp"; } > "$aqui/$nome.txt"
rm -f "$aqui/$nome.log.tmp"
tail -1 "$aqui/$nome.txt"; echo "exit $saida"
