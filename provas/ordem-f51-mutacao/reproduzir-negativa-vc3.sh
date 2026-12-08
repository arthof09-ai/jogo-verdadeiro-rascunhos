#!/bin/bash
# Volta de Código 9, item 3 (sentença da conferência da Volta 6, 875): receita para re-correr, a partir do repo, a prova
# negativa do item 1 da Volta de Código 3 cujo artefacto é vigia-ponta-negativa-vc3.log (sha256 492aecb3…2040,
# 5307 bytes, cometido na VC6 item 3 em 066d2ab).
#   bash provas/ordem-f51-mutacao/reproduzir-negativa-vc3.sh <pasta-tmp>
# O que faz (tudo numa worktree descartável em <pasta-tmp>, removida no fim; o commit é LOCAL e nunca é empurrado):
#   1. git worktree add --detach na ponta actual;
#   2. troca provas/ordem-caixa-janela/nomes/teste-nomes-relato.log pelo registo cru de 081304e^ (o que tinha os nomes
#      antes da F25) e faz commit — é a ponta local da VC3 (lá foi 3ad0569, que já não existe);
#   3. corre o guião da vigia COMO ERA NA VC3 (ca93181:provas/ordem-f51-mutacao/vigiar-registos-ponta.sh, lista dos 11
#      do 081304e) nessa ponta e guarda a saída e o rc;
#   4. compara com o artefacto: a única linha que pode mudar é «ponta: <sha>; …» (o sha do commit local). Com essa
#      linha posta como no artefacto (3ad0569) e sem CR (o artefacto é LF), o sha256
#      tem de dar o do artefacto; sem os CR, as outras linhas têm de ser iguais byte a byte.
# Os 11 registos do 081304e não mudaram na ponta desde a VC3 (git diff 132416b HEAD vazio neles); se mudarem, os
# tamanhos nas linhas «igual byte a byte (N bytes)» mudam e a receita diz DIFERE. Só se imprimem caminhos, contagens
# e rc, nunca o texto. Sai com 0 se reproduziu: rc do guião = 1 e saída igual ao artefacto (fora a linha da ponta).
cd "$(dirname "$0")/../.." || exit 9
T=${1:?pasta-tmp}
OBRA=081304e
GUIAO_VC3=ca93181:provas/ordem-f51-mutacao/vigiar-registos-ponta.sh
ARTEFACTO=provas/ordem-f51-mutacao/vigia-ponta-negativa-vc3.log
SHA_ARTEFACTO=492aecb36dc7aa9137d5f81dc185a4188964447ec074ccc2a4acdad75cfa2040
REG=provas/ordem-caixa-janela/nomes/teste-nomes-relato.log
for c in "$OBRA^{commit}" "${GUIAO_VC3%%:*}^{commit}"; do
  git cat-file -e "$c" 2>/dev/null || { echo "não há o commit ${c%^*} neste clone (clone raso?)"; exit 9; }
done
[ "$(git show "HEAD:$ARTEFACTO" | sha256sum | cut -c1-64)" = "$SHA_ARTEFACTO" ] || { echo "o artefacto na ponta não tem o sha256 $SHA_ARTEFACTO"; exit 9; }
base=$(git rev-parse HEAD)
rm -rf "$T"; mkdir -p "$T"
W="$T/wt"
git worktree add -q --detach "$W" "$base" || exit 9
trap 'git worktree remove --force "$W" >/dev/null 2>&1; git worktree prune' EXIT
git -C "$W" show "$OBRA^:$REG" > "$W/$REG"
git -C "$W" add -- "$REG"
git -C "$W" commit -q -m "VC3 negativa re-corrida (VC9 item 3): $REG = registo cru de $OBRA^ (local, nunca empurrado)" || exit 9
local_sha=$(git -C "$W" rev-parse --short HEAD)
git show "$GUIAO_VC3" > "$W/provas/ordem-f51-mutacao/_vigia-vc3.sh"
bash "$W/provas/ordem-f51-mutacao/_vigia-vc3.sh" "$T/vigia" > "$T/saida.log" 2>&1; rc=$?
git show "HEAD:$ARTEFACTO" > "$T/artefacto.log"
PONTA_RE='^ponta: [0-9a-f]{7,}; lista: os 11 registos do commit 081304e \(o limpo da F25\)$'
tr -d '\r' < "$T/saida.log" | sed -E '/^ponta: /s/^ponta: [0-9a-f]+;/ponta: 3ad0569;/' > "$T/saida-como-artefacto.log"
sha_rep=$(sha256sum < "$T/saida-como-artefacto.log" | cut -c1-64)
diferentes=$(diff <(tr -d '\r' < "$T/saida.log" | grep -v '^ponta: ') <(tr -d '\r' < "$T/artefacto.log" | grep -v '^ponta: ') | grep -c '^[<>]')
ponta_ok=nao; tr -d '\r' < "$T/saida.log" | grep -qE "$PONTA_RE" && ponta_ok=sim
echo "Volta de Código 9, item 3 — re-corrida da prova negativa da VC3 (artefacto $ARTEFACTO), $(date -u +%Y-%m-%dT%H:%M:%SZ)"
echo "ponta de partida: $base ($(git branch --show-current 2>/dev/null || true))"
echo "ponta local da prova: $local_sha (commit descartável: $REG = $OBRA^:$REG); na VC3 foi 3ad0569"
echo "guião: $GUIAO_VC3 (lista dos 11 do $OBRA)"
echo "saída do guião (só caminhos e contagens):"
grep -E "^HEAD:$REG:|^  saída da ferramenta|^ponta: |^limpos na ponta" "$T/saida.log" | tr -d '\r' | sed 's/^/   /'
echo "rc do guião: $rc (esperado 1)"
echo "linhas diferentes do artefacto, fora a da ponta (sem os CR): $diferentes (esperado 0); linha da ponta no formato da VC3: $ponta_ok"
echo "sha256 da saída com a ponta 3ad0569, sem CR: $sha_rep"
echo "sha256 do artefacto:                          $SHA_ARTEFACTO"
ok=nao
[ "$rc" = 1 ] && [ "$diferentes" = 0 ] && [ "$ponta_ok" = sim ] && [ "$sha_rep" = "$SHA_ARTEFACTO" ] && ok=sim
echo "reproduzido (rc=1, igual ao artefacto fora a ponta, sha256 igual com a ponta da VC3): $ok"
[ "$ok" = sim ]
