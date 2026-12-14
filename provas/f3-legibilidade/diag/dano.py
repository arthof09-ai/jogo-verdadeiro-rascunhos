# Diagnóstico: só o dano na captura inteira (mesma regra do conferir-ocr2: uma caixa == algarismos juntos).
import json, os, re, sys
from rapidocr_onnxruntime import RapidOCR
m = RapidOCR()
for pasta in sys.argv[1:]:
    esp = json.load(open(os.path.join(pasta, 'ESPERADO.json'), encoding='utf-8'))
    ok, falhas = 0, []
    for e in esp:
        r, _ = m(os.path.join(pasta, e['ficheiro']), use_cls=False)
        t = [re.sub(r'\s+', '', x[1]) for x in (r or [])]
        if ''.join(e['danos']) in t: ok += 1
        else: falhas.append(e['ficheiro'][4:6] + ''.join(e['danos']))
    print(os.path.basename(pasta), ok, '/', len(esp), falhas, flush=True)
