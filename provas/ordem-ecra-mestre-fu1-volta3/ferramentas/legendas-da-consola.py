# FU-1 volta 2 (retoma): as legendas do vídeo a partir da consola do roteiro (as linhas «mestre: ecra retrato»), com o
# DENOMINADOR = total de nomes da cena (nomes_vistos=v/t, colados, ocultos com o indicador, fora da câmara).
#   python legendas-da-consola.py <roteiro.json> <saida.srt>
# O tempo de cada legenda = o da linha na consola menos `video.inicio_s` (o 1.º fotograma do screencast).
import json
import re
import sys

d = json.load(open(sys.argv[1], encoding='utf-8'))
ini = d['video']['inicio_s']
fim = d['video']['segundos']
linhas = [c for c in d['consola'] if c['texto'].startswith('mestre: ecra retrato ')]


def g(k, t):
    m = re.search(k + r'=(\S+)', t)
    return m.group(1) if m else '?'


def hms(s):
    s = max(0.0, s)
    ms = int(round(s * 1000))
    return '%02d:%02d:%02d,%03d' % (ms // 3600000, ms // 60000 % 60, ms // 1000 % 60, ms % 1000)


out = []
for i, c in enumerate(linhas):
    t0 = c['s'] - ini
    t1 = (linhas[i + 1]['s'] - ini) if i + 1 < len(linhas) else fim
    t = c['texto']
    out.append('%d\n%s --> %s\nnomes à vista %s · colados %s\nocultos %s + fora da câmara %s · indicador %s · fora_css %s\n' % (
        i + 1, hms(t0), hms(t1), g('nomes_vistos', t), g('nomes_colados', t), g('nomes_escondidos', t),
        g('nomes_fora', t), g('aviso_nomes', t), g('fora_css', t)))
open(sys.argv[2], 'w', encoding='utf-8').write('\n'.join(out))
print(len(out), 'legendas')
