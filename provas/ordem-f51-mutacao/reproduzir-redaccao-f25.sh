#!/bin/bash
# Ordem F51: o redigir-nomes.mjs reproduz a redacção do §2 da F25. Tira do histórico os 11 registos como estavam antes
# da limpeza (no pai do commit 081304e da F25), redige-os com a ferramenta e compara-os um a um, byte a byte, com o
# registo limpo da F25 (o do próprio commit 081304e).
#   bash provas/ordem-f51-mutacao/reproduzir-redaccao-f25.sh <pasta-tmp>
# F122 (retarget): o alvo era o registo da ponta; desde a F97 o da COBERTURA-CORRECOES-6 foi regenerado (linha 6, o
# texto novo do caso 1) e a comparação com a ponta não podia dar 11/11. O alvo passa a ser `081304e:<registo>`, o
# registo limpo que a F25 cometeu, que é o que esta prova afirma reproduzir. Os alvos tiram-se para <pasta-tmp>/limpo.
# Os registos de antes trazem os nomes verdadeiros inteiros: ficam em <pasta-tmp>, fora do repo, e a saída deste script
# só diz caminhos, contagens e «igual»/«DIFERE». Precisa do histórico (um clone completo; não corre num clone raso).
# Sai com 0 se os 11 forem iguais.
cd "$(dirname "$0")/../.." || exit 9
T=${1:?pasta-tmp}
OBRA=081304e
git cat-file -e "$OBRA^{commit}" 2>/dev/null || { echo "não há o commit $OBRA da F25 neste clone (clone raso?)"; exit 9; }
iguais=0; n=0
while read -r f; do
  n=$((n + 1))
  mkdir -p "$T/antes/$(dirname "$f")" "$T/limpo/$(dirname "$f")"
  git show "$OBRA^:$f" > "$T/antes/$f"
  git show "$OBRA:$f" > "$T/limpo/$f"
  out=$(node provas/ordem-caixa-relato/ferramentas/redigir-nomes.mjs "$T/antes/$f" --comparar="$T/limpo/$f" 2> "$T/redigir.txt") && iguais=$((iguais + 1))
  echo "$out" | sed "s#^.*/limpo/#$OBRA:#"
  sed "s#^redigir-nomes: .*/antes/#  redigido: #" "$T/redigir.txt"
done < <(git show --name-only --format= "$OBRA")
echo "base: $(git rev-parse --short HEAD); antes: $(git rev-parse --short "$OBRA^") (pai de $OBRA); alvo: $(git rev-parse --short "$OBRA") (o limpo da F25)"
echo "iguais byte a byte: $iguais de $n"
[ "$iguais" = "$n" ] && [ "$n" = 11 ]
