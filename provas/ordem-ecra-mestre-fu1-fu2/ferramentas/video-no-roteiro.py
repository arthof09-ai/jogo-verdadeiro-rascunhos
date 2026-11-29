# FU-7 (28/11/2026): o campo `video` de um roteiro.json passa a vir do mp4 ENTREGUE (ffprobe), não dos quadros do
# screencast que o arnês juntou (esses ficam em `video.screencast`, para se ver a diferença).
#   python video-no-roteiro.py <roteiro.json> <ffprobe.exe> [<video.mp4>]
# Sem mp4: `video` = {"mp4": null, ...} a dizer que a corrida não gravou vídeo (o campo existe sempre).
import hashlib
import json
import os
import subprocess
import sys

roteiro, ffprobe = sys.argv[1], sys.argv[2]
mp4 = sys.argv[3] if len(sys.argv) > 3 else None
with open(roteiro, encoding='utf-8') as f:
    d = json.load(f)
antes = d.get('video')
screencast = antes.get('screencast', antes) if isinstance(antes, dict) and antes.get('fonte') == 'ffprobe' else antes
if mp4:
    saida = subprocess.run([ffprobe, '-v', 'error', '-count_frames', '-select_streams', 'v:0', '-show_entries',
                            'stream=codec_name,width,height,nb_frames,nb_read_frames:format=duration', '-of', 'json', mp4],
                           capture_output=True, text=True, check=True).stdout
    p = json.loads(saida)
    s = p['streams'][0]
    with open(mp4, 'rb') as f:
        sha = hashlib.sha256(f.read()).hexdigest()
    d['video'] = {
        'fonte': 'ffprobe',
        'mp4': os.path.basename(mp4),
        'sha256': sha,
        'codec': s.get('codec_name'),
        'largura': s.get('width'),
        'altura': s.get('height'),
        'quadros': int(s.get('nb_read_frames') or s.get('nb_frames')),
        'segundos': round(float(p['format']['duration']), 2),
        'screencast': screencast,
    }
else:
    d['video'] = {'fonte': 'nenhum', 'mp4': None, 'nota': 'esta corrida só tirou fotografias; não gravou vídeo',
                  'screencast': screencast}
with open(roteiro, 'w', encoding='utf-8', newline='\n') as f:
    json.dump(d, f, ensure_ascii=False, indent=1)
    f.write('\n')
print(roteiro, '→', json.dumps(d['video'], ensure_ascii=False))
