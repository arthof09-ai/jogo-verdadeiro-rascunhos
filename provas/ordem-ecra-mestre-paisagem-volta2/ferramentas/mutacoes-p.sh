#!/bin/bash
# PAISAGEM VOLTA 2, item 6 (30/11/2026): as mutações p1–p8 da ORDEM PAISAGEM refeitas no código final, uma de cada vez e
# só com a linha mutada (os diffs antigos de p3, p4, p6 e p8 levavam código por commitar; o de p5 não tinha hunk), mais a
# v1 desta volta (o indicador por cima do 1×/2×/4×). Cada uma: o diff (com --label), o teste completo (com o HEAD no
# cabeçalho do log) e a reposição conferida byte a byte (mutar.sh).
# uso: GODOT=<godot 4.7.2> SAIDA=<pasta> mutacoes-p.sh
cd "$(git rev-parse --show-toplevel)"
M="$(dirname "$0")/mutar.sh"
H=$(git rev-parse HEAD)
corre() {  # nome ficheiro velho novo
  git diff --quiet HEAD -- rascunhos/cliente/cenas/mestre || { echo "$1: o ecrã do Mestre não é o do commit"; exit 4; }
  bash "$M" "$1" "$2" "$3" "$4" ecra_mestre_retrato 1
  sed -i "1i # git rev-parse HEAD: $H (+ a mutação $1, diff em $1.diff)" "$SAIDA/mutacoes/$1-1.log"
}
MG=cenas/mestre/mestre.gd
corre p1-paisagem-sem-px-css $MG '\tweb_css = dpr_web > 0.0' '\tweb_css = dpr_web > 0.0 and area.y > area.x  # MUTACAO p1'
corre p2-letra-da-paisagem $MG '\tif web_css:\n\t\t_fonte = maxi(_fonte, ceili(RETRATO_TEXTO_CSS / _px_css))' '\tif retrato_web:  # MUTACAO p2\n\t\t_fonte = maxi(_fonte, ceili(RETRATO_TEXTO_CSS / _px_css))'
corre p3-caixa-de-volta-ao-tabuleiro-em-paisagem $MG '\tif web_css:\n\t\t_posicionar_caixa_retrato(margem)' '\tif retrato_web:  # MUTACAO p3\n\t\t_posicionar_caixa_retrato(margem)'
corre p4-coluna-1-sem-rolar $MG '_col1_rola(true)' '_col1_rola(false)  # MUTACAO p4'
corre p5-faixa-sem-voltar-a-medir $MG '\t_caixa.minimum_size_changed.connect(_ao_mudar_tamanho_caixa)' '\tpass  # MUTACAO p5'
corre p6-camara-sem-afastar $MG 'const AFASTAR_MAX := 2.0' 'const AFASTAR_MAX := 1.0  # MUTACAO p6'
corre p7-velocidades-sem-procurar-sitio cenas/mestre/controlos_camara_livre.gd 'for cand in candidatos:' 'for cand in []:  # MUTACAO p7'
corre p8-toque-da-paisagem-sem-px-css $MG 'return ceilf(RETRATO_TOQUE_CSS / _px_css) if web_css else 0.0' 'return ceilf(RETRATO_TOQUE_CSS / _px_css) if retrato_web else 0.0  # MUTACAO p8'
corre v1-indicador-por-cima-do-zoom $MG '\tvar ctl := _controlos_do_tabuleiro()\n\tif _aviso_livre(pref, ctl, margem):' '\tif _livre.vel_caixa != null and _livre.vel_caixa.is_visible_in_tree():  # MUTACAO v1\n\t\treturn Rect2(_livre.vel_caixa.get_global_rect().position, tam)\n\tvar ctl := _controlos_do_tabuleiro()\n\tif _aviso_livre(pref, ctl, margem):'
git diff --quiet HEAD -- rascunhos/cliente/cenas/mestre && echo "tudo reposto: o ecrã do Mestre é o do commit $H"
