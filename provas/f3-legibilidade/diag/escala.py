# Diagnóstico sintético: amplia só a zona do número (x0,y0,x1,y1) por s, cola centrada, e mede o score do DB no negativo.
import sys, cv2, numpy as np
from rapidocr_onnxruntime import RapidOCR
eng = RapidOCR(); det = eng.text_det; pp = det.postprocess_op
f = sys.argv[1]; x0, y0, x1, y1 = map(int, sys.argv[2].split(','))
base = eng.load_img(f)
for s in (1.0, 1.06, 1.12, 1.2, 1.3):
    img = base.copy()
    c = base[y0:y1, x0:x1]; c2 = cv2.resize(c, None, fx=s, fy=(s if "--xy" in sys.argv else 1.0), interpolation=cv2.INTER_LINEAR)
    h, w = c2.shape[:2]; cx, cy = (x0 + x1) // 2, (y0 + y1) // 2
    img[cy - h // 2:cy - h // 2 + h, cx - w // 2:cx - w // 2 + w] = c2
    r, _ = eng(img, use_cls=False)
    print(s, [t for b, t, sc in (r or []) if 280 < b[0][1] < 380 and len(t) < 4])
