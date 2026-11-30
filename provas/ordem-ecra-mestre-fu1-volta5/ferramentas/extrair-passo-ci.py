# Extrai o node -e '…' do passo «A entrada do Mestre pelo PIN…» do f2-aparelhos.yml (o mesmo texto que o CI corre).
import sys, re
y = open(sys.argv[1], encoding='utf-8').read()
i = y.index('- name: A entrada do Mestre pelo PIN')
s = y[i:]
a = s.index("node -e '") + len("node -e '")
b = s.index("' \"$RUNNER_TEMP/prova-web/prova-web.json\"", a)
corpo = s[a:b]
open(sys.argv[2], 'w', encoding='utf-8').write(corpo)
print(len(corpo.splitlines()), 'linhas')
