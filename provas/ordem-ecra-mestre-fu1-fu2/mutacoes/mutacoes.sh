#!/bin/bash
# FU-1/FU-2 (28/11/2026): cada mutação tira uma cura na cópia de trabalho (sem commit), corre o teste do retrato e
# repõe os ficheiros. Uso: bash mutacoes.sh <godot> <pasta-de-saida>
# Cada mutação: nome e um ou mais pares «ficheiro» «expressão do sed» (caminhos relativos a rascunhos/cliente).
set -u
G="$1"; OUT="$2"; mkdir -p "$OUT"
CLI="$(cd "$(dirname "$0")/../../../rascunhos/cliente" && pwd)"
cd "$CLI"
correr() {
  local nome="$1"; shift
  local ficheiros=()
  : > "$OUT/$nome.diff"
  while [ $# -ge 2 ]; do
    local f="$1" expr="$2"; shift 2
    local copia="$OUT/$nome.$(echo "$f" | tr '/' '_').orig"
    [ -f "$copia" ] || cp "$f" "$copia"
    ficheiros+=("$f")
    sed -i "$expr" "$f"
  done
  for f in "${ficheiros[@]}"; do
    local copia="$OUT/$nome.$(echo "$f" | tr '/' '_').orig"
    diff -u --label "a/$f" --label "b/$f" "$copia" "$f" >> "$OUT/$nome.diff"
  done
  if [ ! -s "$OUT/$nome.diff" ]; then echo "$nome: a mutação não mudou nada"; fi
  timeout 300 "$G" --headless --path . -s res://testes/ecra_mestre_retrato.gd > "$OUT/$nome.log" 2>&1
  local r=$?
  for f in "${ficheiros[@]}"; do
    local copia="$OUT/$nome.$(echo "$f" | tr '/' '_').orig"
    cp "$copia" "$f" && rm -f "$copia"
  done
  echo "$nome: exit $r — $(grep -c '  FALHA' "$OUT/$nome.log") falha(s); $(grep 'verificações' "$OUT/$nome.log")"
}
M=cenas/mestre/mestre.gd
N=cenas/comum/nomes_sem_sobrepor.gd
A=cenas/mestre/aba_mesa.gd
SEM_FOLGA='s/^\tif _botao_procurar == null:$/\tif true:/'
SEM_MARGENS='/^func _margem_folha_retrato(ligar: bool) -> void:$/a\	return
/^func _margem_rolagem_retrato(ligar: bool) -> void:$/a\	return'
SO_RECTANGULOS='s/^\t\t\t\t_contar_fora(gl, vis, k, nome + " (texto)", r, rola)$/\t\t\t\tpass/'
# FU-1: o ecrã não dá as caixas aos nomes (como antes desta ordem).
correr fu1-sem-caixas $M '/^func _dar_caixas_aos_nomes() -> void:$/a\	return'
# FU-1: o desvio volta a mexer na altura do mundo (a árvore deixada pela 1.ª corrida).
correr fu1-altura-do-mundo $N 's/^\t\t\tl.position.y = float(it\["base"\])$/\t\t\tl.position.y = float(it["base"]) + (y0 - caixa.position.y) \/ float(it["px_cima"])/; s/^\t\t\tif l.pixel_size > 0.0:$/\t\t\tif false:/'
# FU-1: a cabeça da caixa sem o intervalo («turnosModo»).
correr fu1-cabeca-colada $M 's/cabeca.add_theme_constant_override("separation", maxi(4, int(round(_fonte_caixa() \* 0.6))))/cabeca.add_theme_constant_override("separation", 0)/'
# FU-2: só o «Procurar» sem folga (as margens da folha e das listas ficam).
correr fu2-procurar-sem-folga $A "$SEM_FOLGA"
# FU-2: o defeito original — o «Procurar» sem folga e a folha/listas sem as margens novas.
correr fu2-defeito-original $A "$SEM_FOLGA" $M "$SEM_MARGENS"
# FU-2: o defeito original com o `fora` só pelos rectângulos (sem os glifos): não se vê — os glifos é que o apanham.
correr fu2-defeito-original-so-rectangulos $A "$SEM_FOLGA" $M "$SEM_MARGENS
$SO_RECTANGULOS"
# FU-9: o aviso da 1.ª entrada de volta ao canto (por cima do «Entrar na câmera livre»).
correr fu9-aviso-por-cima $M 's/^	_aviso_primeira.position = Vector2(margem \* 2.0, abaixo_entrar)$/	_aviso_primeira.position = Vector2(margem * 2.0, margem * 2.0)/'
git status --short -- . | grep -v '^??' || echo "cópia de trabalho do cliente igual ao commit"
