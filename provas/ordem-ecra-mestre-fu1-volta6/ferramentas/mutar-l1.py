# Mutação l1 (FU-1 volta 5): na câmara livre (e só nela), cada nome empurrado 8 px da letra para o lado, caiba ou não.
# uso: python -I mutar-l1.py <arena_mestre.gd> aplicar|repor <copia-boa>
import sys, shutil
p, acao, bom = sys.argv[1:4]
if acao == 'repor':
    shutil.copyfile(bom, p); print('reposto'); sys.exit(0)
s = open(p, 'rb').read().decode('utf-8')
nl = '\r\n' if '\r\n' in s else '\n'
a = '\t\t\tcaixas = NomesSemSobrepor.arrumar(rotulos, cam, obstaculos_nomes, nomes_dentro)' + nl + '\treturn caixas'
b = ('\t\t\tcaixas = NomesSemSobrepor.arrumar(rotulos, cam, obstaculos_nomes, nomes_dentro)' + nl +
     '\tif camara_livre_ativa():' + nl + '\t\tfor l in rotulos:' + nl + '\t\t\t(l as Label3D).offset.x += 8.0' + nl + '\treturn caixas')
assert s.count(a) == 1, s.count(a)
shutil.copyfile(p, bom)
open(p, 'wb').write(s.replace(a, b).encode('utf-8'))
print('aplicada')
