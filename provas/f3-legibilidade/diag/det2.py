# Diagnóstico: contornos do DB perto do dano, com sside e score (porque cai a caixa?).
import sys, cv2, numpy as np
from rapidocr_onnxruntime import RapidOCR
eng = RapidOCR(); det = eng.text_det; pp = det.postprocess_op
for f in [a for a in sys.argv[1:] if a != "--load"]:
    img = eng.load_img(f) if "--load" in sys.argv else cv2.imread(f); H, W = img.shape[:2]
    x = det.get_preprocess(max(H, W))(img)
    pred = det.infer(x)[0][:, 0]
    mask = cv2.dilate((pred[0] > pp.thresh).astype(np.uint8), np.ones((2, 2)))
    h, w = mask.shape
    cs, _ = cv2.findContours(mask * 255, cv2.RETR_LIST, cv2.CHAIN_APPROX_SIMPLE)
    print(f.split('/')[-1], 'pred', pred.shape)
    for c in cs:
        X, Y, cw, ch = cv2.boundingRect(c)
        X0, Y0 = X / w * W, Y / h * H
        if 900 < X0 < 1150 and 250 < Y0 < 360:
            pts, ss = pp.get_mini_boxes(c)
            sc = pp.box_score_fast(pred[0], pts.reshape(-1, 2))
            b2, ss2 = pp.get_mini_boxes(pp.unclip(pts))
            print('  rect', (int(X0), int(Y0), int(cw / w * W), int(ch / h * H)), 'sside %.1f score %.3f ss2 %.1f' % (ss, sc, ss2))
