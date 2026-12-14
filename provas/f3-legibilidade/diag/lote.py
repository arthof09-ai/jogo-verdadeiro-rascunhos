# Diagnóstico: o pipeline do RapidOCR passo a passo (det -> recortes -> rec em lote), para ver o lote da caixa do dano.
import sys, numpy as np, cv2
from rapidocr_onnxruntime import RapidOCR
eng = RapidOCR()
for f in sys.argv[1:]:
    img = eng.load_img(f); img, _, _ = eng.preprocess(img)
    img, _ = eng.maybe_add_letterbox(img, {})
    boxes, _ = eng.auto_text_det(img)
    crops = eng.get_crop_img_list(img, boxes)
    rec, _ = eng.text_rec(crops)
    ratios = [c.shape[1] / c.shape[0] for c in crops]
    order = np.argsort(ratios)
    print(f.split('/')[-2:], 'n=%d' % len(crops))
    for k, i in enumerate(order[:12]):
        print('   lote%d r=%.2f %r' % (k // 6, ratios[i], rec[i]))
    # o dano sozinho
    for i, b in enumerate(boxes):
        if 320 < b[0][1] < 380 and 950 < b[0][0] < 1100:
            print('   sozinho:', eng.text_rec([crops[i]])[0])
