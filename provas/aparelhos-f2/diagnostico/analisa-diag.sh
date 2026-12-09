#!/bin/bash
# Para cada log de diagnóstico do CI: o toque no «Voltar», a pressão e o «pressed» no Godot (quadro e hora) e a latência
# do fecho; e a maior latência gesto→1.ª medida de todos os estados.
cd "$(dirname "$0")"
printf "%-12s %-9s %-9s %-9s %-9s %-8s %s\n" job toque down pressed fecho lat_s "maior latência (estado)"
for f in ci-14790*.txt ci-14793*.txt ci-14794*.txt; do
  [ -f "$f" ] || continue
  t=$(grep -m1 "\[diag\] toque em 176" $f | grep -oE "^\[ *[0-9.]+" | tr -d '[ ')
  dn=$(grep -m1 "botao_down VoltarEscolha" $f | grep -oE "^\[ *[0-9.]+|f=[0-9]+" | tr -d '[ ' | paste -sd@)
  pr=$(grep -m1 "botao_pressed VoltarEscolha" $f | grep -oE "^\[ *[0-9.]+|f=[0-9]+" | tr -d '[ ' | paste -sd@)
  la=$(grep -m1 "latência .*retrato: cartão de desgraça:" $f | grep -oE "chegou -?[0-9.]+" | cut -d' ' -f2)
  fe=$(grep -m1 "latência .*retrato: cartão de desgraça:" $f | grep -oE "^\[ *[0-9.]+" | tr -d '[ ')
  mx=$(grep "latência" $f | grep -v "pinça\|olhar" | sed -E 's/.*latência (.*): a 1.ª medida chegou (-?[0-9.]+) s.*/\2 \1/' | sort -rn | head -1)
  printf "%-12s %-9s %-9s %-9s %-9s %-8s %s\n" "${f#ci-}" "$t" "$dn" "$pr" "$fe" "$la" "$mx"
done
