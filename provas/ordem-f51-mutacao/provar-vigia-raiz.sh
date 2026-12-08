#!/bin/bash
# Volta de Código 9, item 1 (sentença da conferência da Volta 6, 875): prova, verificável e repetível, de que o padrão
# da vigia dos registos (vigiar-registos-ponta.sh) apanha também os ficheiros DIRECTOS na raiz de provas/ e de que o
# mínimo dos 11 do 081304e continua imposto.
#   bash provas/ordem-f51-mutacao/provar-vigia-raiz.sh <pasta-tmp>
# Corre à mão e, com o remendo-ci-vc9-item1.yml.patch aplicado, no CI (job vigia-registos do testes.yml). Trabalha numa worktree descartável
# (git worktree add --detach na ponta), com commits LOCAIS que nunca são empurrados; a worktree é removida no fim.
# Usa o guião da vigia DESTA cópia (copiado para a worktree) e, para contraste, o mesmo guião com o padrão antigo.
# Três casos, cada um num commit novo por cima da ponta:
#   A (positiva)       provas/teste-nomes-relato-vc9-raiz.log = um registo limpo (o de ordem-caixa-janela/cobertura):
#                      guião novo: o ficheiro da raiz entra na lista (n+1) e dá «igual»; rc=0.
#                      guião antigo: o ficheiro da raiz não entra (n); rc=0 — era o buraco.
#   B (negativa raiz)  o mesmo caminho com o registo cru de 081304e^ (o que tinha nomes antes da F25):
#                      guião novo: DIFERE nesse caminho e rc=1; guião antigo: não o vê, rc=0.
#   C (negativa mín.)  `git rm` de um dos 11 registos do 081304e: guião novo: FALTA e rc=1.
# Só se imprimem caminhos, contagens e rc, nunca o texto dos registos. Sai com 0 se os três casos deram o esperado.
cd "$(dirname "$0")/../.." || exit 9
T=${1:?pasta-tmp}
OBRA=081304e
git cat-file -e "$OBRA^{commit}" 2>/dev/null || { echo "não há o commit $OBRA da F25 neste clone (clone raso?)"; exit 9; }
RAIZ=provas/teste-nomes-relato-vc9-raiz.log
LIMPO=provas/ordem-caixa-janela/cobertura/teste-nomes-relato.log
CRU="$OBRA^:provas/ordem-caixa-janela/nomes/teste-nomes-relato.log"
MINIMO1=$(git show --name-only --format= "$OBRA" | grep . | LC_ALL=C sort | head -1)
VIGIA=provas/ordem-f51-mutacao/vigiar-registos-ponta.sh
PADRAO_ANTIGO="PADRAO='^provas/.*/[^/]*(teste-nomes-relato|mutacoes)[^/]*\\\\.log\$'"
git cat-file -e "HEAD:$RAIZ" 2>/dev/null && { echo "$RAIZ já existe na ponta — a prova precisa dele livre"; exit 9; }
base=$(git rev-parse HEAD)
rm -rf "$T"; mkdir -p "$T"
W="$T/wt"
git worktree add -q --detach "$W" "$base" || exit 9
trap 'git worktree remove --force "$W" >/dev/null 2>&1; git worktree prune' EXIT
# O guião sob prova e o mesmo com o padrão antigo, por fora do índice (a vigia lê HEAD:, não a cópia de trabalho).
cp "$VIGIA" "$W/provas/ordem-f51-mutacao/_vigia-nova.sh"
sed "s#^PADRAO=.*#$PADRAO_ANTIGO#" "$VIGIA" > "$W/provas/ordem-f51-mutacao/_vigia-antiga.sh"
grep -q "^PADRAO='^provas/(\.\*/)?" "$W/provas/ordem-f51-mutacao/_vigia-nova.sh" || { echo "o guião sob prova não tem o padrão novo"; exit 9; }
grep -q "^PADRAO='^provas/\.\*/\[" "$W/provas/ordem-f51-mutacao/_vigia-antiga.sh" || { echo "o guião de contraste não tem o padrão antigo"; exit 9; }
commit() { git -C "$W" commit -q -m "$1 (prova VC9 item 1, local, nunca empurrado)" || exit 9; }
# vigia <guião> <etiqueta>: corre, guarda a saída, devolve rc em $RC e as linhas pedidas.
vigia() {
  bash "$W/provas/ordem-f51-mutacao/$1" "$T/v-$2" > "$T/$2.out" 2>&1; RC=$?
  N=$(sed -n 's/^limpos na ponta .*: [0-9]* de \([0-9]*\)$/\1/p' "$T/$2.out")
  echo "-- $2: rc=$RC; lista: $N registos"
  grep -E "^HEAD:($RAIZ|$MINIMO1):" "$T/$2.out" | sed 's/^/   /'
  tail -1 "$T/$2.out" | sed 's/^/   /'
}
ok=sim
echo "Volta de Código 9, item 1 — prova do padrão da vigia na raiz de provas/, $(date -u +%Y-%m-%dT%H:%M:%SZ)"
echo "ponta sob prova: $base ($(git branch --show-current 2>/dev/null || true))"
echo "padrão novo:   $(sed -n 's/^PADRAO=//p' "$VIGIA")"
echo "padrão antigo: $(sed -n 's/^PADRAO=//p' "$W/provas/ordem-f51-mutacao/_vigia-antiga.sh")"
echo
echo "== 0. a ponta tal como está"
vigia _vigia-nova.sh 0-nova; n0=$N; [ "$RC" = 0 ] || ok=nao
echo
echo "== A. positiva: $RAIZ = cópia limpa de $LIMPO"
git -C "$W" show "HEAD:$LIMPO" > "$W/$RAIZ"; git -C "$W" add -- "$RAIZ"; commit "A: registo limpo na raiz de provas/"
vigia _vigia-nova.sh A-nova
{ [ "$RC" = 0 ] && [ "$N" = $((n0 + 1)) ] && grep -q "^HEAD:$RAIZ: igual byte a byte" "$T/A-nova.out"; } || ok=nao
vigia _vigia-antiga.sh A-antiga
{ [ "$RC" = 0 ] && [ "$N" = "$n0" ] && ! grep -q "^HEAD:$RAIZ:" "$T/A-antiga.out"; } || ok=nao
echo
echo "== B. negativa (raiz): $RAIZ = registo cru de $CRU"
git -C "$W" show "$CRU" > "$W/$RAIZ"; git -C "$W" add -- "$RAIZ"; commit "B: registo cru na raiz de provas/"
vigia _vigia-nova.sh B-nova
{ [ "$RC" = 1 ] && [ "$N" = $((n0 + 1)) ] && grep -q "^HEAD:$RAIZ: DIFERE" "$T/B-nova.out"; } || ok=nao
vigia _vigia-antiga.sh B-antiga
{ [ "$RC" = 0 ] && ! grep -q "^HEAD:$RAIZ:" "$T/B-antiga.out"; } || ok=nao
echo
echo "== C. negativa (mínimo): git rm $MINIMO1 (um dos 11 do $OBRA), sem o ficheiro da raiz"
git -C "$W" rm -q -- "$RAIZ" "$MINIMO1"; commit "C: um dos 11 mínimos apagado"
vigia _vigia-nova.sh C-nova
{ [ "$RC" = 1 ] && [ "$N" = "$n0" ] && grep -q "^HEAD:$MINIMO1: FALTA na ponta" "$T/C-nova.out"; } || ok=nao
echo
echo "esperado (0: rc=0; A: nova apanha a raiz rc=0, antiga não; B: nova DIFERE rc=1, antiga cega rc=0; C: FALTA rc=1): $ok"
[ "$ok" = sim ]
