#!/bin/bash
# Ordem F51 da sentença da F25 (§3): a prova da mutação do canário, com o log cometido.
#   bash provas/ordem-f51-mutacao/correr-mutacao-canario.sh <godot> <pasta-tmp> [saída]
# Põe `false and` na condição de `no_relato()` (nomes_relato.gd:59) SÓ na cópia de trabalho, corre o canário
# (teste_nomes_relato.gd, --headless, como o CI), repõe o ficheiro com `git checkout` e confere que ficou igual ao commit.
# A saída crua do canário traz os nomes verdadeiros inteiros de propósito: fica em <pasta-tmp> (fora do repo) e o que se
# comete é a saída redigida pelo redigir-nomes.mjs (a redacção do §2 da F25). Em [saída] (por omissão esta pasta):
# teste-nomes-relato.mutacao.log (o log redigido), mutacao.diff (a mutação posta) e resumo.txt.
# Sai com 0 se a mutação deu o esperado (rc=1, 23 de 26, as 3 FALHA do §3 da F25, e — desde a F68 — o mutacao.diff com
# exactamente uma linha mudada, contada desde a F91 também pelo `git diff --numstat`), 1 se não, 9 se a cópia não está limpa.
# F138 (escrita do log segura): a corrida da F125 deixou um log rasgado (NUL a meio). Desde a F138 o log cru do Godot
# escreve-se em modo append (O_APPEND: stdout e stderr nunca se sobrepõem) num ficheiro novo; o log redigido e o
# resumo.txt escrevem-se primeiro num .tmp ao lado, que só substitui o ficheiro final (mv, atómico no mesmo volume)
# depois de conferido: não vazio, sem NUL, UTF-8 válido, e com a linha final do canário («verificações passaram»).
# Se a conferência falhar, o ficheiro cometido não é tocado e o guião sai com 1. [saída] pode ser absoluta.
# VC3 item 2 (follow-up 2 da sentença da conferência da Volta de Código 1, 830, 2026-12-08), endurecimento residual:
#   (a) a conferência exige a ÚLTIMA LINHA COMPLETA: o ficheiro acaba em \n (uma linha final cortada a meio falha);
#   (b) a linha pedida fica ANCORADA à última linha: é uma ERE que a última linha (sem o \r) tem de casar por inteiro,
#       e não um texto que basta aparecer em qualquer sítio (no resumo: «esperado (…): sim|nao» até ao fim);
#   (c) provas negativas também nos caminhos do log redigido e do resumo (VC3_ESTRAGAR, abaixo; prova-vc3-item2.txt);
#   (d) o mutacao.diff também se escreve num .tmp, conferido (completo, sem NUL, UTF-8, 1.ª linha «diff --git a/<F>
#       b/<F>») e só então mv; se falhar, o ficheiro mutado é reposto antes de sair com 1.
# VC3_ESTRAGAR=diff|redigido|resumo (só para as provas negativas): corta os 3 últimos bytes desse .tmp antes da
# conferência, como faria uma escrita interrompida. Sem a variável, nada muda.
cd "$(dirname "$0")/../.." || exit 9
G=${1:?godot}; T=${2:?pasta-tmp}
case ${3:-} in /*|[A-Za-z]:*) S=$3 ;; *) S=$PWD/${3:-provas/ordem-f51-mutacao} ;; esac
F=provas/ordem-caixa-janela/ferramentas/nomes_relato.gd
CANARIO=provas/ordem-caixa-janela/ferramentas/teste_nomes_relato.gd
mkdir -p "$S" "$T"
# F138: conferir um ficheiro escrito (não vazio, sem NUL, UTF-8 válido). VC3 (a): a última linha tem de estar completa
# (o ficheiro acaba em \n). VC3 (b): com $2, a última linha (sem o \r) tem de casar a ERE $2 por inteiro (grep -x).
integro() {
  [ -s "$1" ] || { echo "F138: $1 vazio"; return 1; }
  [ "$(tail -c 1 "$1" | od -An -c | tr -d ' ')" = '\n' ] || { echo "F138: $1: a última linha não está completa (não acaba em \n)"; return 1; }
  node -e "const b=require('fs').readFileSync(process.argv[1]); if(b.includes(0)){console.log('F138: '+process.argv[1]+': NUL no byte '+b.indexOf(0));process.exit(1)} try{new TextDecoder('utf-8',{fatal:true}).decode(b)}catch(e){console.log('F138: '+process.argv[1]+': UTF-8 inválido');process.exit(1)}" "$1" || return 1
  [ -z "${2:-}" ] || tail -n 1 "$1" | tr -d '\r' | grep -qxE -- "$2" || { echo "F138: $1: a última linha não é «$2» (incompleto)"; return 1; }
}
estragar() { [ "${VC3_ESTRAGAR:-}" = "$1" ] && truncate -s -3 "$2"; return 0; }
FIM_LOG='.*: [0-9]+ de [0-9]+ verificações passaram\.'
git diff --quiet -- "$F" || { echo "$F não está igual ao commit — não corro"; exit 9; }
[ "$(sed -n 59p "$F")" = $'\t\t\tif relato[i].contains(str(k)):' ] || { echo "$F:59 não é a condição de no_relato()"; exit 9; }

sed -i '59s/\tif relato\[i\]\.contains(str(k)):/\tif false and relato[i].contains(str(k)):/' "$F"
# VC3 (d): o diff vai para um .tmp, é conferido e só então substitui o mutacao.diff (as contagens leem o conferido).
rm -f "$S/mutacao.diff.tmp"
git diff -- "$F" > "$S/mutacao.diff.tmp"
estragar diff "$S/mutacao.diff.tmp"
if integro "$S/mutacao.diff.tmp" && [ "$(head -1 "$S/mutacao.diff.tmp")" = "diff --git a/$F b/$F" ]; then mv -f "$S/mutacao.diff.tmp" "$S/mutacao.diff"
else rm -f "$S/mutacao.diff.tmp"; git checkout -- "$F"; echo "VC3: o mutacao.diff não está íntegro — $S/mutacao.diff não foi tocado; $F reposto"; exit 1; fi
# F68 (sentença da F51): o diff tem exactamente uma linha mudada — uma «-», uma «+», e a «-» é a linha 59 como estava.
# F91 (sentença da F66+F68): contam-se TODAS as linhas «-» e «+» (também as que só têm «-» ou «+», ou que começam por
# «--»/«++»), menos os cabeçalhos «--- » e «+++ »; e a contagem tem de coincidir com o `git diff --numstat`.
menos=$(( $(grep -c '^-' "$S/mutacao.diff") - $(grep -c '^--- ' "$S/mutacao.diff") ))
mais=$(( $(grep -c '^+' "$S/mutacao.diff") - $(grep -c '^+++ ' "$S/mutacao.diff") ))
numstat=$(git diff --numstat -- "$F" | cut -f1,2 | tr '\t' ' ')
umalinha=NÃO
[ "$menos" = 1 ] && [ "$mais" = 1 ] && [ "$numstat" = "1 1" ] \
  && grep -qFx -- $'-\t\t\tif relato[i].contains(str(k)):' "$S/mutacao.diff" \
  && grep -qFx -- $'+\t\t\tif false and relato[i].contains(str(k)):' "$S/mutacao.diff" && umalinha=sim
rm -f "$T/mutacao.cru.log"; : > "$T/mutacao.cru.log"
timeout 180 "$G" --headless --path rascunhos/cliente -s "$PWD/$CANARIO" >> "$T/mutacao.cru.log" 2>&1
rc=$?
git checkout -- "$F"
git diff --quiet -- "$F" && reposto="sim (git diff vazio)" || reposto="NÃO"

git diff --quiet -- "$F" || { echo "$F não ficou reposto — paro antes de escrever o log"; exit 1; }
integro "$T/mutacao.cru.log" "$FIM_LOG" || { echo "F138: o log cru não está íntegro — não escrevo o log redigido"; exit 1; }
L="$S/teste-nomes-relato.mutacao.log"
rm -f "$L.tmp"
node provas/ordem-caixa-relato/ferramentas/redigir-nomes.mjs "$T/mutacao.cru.log" --saida="$L.tmp" 2> "$T/redigir.txt"
rr=$?
estragar redigido "$L.tmp"
if [ $rr = 0 ] && integro "$L.tmp" "$FIM_LOG"; then mv -f "$L.tmp" "$L"
else rm -f "$L.tmp"; echo "F138: o log redigido não está íntegro (rr=$rr) — $L não foi tocado"; exit 1; fi
total=$(grep "verificações passaram" "$L" | tr -d '\r')
falhas=$(grep "^  FALHA" "$L" | tr -d '\r' | LC_ALL=C sort -u)  # F68: sort -u (o uniq só junta as repetidas seguidas; F92: neste log a troca é preventiva — o uniq também dá 3)
nf=$(printf '%s\n' "$falhas" | grep -c "FALHA")
erros=$(grep -c -E "SCRIPT ERROR|Parse Error|Compile Error" "$L")
esperado=nao
[ $rc = 1 ] && [ $rr = 0 ] && [ "$nf" = 3 ] && [ "$erros" = 0 ] && [[ "$total" == *": 23 de 26 verificações passaram." ]] \
  && [ "$reposto" != "NÃO" ] && [ "$umalinha" = sim ] && esperado=sim

{
  echo "Ordem F51 — mutação do canário (§3 da F25), $(date -u +%Y-%m-%dT%H:%MZ)"
  echo "base: $(git rev-parse HEAD) ($(git branch --show-current))"
  echo "godot: $(head -1 "$L" | tr -d '\r')"
  echo "mutação: $F:59 — «if relato[i].contains(str(k)):» → «if false and relato[i].contains(str(k)):» (mutacao.diff)"
  echo "corrida: $G --headless --path rascunhos/cliente -s <raiz>/$CANARIO" | sed "s#$HOME#~#"
  echo "mutacao.diff: $menos linha(s) tirada(s), $mais posta(s) (git diff --numstat: $numstat) — exactamente uma linha mudada: $umalinha"
  echo "rc=$rc"
  echo "contagem: ${total#*: }"
  echo "FALHA distintas: $nf (todas saem duas vezes no log: o teste faz print e printerr)"
  printf '%s\n' "$falhas"
  echo "SCRIPT ERROR / Parse Error / Compile Error: $erros"
  echo "reposto com git checkout: $reposto"
  echo "log: teste-nomes-relato.mutacao.log — a saída do canário redigida pelo redigir-nomes.mjs (§2 da F25); a crua ficou fora do repo"
  echo "redacção: $(sed 's#^redigir-nomes: .*mutacao\.cru\.log: ##' "$T/redigir.txt")"
  echo "sha256 do log: $(sha256sum "$L" | cut -c1-64)"
  echo "esperado (rc=1, 23 de 26, as 3 FALHA, ficheiro reposto, diff de uma linha): $esperado"
} > "$S/resumo.txt.tmp"
estragar resumo "$S/resumo.txt.tmp"
integro "$S/resumo.txt.tmp" 'esperado \(rc=1, 23 de 26, as 3 FALHA, ficheiro reposto, diff de uma linha\): (sim|nao)' \
  || { rm -f "$S/resumo.txt.tmp"; echo "VC3: o resumo não está íntegro — $S/resumo.txt não foi tocado"; exit 1; }
mv -f "$S/resumo.txt.tmp" "$S/resumo.txt"
cat "$S/resumo.txt"
[ $esperado = sim ]
