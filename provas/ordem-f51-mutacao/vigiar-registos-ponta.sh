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
# Sai com 0 se os 11 estiverem limpos na ponta.
cd "$(dirname "$0")/../.." || exit 9
T=${1:?pasta-tmp}
OBRA=081304e
git cat-file -e "$OBRA^{commit}" 2>/dev/null || { echo "não há o commit $OBRA da F25 neste clone (clone raso?)"; exit 9; }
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
done < <(git show --name-only --format= "$OBRA")
echo "ponta: $(git rev-parse --short HEAD); lista: os $n registos do commit $OBRA (o limpo da F25)"
echo "limpos na ponta (0 redigidas, igual byte a byte, sem suspeitos): $limpos de $n"
[ "$limpos" = "$n" ] && [ "$n" = 11 ]
