#!/usr/bin/env python3
"""Ordem B3-DIFERENCIAL — tabela de sensibilidade ao limiar ΔL* da máscara diferencial.

Lê os JSON da ferramenta medir_b3_sombra_diferencial.gd (limiar 1, 3, 6) e escreve sensibilidade.md + .json.
Só lê; não mede. Correr nesta pasta:  python3 sensibilidade.py
Critérios (rascunhos/cliente/arte/README.md §«Métricas B3»): p5 L* ≥15 de dia e ≥10 à noite; croma ≥6; matiz 230–320°.
"""
import json
import pathlib
import sys

AQUI = pathlib.Path(__file__).parent
FONTES = [(1.0, 'medicao-b3-diferencial-limiar1.json'),
          (3.0, 'medicao-b3-diferencial.json'),
          (6.0, 'medicao-b3-diferencial-limiar6.json')]


def veredicto(d, dia):
    p5 = d['p5_L_mediana'] >= (15.0 if dia else 10.0)
    cr = d['croma_mediana'] >= 6.0
    mt = 230.0 <= d['matiz_mediana'] <= 320.0
    return p5, cr, mt


def main():
    linhas, dados = [], []
    for lim, nome in FONTES:
        j = json.loads((AQUI / nome).read_text(encoding='utf-8'))
        assert j['limiar_delta_L'] == lim, (nome, j['limiar_delta_L'])
        for m in j['medidas']:
            if m['res'] != '1920x1080':
                continue
            d = m['diferencial']
            p5, cr, mt = veredicto(d, m['de_dia'])
            reg = {'limiar': lim, 'hora': m['hora'], 'res': m['res'], 'quadros': m['quadros'],
                   'px_%': d['px_%_jogo_mediana'], 'cinzenta_%': d['cinzenta_%_jogo_mediana'],
                   'p5_L': d['p5_L_mediana'], 'p5_L_pior': d['p5_L_pior'], 'limiar_p5': m['limiar_p5_L'],
                   'croma': d['croma_mediana'], 'matiz': d['matiz_mediana'],
                   'ruido_%': m['ruido']['px_instaveis_%_mediana'],
                   'cumpre_p5': p5, 'cumpre_croma': cr, 'cumpre_matiz': mt}
            dados.append(reg)
    dados.sort(key=lambda r: (r['hora'], r['limiar']))
    s = lambda b: '✔' if b else '✘'
    f = lambda x: ('%.2f' % x).rstrip('0').rstrip('.').replace('.', ',')
    linhas.append('| hora | limiar ΔL\\* | px sombra % | zona cinzenta % | p5 L\\* (pior) | limiar p5 | croma | matiz | p5 · croma · matiz |')
    linhas.append('|---|---|---|---|---|---|---|---|---|')
    for r in dados:
        linhas.append('| %s h | %s | %s | %s | %s (%s) | %s | %s | %s° | %s · %s · %s |' % (
            f(r['hora']), f(r['limiar']), f(r['px_%']), f(r['cinzenta_%']), f(r['p5_L']), f(r['p5_L_pior']),
            f(r['limiar_p5']), f(r['croma']), f(r['matiz']),
            s(r['cumpre_p5']), s(r['cumpre_croma']), s(r['cumpre_matiz'])))
    # estabilidade do veredicto por hora e métrica
    est = []
    for h in sorted({r['hora'] for r in dados}):
        rs = [r for r in dados if r['hora'] == h]
        for k in ('cumpre_p5', 'cumpre_croma', 'cumpre_matiz'):
            vs = {r[k] for r in rs}
            est.append({'hora': h, 'metrica': k[7:], 'estavel': len(vs) == 1,
                        'veredictos': {f(r['limiar']): r[k] for r in rs}})
    (AQUI / 'sensibilidade.json').write_text(json.dumps({'linhas': dados, 'estabilidade': est},
                                                       ensure_ascii=False, indent=1), encoding='utf-8')
    instaveis = [e for e in est if not e['estavel']]
    linhas.append('')
    linhas.append('Veredictos que MUDAM com o limiar: %s' % (
        ', '.join('%s h %s %s' % (f(e['hora']), e['metrica'], e['veredictos']) for e in instaveis) or 'nenhum'))
    (AQUI / 'sensibilidade.md').write_text('\n'.join(linhas) + '\n', encoding='utf-8')
    sys.stdout.reconfigure(encoding='utf-8')
    print('\n'.join(linhas))


if __name__ == '__main__':
    main()
