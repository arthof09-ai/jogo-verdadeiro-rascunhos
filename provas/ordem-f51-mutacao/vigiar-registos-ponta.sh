#!/bin/bash
# Volta de Código 3, item 1 (follow-up 1 da sentença da conferência da Volta de Código 1, 830, 2026-12-08): vigia dos
# registos limpos da PONTA. Desde a F122 o `reproduzir-redaccao-f25.sh` compara com `081304e:<registo>` (o limpo da F25)
# e fica congelado na história: já nada olhava para os registos como estão na ponta actual. Este guião olha.
#   bash provas/ordem-f51-mutacao/vigiar-registos-ponta.sh <pasta-tmp>
# Para cada um dos 11 registos que a F25 limpou (a lista sai do commit 081304e), tira a versão da ponta (HEAD:<registo>)
# para <pasta-tmp>/ponta, redige-a com o `redigir-nomes.mjs` e compara o redigido, byte a byte, com ela própria.
# Um registo limpo é ponto fixo da redacção: 0 linhas redigidas, «igual byte a byte» e saída 0 da ferramenta (nada de
# suspeitos: nem nome inteiro, nem variante, nem corte a meio, nem nome sem a preposição). Se alguém cometer na ponta um
# registo com um nome que precise de redacção, o redigido deixa de ser igual (saída 1) ou a rede apanha-o (saída 3), e
# o guião sai com 1. Um registo que desapareça da ponta também falha. A saída só diz caminhos, contagens e
# «igual»/«DIFERE»/«FALTA», nunca o texto. Precisa do commit 081304e (clone completo, não raso).
# Volta de Código 6, item 2 (sentença 880): a lista já não é congelada. É a união de (a) os 11 registos do 081304e,
# mínimo que nunca encolhe (se um faltar na ponta, FALTA e falha), com (b) todos os ficheiros da árvore da PONTA
# que batam no padrão PADRAO (sob provas/, nome com «teste-nomes-relato» ou «mutacoes», a acabar em .log). Um registo
# novo que bata no padrão entra sozinho. O padrão não é «todos os .log»: há logs de suites e da sonda que não são
# ponto fixo da redacção por razões alheias aos nomes (rc=1 com 0 redigidas); ficam fora.
# Volta de Código 9, item 1 (sentença da conferência da Volta 6, 875): o padrão antigo `^provas/.*/[^/]*…` exigia
# pelo menos uma subpasta e não casava um ficheiro directo na raiz de provas/ (ex.: provas/teste-nomes-relato-x.log).
# O padrão novo, `^provas/(.*/)?[^/]*…`, casa a raiz e qualquer subpasta. Provas em provar-vigia-raiz.sh e prova-vc9-item1.txt.
# Sai com 0 se todos os da lista estiverem limpos na ponta.
cd "$(dirname "$0")/../.." || exit 9
T=${1:?pasta-tmp}
OBRA=081304e
git cat-file -e "$OBRA^{commit}" 2>/dev/null || { echo "não há o commit $OBRA da F25 neste clone (clone raso?)"; exit 9; }
PADRAO='^provas/(.*/)?[^/]*(teste-nomes-relato|mutacoes)[^/]*\.log$'
minimo=$(git show --name-only --format= "$OBRA")
nmin=$(printf '%s
' "$minimo" | grep -c .)
lista=$( { printf '%s
' "$minimo"; git ls-tree -r --name-only HEAD -- provas | grep -E "$PADRAO"; } | grep . | LC_ALL=C sort -u )
limpos=0; n=0
while read -r f; do
  n=$((n + 1))
  if ! git cat-file -e "HEAD:$f" 2>/dev/null; then echo "HEAD:$f: FALTA na ponta"; continue; fi
  mkdir -p "$T/ponta/$(dirname "$f")"
  git show "HEAD:$f" > "$T/ponta/$f"
  out=$(node provas/ordem-caixa-relato/ferramentas/redigir-nomes.mjs "$T/ponta/$f" --comparar="$T/ponta/$f" 2> "$T/redigir.txt"); rc=$?
  echo "$out" | sed "s#^.*/ponta/#HEAD:#"
  sed "s#^redigir-nomes: .*/ponta/#  redigido: #" "$T/redigir.txt"
  [ "$rc" = 0 ] || echo "  saída da ferramenta: $rc"
  [ "$rc" = 0 ] && grep -q ', 0 redigidas — ' "$T/redigir.txt" && limpos=$((limpos + 1))
done <<< "$lista"
echo "ponta: $(git rev-parse --short HEAD); lista: $n registos = os $nmin do commit $OBRA (o limpo da F25, mínimo) + os da ponta no padrão $PADRAO"
echo "limpos na ponta (0 redigidas, igual byte a byte, sem suspeitos): $limpos de $n"
[ "$nmin" = 11 ] && [ "$limpos" = "$n" ] && [ "$n" -ge "$nmin" ]
