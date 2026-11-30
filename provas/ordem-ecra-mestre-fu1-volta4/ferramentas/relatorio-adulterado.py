# FU-1 VOLTA 4: provas de que o passo do CI morde (follow-ups 1 e 3) — adultera UM campo de um relatório
# verdadeiro da prova web e grava a cópia. O passo do CI corrido sobre a cópia tem de dar exit=1.
# uso: python -I relatorio-adulterado.py <prova-web.json> <saída.json> <caso>
#   assente-nao      : a medida da «aba Mesa» (retrato) passa a «assente=nao» (uma medida a meio do reenquadramento)
#   descolado-fora   : a «aba Agir» (retrato) com 1 nome descolado (fora da cedência): colados 2/3, 1 desvio
#   descolado-cedencia: o «retrato: cartão de desgraça» (na cedência) com mais 1 descolado e o desvio medido — passa
#   sem-desvio       : o «retrato: cartão de desgraça» com 1 descolado a mais nos colados mas sem o desvio (contas abertas)
import json
import sys

ent, sai, caso = sys.argv[1:4]
r = json.load(open(ent, encoding='utf-8'))
m = r['resultados']['mestre']


def estado(lista, onde):
    for e in lista:
        if e['onde'] == onde:
            return e
    raise SystemExit('sem o estado ' + onde)


if caso == 'assente-nao':
    estado(m['estados'], 'aba Mesa')['assente'] = 'nao'
elif caso == 'descolado-fora':
    e = estado(m['estados'], 'aba Agir')
    e['colados'][0] -= 1
    e['descolados'] = [{'nome': 'Arqueira de Bancada', 'dx': 6.0, 'dy': 0.0}]
elif caso == 'descolado-cedencia':
    e = estado(m['cartoes']['estados'], 'retrato: cartão de desgraça')
    e['colados'][0] -= 1
    e['descolados'] = e['descolados'] + [{'nome': 'Espadachim de Bancada', 'dx': 0.0, 'dy': 12.0}]
elif caso == 'sem-desvio':
    e = estado(m['cartoes']['estados'], 'retrato: cartão de desgraça')
    e['colados'][0] -= 1
else:
    raise SystemExit('caso desconhecido: ' + caso)
json.dump(r, open(sai, 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
print('adulterado:', caso)
