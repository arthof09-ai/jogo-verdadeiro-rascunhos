#!/usr/bin/env python3
"""Refaz antes.txt, depois.txt e as linhas de rascunhos/ do MANIFESTO-SHA256.txt (I0004, 08/11/2026).

Correr na raiz do repositório, DEPOIS de cometer as mudanças em rascunhos/ (lê o HEAD, não a árvore de
trabalho: um ficheiro solto, por cometer, não entra), e cometer o resultado:
    python3 retoma-i0004/actualizar-listas.py

O que faz (só isto; não confere nada nem falha por listas erradas):
- depois.txt: reescreve-o com o SHA-256 (bytes do objecto git no HEAD) de cada ficheiro de rascunhos/ que
  `git diff --diff-filter=AMR 9cbaca8 HEAD` dá como mudado, novo ou destino de uma renomeação. Os iguais ao
  9cbaca8 não entram.
- antes.txt:  reescreve-o com o SHA-256 no 9cbaca8 dos desses que já existiam lá (os que o script do PC
  substitui, com cópia de segurança).
- MANIFESTO:  as linhas rascunhos/ listadas em depois.txt ficam com o SHA de agora, no sítio onde estão; as
  linhas rascunhos/ de ficheiros que já não existem no HEAD saem. Se faltarem linhas (ficheiros novos), entram
  e TODAS as linhas de ficheiro entre o cabeçalho e os comentários do fim (também as que não são de
  rascunhos/) são reordenadas pelo caminho; o cabeçalho e os comentários do fim ficam como estão. Sem
  ficheiros novos, a ordem não muda.
- Pára (sem escrever nada) se o ramo apagar ou renomear ficheiros de rascunhos/ que existiam no 9cbaca8 (para
  o PC, renomear é apagar o nome antigo, e o script do PC não sabe apagar). A mensagem diz que ficheiros são,
  e nas renomeações dá os dois nomes.

Quem confere é o retoma-i0004/aplicar-no-pc.ps1, que o job retoma-pc do CI corre em ensaio: falha se um
ficheiro listado em depois.txt não existir ou tiver outro SHA-256, e (passo 1b) se houver em rascunhos/ um
ficheiro fora de depois.txt que não seja igual ao do 9cbaca8 — ou seja, se alguém se esquecer de correr
isto depois de criar ou mudar um ficheiro. O antes.txt é conferido contra o original do PC (no CI, um
simulado no 9cbaca8). O MANIFESTO não é conferido por ninguém aqui.
"""
import hashlib
import subprocess
import sys

BASE = '9cbaca88b6e4951d41e518579afd3b32d846fee6'


def git(*args, binario=False):
    r = subprocess.run(['git', *args], check=True, capture_output=True)
    return r.stdout if binario else r.stdout.decode('utf-8')


def sha(dados):
    return hashlib.sha256(dados).hexdigest()


def main():
    # -z: caminhos sem aspas nem escapes; nas renomeações vêm o nome antigo e o novo («R097\0antigo\0novo»).
    campos = git('diff', '--name-status', '-z', '--diff-filter=AMRD', BASE, 'HEAD', '--', 'rascunhos').split('\0')
    mudados, apagados, renomeados = [], [], []
    i = 0
    while i < len(campos) and campos[i]:
        estado = campos[i]
        if estado.startswith('R'):
            renomeados.append((campos[i + 1], campos[i + 2]))
            mudados.append(campos[i + 2])
            i += 3
        else:
            (apagados if estado == 'D' else mudados).append(campos[i + 1])
            i += 2
    if apagados or renomeados:
        motivos = []
        if apagados:
            motivos.append('apaga ficheiros de rascunhos/ (%s)' % ', '.join(apagados))
        if renomeados:
            motivos.append('renomeia ficheiros do 9cbaca8 (%s); no PC o nome antigo ficaria' % ', '.join(
                '%s -> %s' % r for r in renomeados))
        sys.exit('PARAR: o ramo %s; o script do PC não sabe apagar.' % '; '.join(motivos))
    na_base = set(git('ls-tree', '-r', '--name-only', BASE, 'rascunhos').splitlines())
    depois = {p: sha(git('show', 'HEAD:' + p, binario=True)) for p in sorted(mudados)}
    antes = {p: sha(git('show', BASE + ':' + p, binario=True)) for p in sorted(mudados) if p in na_base}

    with open('retoma-i0004/antes.txt', 'w', encoding='utf-8', newline='\n') as f:
        f.write('# SHA-256 no 9cbaca8 (antes) dos %d ficheiros que o ramo muda. Formato do MANIFESTO.\n' % len(antes))
        for p, h in antes.items():
            f.write('%s  %s\n' % (h, p))
    with open('retoma-i0004/depois.txt', 'w', encoding='utf-8', newline='\n') as f:
        f.write('# SHA-256 no ramo i0004/ci4-protocolo (depois) dos %d ficheiros mudados ou novos em rascunhos/.\n' % len(depois))
        for p, h in depois.items():
            f.write('%s  %s\n' % (h, p))

    linhas = open('MANIFESTO-SHA256.txt', encoding='utf-8').read().split('\n')
    em_head = set(git('ls-tree', '-r', '--name-only', 'HEAD', 'rascunhos').splitlines())
    vistos = set()
    saida = []
    tirados = 0
    for l in linhas:
        partes = l.split('  ', 1)
        if len(partes) == 2 and not l.startswith('#') and partes[1].startswith('rascunhos/') and partes[1] not in em_head:
            tirados += 1  # ficheiro que já não existe no ramo (ex.: criado e depois apagado pelo ramo)
            continue
        if len(partes) == 2 and not l.startswith('#') and partes[1] in depois:
            saida.append('%s  %s' % (depois[partes[1]], partes[1]))
            vistos.add(partes[1])
        else:
            saida.append(l)
    novos = [p for p in depois if p not in vistos]
    if novos:
        # Entram a seguir à última linha de ficheiro, por ordem alfabética com as outras de rascunhos/.
        comentarios_fim = []
        while saida and (saida[-1] == '' or saida[-1].startswith('#')):
            comentarios_fim.insert(0, saida.pop())
        topo = []
        while saida and (saida[0] == '' or saida[0].startswith('#')):
            topo.append(saida.pop(0))
        corpo = saida + ['%s  %s' % (depois[p], p) for p in novos]
        corpo.sort(key=lambda l: l.split('  ', 1)[1] if '  ' in l else l)
        saida = topo + corpo + comentarios_fim
    total = sum(1 for l in saida if l and not l.startswith('#'))
    open('MANIFESTO-SHA256.txt', 'w', encoding='utf-8', newline='\n').write('\n'.join(saida))
    print('antes.txt: %d · depois.txt: %d · MANIFESTO: %d ficheiros (%d novos, %d tirados nesta passagem)' % (
        len(antes), len(depois), total, len(novos), tirados))


if __name__ == '__main__':
    main()
