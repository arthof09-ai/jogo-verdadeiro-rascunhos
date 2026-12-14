# F3 — legibilidade dos números de dano (opção A): passo 1, reprodução da bateria

**Estado: PARADO no passo 1.** A ordem manda reproduzir a bateria tal como está e confirmar o 8/20 na ponta actual.
Diz também: «se der outro número, pára e regista o facto — não "corrijas" a bateria». Deu **9/20**. Este commit é
esse registo. A apresentação dos números de dano **não foi mexida**. Não houve voltas de estilo.

## Leitor (citação do CONFIG-OCR §0 regra 1 e §5)

> Leitor: `provas/vc7-numeros-dano/CONFIG-OCR.md` v2, lido no commit `a969542` (último commit do ficheiro: `4393e74`),
> SHA-256 `19b8ffbd84d61e624feb2f1db9432f2a8eed9de74d2c7bb87741b329857c8259`; variante **V-SEM-CLS**;
> `conferir-ocr2.py` SHA-256 `ce1fbdba08f5df092f9c65892f5147cbac7d5a4679b11b60cdd91a51412478dd`;
> `rapidocr-onnxruntime` 1.4.4, `config.yaml` SHA-256 `bf94a1da4cba828e67b1d61e27cee14d9e7da27c9f272e04048a17e41ae97332`.

- **Ambiente do OCR:** o venv da sede da F3 (`tmp/venv-ocr`), corrido com `python -I`, sem rede. Python 3.12.10,
  `onnxruntime` 1.32.0, `opencv-python` 5.1.0.95, `numpy` 2.5.5. Os três modelos têm os SHA-256 do §2.2 (conferidos).
- **Guiões do jogo** (SHA-256 iguais aos do §1, sem mudança): `fotos_plano2_f3.gd` `25ca101e…`,
  `medir_numero_dano.gd` `a37f9710…`, `formula_dado.gd` `ad0cf432…`.
- **Captura:** jogo na ponta `a9695425a833e93adfe869e56047c344e06f90e4` (`fable/integracao-50`). Godot 4.7.2.stable
  (`ed1daf0bf`), com janela, renderizador **Compatibility** (OpenGL 3.3, NVIDIA 621.40, RTX 4060). Isto fecha a L3
  para esta corrida.

## Resultado

| corrida | o que é | fórmula (inteira) | dano (inteira) | **passam (inteira)** | recortes (diagnóstico) |
|---|---|---|---|---|---|
| **v0** (`v0-ponta/`) | a reprodução pedida pela ordem, na ponta actual | 20/20 | 9/20 | **9/20** | 18/20 |
| v0b (`v0b-diagnostico/`) | 2.ª captura na mesma ponta, **só diagnóstico** (para saber se o 9 é ruído) | 20/20 | 9/20 | 9/20 | 18/20 |
| releitura da F3 | `conferir-ocr2.py` sobre as 60 imagens `ocr-*` de `fotos-7` da F3 | 20/20 | 8/20 | 8/20 | 18/20 |

- **O leitor e o ambiente reproduzem a F3:** a releitura de `fotos-7` deu um `RESULTADO-OCR-sem-cls.json` igual
  byte a byte ao da F3 (`78062b886cdd044ba4b101f403b7e25d0d3805c1121abede14dd9c220a0814df`).
  Log: `bateria-f3-fotos7-releitura.log`.
- **O `ESPERADO.json` da v0 é igual ao da F3** (`7729103dd79b82f895890549a9f35ffdb52745176d70b3090e90720232595fdd`):
  os mesmos ataques, os mesmos danos e as mesmas fórmulas.
- **As capturas mudaram.** Os 20 PNG `ocr-NN-*` da v0 diferem byte a byte dos da F3. Três fotos mudam de resultado no
  dano (`diag-v0-vs-f3.txt`): a `ocr-11-sombra` e a `ocr-20-colina` passam a ler-se, a `ocr-14-sombra` deixa de se
  ler. Por fundo, na v0: água 4/5, sombra 2/5, colina 3/5, relva 0/5. Na F3: água 4/5, sombra 2/5, colina 2/5,
  relva 0/5.
- **O 9/20 é estável nesta ponta.** A v0 e a v0b têm os PNG todos diferentes byte a byte, mas passam as **mesmas** 9
  fotos (06, 07, 08, 10, 11, 15, 16, 18, 20) (`diag-v0-vs-v0b.txt`).
- **Causa provável (não provada):** o cliente mudou entre a ponta da F3 (`745ac39`) e a ponta actual
  (`git diff --stat 745ac39 a969542 -- rascunhos/cliente`: 25 ficheiros). Entre eles estão a luz e o chão do mapa
  (`luz_floresta.gdshaderinc`, `campo_floresta.gd`, `ciclo_dia.gd`) e o `hud.gd`. O fundo por trás dos números não
  é o mesmo da F3. A F3 correu nesta mesma máquina e com o mesmo driver (`tmp/fotos7.log` da sede da F3).

## Ficheiros

- `antes-ocr-01-relva-1920x1080.png`: a foto «antes», a captura inteira 1920×1080 da `ocr-01-relva` da v0 (danos
  5 e 0 → «50», não lido). A foto «depois» da mesma cena fica para quando o trabalho retomar.
- `v0-ponta/`: `ESPERADO.json`, `RESULTADO-OCR-sem-cls.json` (`d9bf604f…`), `bateria-v0.log`, `fotos-v0.log`
  (captura: 17 de 17).
- `v0b-diagnostico/`: `RESULTADO-OCR-sem-cls.json` (`e2b9554c…`), `bateria-v0b-diag.log`, `fotos-v0b-diag.log`.
- Nos logs do Godot, o caminho absoluto da sede foi trocado por `<sede>/`. Nos logs do leitor, os acentos aparecem
  estragados («f�rmula») porque a consola do Windows usa cp1252. O JSON está em UTF-8 e está certo.
- As outras 59 imagens de cada corrida (`ocr-*`, recortes, as 14 fotos de aceitação) ficam na sede e não foram cometidas.

## O que falta decidir (para o coordenador e o Mestre)

A referência do §2.6 (8/20) já não é o número da ponta actual (9/20). O critério (20/20) não muda e o trabalho de
estilo pode partir de qualquer dos dois. Mas a ordem manda parar e não escolher por conta própria. Para retomar,
basta uma palavra: «parte do 9/20 da ponta actual». A partir daí, as voltas de estilo seguem a ordem tal como está.
