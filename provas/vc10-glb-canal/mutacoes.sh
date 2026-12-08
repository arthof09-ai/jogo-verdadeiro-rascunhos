#!/usr/bin/env bash
# VC10 item 1: as mutações que provam a rede nova do canal GLB. Corre a partir da raiz do repo:
#   bash provas/vc10-glb-canal/mutacoes.sh <pasta-de-saída>
# Cada mutação muda UM ficheiro na cópia de trabalho (cópia de segurança antes, reposta depois, com cmp), corre os testes
# do servidor que a tocam (sem --permission, como o job `protocolo`; o schema fica legível) e regista rc e as falhas.
#   base : sem mutação → tudo verde (rc=0)
#   M1   : o padrão do SCHEMA (comum.schema.json) passa a {11} → a ponte nova (glb-opaco-schema.test.mjs) fica vermelha
#   M2   : a constante JS (glb-opaco.js PADRAO_GLB_OPACO) passa a {11} → a ponte nova fica vermelha
#   M3   : sem o mínimo de comprimento no pedaço `id` (ajudantes.mjs) → o teste VC10 do falso positivo fica vermelho
#   M4a  : fuga na projecção (visualDaFigura manda `res://modelos/figuras/<id da ficha>.glb`) → a suite de privacidade
#          fica vermelha; o id já é texto proibido, por isso cai pelo canário de textos de sempre
#   M4b  : fuga na projecção do nome verdadeiro em minúsculas com «_» (`…/orc_verdadeiro_teste.glb`), que os canários de
#          texto de sempre NÃO apanham → a suite de privacidade fica vermelha PELO canário do GLB (agora dentro dela)
# Saída: <pasta>/<nome>.log (spec, caminhos do PC trocados por $REPO) e <pasta>/resumo.txt. rc do guião 0 se cada
# mutação deu o esperado e cada ficheiro foi reposto byte a byte (rascunhos/ fica no fim como estava no início).
set -u
RAIZ=$(git rev-parse --show-toplevel)
OUT=${1:?pasta de saída}
mkdir -p "$OUT" && OUT=$(cd "$OUT" && pwd)
mkdir -p "$OUT"
cd "$RAIZ/rascunhos/servidor"
TESTES="testes/glb-opaco-schema.test.mjs testes/glb-opaco.test.mjs testes/privacidade.test.mjs"
RESUMO="$OUT/resumo.txt"
: > "$RESUMO"
echo "# VC10 item 1 — mutações do canal GLB. $(date -u +%Y-%m-%dT%H:%M:%SZ), ponta $(git rev-parse --short HEAD), node $(node --version)" >> "$RESUMO"
echo "# testes: $TESTES (sem --permission)" >> "$RESUMO"
ANTES=$(git -C "$RAIZ" diff -- rascunhos 2>/dev/null | sha256sum | cut -c1-16)
echo "# rascunhos/ na cópia de trabalho: diff contra a ponta sha256 $ANTES… ($(git -C "$RAIZ" status --porcelain -- rascunhos 2>/dev/null | wc -l) ficheiros mudados — 0 = a ponta tal e qual)" >> "$RESUMO"
FALHOU=0
limpar() { sed -e "s#$(cd "$RAIZ" && pwd -W 2>/dev/null || pwd)#\$REPO#g" -e "s#$RAIZ#\$REPO#g" -e 's#file:///[A-Za-z]:/[^ ]*/rascunhos#file://$REPO/rascunhos#g' -e 's#[A-Za-z]:\[^ ]*\rascunhos#$REPO\rascunhos#g'; }
correr() { # nome ficheiro expressão-sed esperado(verde|vermelho) teste-que-tem-de-falhar
  local nome=$1 fich=$2 expr=$3 esperado=$4 alvo=$5
  local copia
  copia=$(mktemp)
  if [ -n "$fich" ]; then
    cp "$fich" "$copia"
    sed -i "$expr" "$fich"
    if cmp -s "$fich" "$copia"; then echo "$nome: a mutação não mudou nada em $fich" >> "$RESUMO"; FALHOU=1; return; fi
    echo "# $nome: $(diff --strip-trailing-cr "$copia" "$fich" | grep '^>' | cut -c1-160 | head -1)" >> "$RESUMO"
  fi
  node --test --test-isolation=none --test-timeout=30000 --test-reporter=spec $TESTES 2>&1 | limpar > "$OUT/$nome.log"
  local rc=${PIPESTATUS[0]}
  if [ -n "$fich" ]; then cp "$copia" "$fich"; cmp -s "$copia" "$fich" && rep=sim || rep=NAO; else rep=-; fi
  rm -f "$copia"
  local falhas
  falhas=$(grep -c '^✖ ' "$OUT/$nome.log" || true)
  local nomes
  nomes=$(grep '^✖ ' "$OUT/$nome.log" | sed 's/ ([0-9.]*ms)$//' | sort -u | tr '\n' ';')
  local bate=nao
  if [ "$esperado" = verde ] && [ "$rc" = 0 ]; then bate=sim; fi
  if [ "$esperado" = vermelho ] && [ "$rc" != 0 ] && grep -q "^✖ $alvo" "$OUT/$nome.log"; then bate=sim; fi
  [ "$bate" = sim ] && [ "$rep" != NAO ] || FALHOU=1
  echo "$nome | rc=$rc | linhas ✖: $falhas | esperado: $esperado ($alvo) → $bate | reposto: $rep | $nomes" >> "$RESUMO"
}
correr base "" "" verde "-"
correr M1-schema ../protocolo/v2/comum.schema.json 's#figuras/\[0-9a-f\]{12}#figuras/[0-9a-f]{11}#' vermelho "GLB opaco: o padrão do schema"
correr M2-constante-js nucleo/glb-opaco.js "s#figuras/\[0-9a-f\]{12}#figuras/[0-9a-f]{11}#" vermelho "GLB opaco: o padrão do schema"
correr M3-sem-minimo-id testes/ajudantes.mjs 's#^  if (p.length < MIN_PEDACO) return false;#  return p.length >= 1;#' vermelho "VC10 item 1: um id curto"
correr M4a-fuga-id nucleo/projecao.js 's#glb: glbOpaco(v.glb) ? v.glb : null,#glb: `res://modelos/figuras/${ficha?.id}.glb`,#' vermelho "canários: nada do Mestre chega a nenhum papel"
# M4a: o id da ficha (orc-teste) já está nos TEXTOS_SO_MESTRE; o canário de sempre cai primeiro (o do GLB nem chega a correr).
grep -q "vazamento para" "$OUT/M4a-fuga-id.log" && echo "M4a: cai pelo canário de textos de sempre («vazamento para …»), antes do do GLB: sim" >> "$RESUMO"
correr M4b-fuga-nome nucleo/projecao.js "s#glb: glbOpaco(v.glb) ? v.glb : null,#glb: \`res://modelos/figuras/\${String(ficha?.nome ?? '').toLowerCase().replace(/[^a-z]+/g, '_')}.glb\`,#" vermelho "canários: nada do Mestre chega a nenhum papel"
# M4b: o nome verdadeiro em minúsculas com «_» (orc_verdadeiro_teste) escapa aos canários de texto de sempre; a suite de
# privacidade cai PELO canário do GLB que agora está dentro dela (a mensagem dele), e não pela guarda de sempre.
if grep -q "GLB identificativo para" "$OUT/M4b-fuga-nome.log" && ! grep -q "vazamento para" "$OUT/M4b-fuga-nome.log"; then
  echo "M4b: a falha da suite de privacidade é a do canário do GLB («GLB identificativo para …») e a de sempre não dispara: sim" >> "$RESUMO"
else echo "M4b: a falha NÃO é só a do canário do GLB" >> "$RESUMO"; FALHOU=1; fi
DEPOIS=$(git -C "$RAIZ" diff -- rascunhos 2>/dev/null | sha256sum | cut -c1-16)
[ "$ANTES" = "$DEPOIS" ] && echo "rascunhos/ no fim igual ao do início (diff $DEPOIS…): sim" >> "$RESUMO" || { echo "rascunhos/ no fim DIFERENTE do início" >> "$RESUMO"; FALHOU=1; }
echo "rc do guião: $FALHOU" >> "$RESUMO"
cat "$RESUMO"
exit $FALHOU
