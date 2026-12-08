# VC7 item 4: a água no ecrã do Mestre (D-AUD-02), em rodada aberta

A Volta 4 contou píxeis só no ecrã da jogadora (`testes/figuras_no_lago.gd`). No do Mestre conferiu apenas o código. Aqui fica a captura do ecrã do Mestre a sério, com os píxeis do corpo separados dos do anel + nome.

Guião: `rascunhos/cliente/testes/agua_mestre.gd`. Usa a cena `cenas/mestre/mestre.tscn` (a arena num SubViewport e a folha do Mestre ao lado) com a fixture do servidor (`mesa-mestre.json`). A rodada está aberta: combate, rodada 4, vez da heroína, mapa da floresta 50×50. As três figuras (Heroína Teste, o orc e o lobo) estão em casas fundas do lago, sem pé. Janela de 1280×720, Godot 4.7.2, RTX 4060, gl_compatibility.

## Resultado (`contagens.txt`, 22 de 22)
| figura | corpo (Pivo) | anel + nome | figura inteira |
|---|---|---|---|
| Heroína Teste (a da vez) | 1676 | 3618 (com o anel da vez) | 5277 |
| orc | 3872 | 3913 | 7786 |
| lobo | **108** | 2033 | 2143 |

- **Ruído na zona de cada figura: 0 px.** Mede-se com o mesmo filtro e sem esconder nada. Sem filtro, entre duas capturas seguidas mudam 6503 px no tabuleiro: é a água, que anda com `TIME`.
- As três boiam a 1,250 m da tona (FLUTUA_M 1,25). O anel de cada uma e o anel da vez estão à tona.
- **Para o Mestre (o resíduo §5 da Volta 4, aqui confirmado em píxeis):** o corpo do lobo fica 0,10 m acima da água. Vê-se só pelo cimo: **108 px**, contra 2033 do anel + nome. A heroína e o orc veem-se pelo corpo e pelas marcas em partes parecidas. Não mexi em valores. «Quanto afunda» é decisão do Mestre.

## Método
- Cada contagem segue a sequência antes → sem a parte → depois. Conta só os píxeis **estáveis**: iguais antes e depois (diferença ≤ 0,03, soma RGB) e diferentes de ambos sem a parte (> 0,12, o limiar de `figuras_no_lago.gd`). Contam todos os píxeis reais, sem amostragem.
- Cada contagem é feita na **zona da figura no ecrã**: a caixa projectada do corpo, do anel (e do anel da vez) e do nome, com 60 px de folga, já em píxeis reais (escala do ecrã × SubViewport).
- O **corpo** é `Marcador/Pivo`. O **anel + nome** é `Marcador/Anel` mais o `Rotulo`. O nome fica **transparente** (`modulate` a 0) em vez de invisível, porque `arrumar_nomes` salta os nomes invisíveis e rearruma os outros; numa corrida anterior o nome do orc mexia-se e contava como do lobo. Na figura da vez entra também o `AnelDaVez`. A **figura inteira** é corpo + anel + contacto + nome.
- `mestre-lago-mascara-corpo-vermelho-anel-nome-azul.png` (só o tabuleiro) mostra o que foi contado: vermelho é corpo, azul é anel + nome. Os nomes compridos ficam cortados pela zona, por isso a coluna «anel + nome» é um **mínimo**.
- Headless o guião sai com 0 e diz que não contou. Não entra no CI, que é headless.

## Ficheiros
`mestre-lago-3-figuras-rodada-4.jpg` (o ecrã inteiro), a máscara, `contagens.txt` e `agua_mestre.janela-1280x720.log` (as linhas do teste).
