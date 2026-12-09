"""Confere o OCR contra ESPERADO.json do fotos_plano2_f3.gd (P3 §B3: 20 de 20 capturas a 500 ms, 4 fundos).
Uso (com o venv do OCR):  python -I conferir-ocr.py <pasta-das-fotos>   -> RESULTADO-OCR.json; rc 0 se 20/20.
Motor: RapidOCR (rapidocr-onnxruntime 1.4.4, modelos PP-OCR em ONNX, local, sem rede). O OCR do Windows
(ocr.ps1) foi tentado primeiro e não serve de régua: não lê nem «Orc 1» sobre a relva (registado no ESTADO).
Por foto, sobre a CAPTURA INTEIRA (1920×1080, sem recorte) e, à parte, sobre os recortes:
 (a) a fórmula: um texto lido contém a expressão «1dXX+N», CADA conjunto de faces «[f]» e «Total N»;
 (b) o dano: um texto lido é exactamente os algarismos das partes, por ordem (ex.: «59» ou «5 9»).
Sem normalização nenhuma além de tirar os espaços."""
import json, os, re, sys
from rapidocr_onnxruntime import RapidOCR

pasta = sys.argv[1]
esp = json.load(open(os.path.join(pasta, 'ESPERADO.json'), encoding='utf-8'))
motor = RapidOCR()
SEM_CLS = not ('--com-cls' in sys.argv)  # o HUD não desenha texto rodado: sem o classificador de ângulo (que virava a fórmula 180°)
USO_CLS = 'com' if not SEM_CLS else 'sem'
sem = lambda t: re.sub(r'\s+', '', t)

def ler(nome):
    r, _ = motor(os.path.join(pasta, nome), use_cls=not SEM_CLS)
    return [x[1] for x in (r or [])]

def conferir(textos, e):
    junto = [sem(t) for t in textos]
    f_ok = any(sem(e['formula']) in t and sem(e['total']) in t and all(sem('[%s]' % ','.join(map(str, c))) in t for c in e['faces']) for t in junto)
    d_ok = sem(''.join(e['danos'])) in junto
    return f_ok, d_ok

res, inteira_ok, recorte_ok = [], 0, 0
for e in esp:
    ti = ler(e['ficheiro'])
    tr = ler(e['recorte_formula']) + ler(e['recorte_dano'])
    fi, di = conferir(ti, e)
    fr, dr = conferir(tr, e)
    inteira_ok += fi and di
    recorte_ok += fr and dr
    res.append({'foto': e['ficheiro'], 'fundo': e['fundo'], 'inteira': {'formula': fi, 'dano': di, 'lido': ti},
                'recortes': {'formula': fr, 'dano': dr, 'lido': tr},
                'esperado': {'formula': e['formula'], 'faces': e['faces'], 'total': e['total'], 'danos': e['danos']}})
    print('%-5s %-5s %s | fórmula %s/%s dano %s/%s | %s' % ('ok' if fi and di else 'FALHA', 'ok' if fr and dr else 'FALHA',
          e['ficheiro'], fi, fr, di, dr, [t for t in ti if 'Total' in t or re.fullmatch(r'[\d ]+', t)]))
json.dump({'motor': 'rapidocr-onnxruntime 1.4.4', 'classificador_angulo': USO_CLS, 'total': len(esp), 'captura_inteira': inteira_ok, 'recortes': recorte_ok, 'fotos': res},
          open(os.path.join(pasta, 'RESULTADO-OCR-%s-cls.json' % USO_CLS), 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
print(f'OCR na captura inteira: {inteira_ok} de {len(esp)} · nos recortes: {recorte_ok} de {len(esp)}')
sys.exit(0 if inteira_ok == len(esp) == 20 else 1)
