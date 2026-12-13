#!/bin/sh
# ensaio.sh <nome> <ref> <cenario> — clone de ensaio (autocrlf=false, como o CI) do repo/ no <ref>, original do PC
export PYTHONIOENCODING=utf-8
# simulado no 9cbaca8, aplica o <cenario>, corre o actualizar-listas.py quando o cenário o pede e o aplicar-no-pc.ps1
# em ensaio. Escreve med/<nome>.log (tudo) e devolve o código do aplicar-no-pc.ps1.
S=$(cd "$(dirname "$0")/.." && pwd); N=$1; REF=$2; C=$3
D=$S/med/ensaio-$N; L=$S/med/$N.log; rm -rf $D; mkdir -p $D; : > $L
git -c core.autocrlf=false clone -q --no-checkout $S/repo $D/clone && git -C $D/clone config core.autocrlf false && git -C $D/clone checkout -q $REF || exit 90
mkdir -p $D/orig && git -C $D/clone archive --format=tar 9cbaca88b6e4951d41e518579afd3b32d846fee6 rascunhos | tar -xf - -C $D/orig
cd $D/clone
cm() { git -c user.name=ensaio -c user.email=ensaio@ensaio.invalid commit -qm "$1"; }
log() { echo "$*" >> $L; }
if [ -n "$LITERAL" ]; then  # variante da ordem à letra: AMR sem parar nas renomeações (só no clone de ensaio)
  sed -i 's/    if apagados or renomeados:/    if apagados:/' retoma-i0004/actualizar-listas.py
  log "### VARIANTE AMR LITERAL: neste clone o actualizar-listas.py nao para nas renomeacoes ($(grep -c '^    if apagados:' retoma-i0004/actualizar-listas.py) linha trocada)"
fi
log "### ensaio $N — cenario $C — clone no $(git rev-parse --short HEAD) (autocrlf=$(git config core.autocrlf))"
listas() {
  log "### python retoma-i0004/actualizar-listas.py"
  python retoma-i0004/actualizar-listas.py >> $L 2>&1; log "rc actualizar-listas=$?"
  git add -A retoma-i0004 MANIFESTO-SHA256.txt; git diff --cached --quiet || cm 'ensaio: listas'
  log "### o que as listas (cometidas) dizem dos ficheiros do ensaio"
  for f in $ALVOS; do
    log "depois.txt: $(grep -c "  $f\$" retoma-i0004/depois.txt) entrada(s) para $f $(grep "  $f\$" retoma-i0004/depois.txt | cut -c1-12)"
    log "antes.txt:  $(grep -c "  $f\$" retoma-i0004/antes.txt) entrada(s) para $f"
    log "MANIFESTO:  $(grep -c "  $f\$" MANIFESTO-SHA256.txt) entrada(s) para $f"
  done
}
case $C in
  limpo) ;;
  renomeia)
    DE=rascunhos/cliente/README.md; PARA=rascunhos/cliente/LEIA-ME.md; ALVOS="$DE $PARA"
    git mv $DE $PARA && printf '\nEnsaio FU-INTEGRA-FU3: renomeado de README.md e mexido.\n' >> $PARA && git add $PARA && cm 'ensaio: renomeia e mexe README.md'
    log "### git diff --name-status 9cbaca8 HEAD (o que o git ve do ficheiro do ensaio)"
    git diff --name-status 9cbaca88b6e4951d41e518579afd3b32d846fee6 HEAD -- rascunhos | grep -E "README.md|LEIA-ME.md" >> $L
    listas ;;
  renomeia-base)
    DE=rascunhos/servidor/nucleo/util.js; PARA=rascunhos/servidor/nucleo/util_renomeado.js; ALVOS="$DE $PARA"
    git mv $DE $PARA && printf '// Ensaio FU-INTEGRA-FU3: renomeado de util.js e mexido.
' >> $PARA && git add $PARA && cm 'ensaio: renomeia e mexe util.js'
    log "### git diff --name-status 9cbaca8 HEAD (o que o git ve do ficheiro do ensaio)"
    git diff --name-status 9cbaca88b6e4951d41e518579afd3b32d846fee6 HEAD -- rascunhos | grep -E "util(_renomeado)?.js" >> $L
    listas ;;
  renomeia-novo)
    DE=rascunhos/cliente/testes/estatua.gd; PARA=rascunhos/cliente/testes/estatua_renomeada.gd; ALVOS="$DE $PARA"
    git mv $DE $PARA && printf '# Ensaio FU-INTEGRA-FU3: renomeado de estatua.gd e mexido.\n' >> $PARA && git add $PARA && cm 'ensaio: renomeia e mexe estatua.gd'
    log "### git diff --name-status 9cbaca8 HEAD (o que o git ve do ficheiro do ensaio)"
    git diff --name-status 9cbaca88b6e4951d41e518579afd3b32d846fee6 HEAD -- rascunhos | grep -E "estatua(_renomeada)?.gd" >> $L
    log "### git diff --name-status HEAD~1 HEAD (entre commits do ramo)"
    git diff --name-status HEAD~1 HEAD >> $L
    listas ;;
  novo-por-listar)
    echo 'extends Node # ficheiro novo por listar (ensaio FU-INTEGRA-FU3)' > rascunhos/cliente/testes/fantasma.gd
    git add rascunhos/cliente/testes/fantasma.gd && cm 'ensaio: fantasma por listar'
    log "### rascunhos/cliente/testes/fantasma.gd criado e cometido, listas NAO actualizadas" ;;
  *) echo "cenario desconhecido: $C"; exit 91 ;;
esac
log "### powershell aplicar-no-pc.ps1 -Original <orig simulado no 9cbaca8> (ensaio)"
powershell -NoProfile -ExecutionPolicy Bypass -File retoma-i0004/aplicar-no-pc.ps1 -Original "$(cygpath -w $D/orig)" >> $L 2>&1; rc=$?
log "rc=$rc"
if [ -n "$APLICAR" ] && [ $rc = 0 ]; then
  log "### powershell aplicar-no-pc.ps1 -Original <orig> -Aplicar (copia a serio para o orig simulado)"
  powershell -NoProfile -ExecutionPolicy Bypass -File retoma-i0004/aplicar-no-pc.ps1 -Original "$(cygpath -w $D/orig)" -Aplicar >> $L 2>&1; log "rc -Aplicar=$?"
  for f in $ALVOS; do if [ -f $D/orig/$f ]; then log "no PC depois de aplicar: EXISTE $f"; else log "no PC depois de aplicar: nao existe $f"; fi; done
fi
echo "$N ($REF, $C): rc=$rc"
exit $rc
