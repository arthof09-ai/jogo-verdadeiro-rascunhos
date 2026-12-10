# NOTA DE CI — PROVA-WINDOWS, F2 (fecho-4dez) e F4-PARCIAL (follow-up de CI da conferência F1/F2)

Ordem F1/F2 follow-ups de CI, item 2 · conta 1, PC do Pierre · 10/12/2026 · linha `fable/integracao-50`.

**Fonte:** só a API do GitHub (`gh api repos/arthof09-ai/jogo-verdadeiro-rascunhos/actions/runs?head_sha=<sha>` e
`…/runs/<id>/attempts/<n>/jobs`), consultada a 10/12/2026. Nenhum run foi inventado: cada linha é um run que a API
devolveu para o commit. **Duração** = `run_started_at` → `updated_at` da última tentativa (o tempo de parede do run);
para a Aparelhos (F2), também o job `web-chromium` (`started_at` → `completed_at`). **Já registado?** = o ID do run
já aparecia (antes desta nota) em algum `.md` do repo (`grep` em todo o repo).

**Que commits entram.** O texto da conferência F1/F2 (820) não está no repo; tomaram-se os commits que os próprios
ESTADO-FINAL destas ordens declaram como seus:
- PROVA-WINDOWS: `34d6f0c`, `a3d0cbc` (nota do CI), `7b22a95` (erratas 870), e a PROVA-WINDOWS-ENDURECER `cbf1d1a`,
  `7b696d0` (nota do CI);
- F2 do fecho-4dez: `5c4e689`, `8541f20`, `17015a3`, `1d4ce44` e `1e1de6e` (a nota do CI, cujos runs o ESTADO-FINAL
  diz «não estão registados aqui»);
- F4-PARCIAL e F4-PARCIAL-A7-CANÁRIOS: `c256016`, `ba01d1e`, `072cefb`, `aacaef6`, `607a88b`, `953d550`, `dd7d00c`,
  `d256202` (as F4 não têm runs da Aparelhos (F2): o `f2-aparelhos.yml` entra em `1035436`, que não é antepassado de `d256202` — `git merge-base --is-ancestor`).
Se a conferência tinha outra lista de pontos F2/F4 em mente, é decisão do coordenador alargá-la.

| Grupo | Commit | Workflow | Run | Resultado | Tentativa | Início (UTC) | Duração | Notas (jobs) | Já registado? |
|---|---|---|---|---|---|---|---|---|---|
| PROVA-WINDOWS | `34d6f0c` | Aparelhos (F2) | 45804679276 | failure | 1 | 2026-11-26T10:48:06Z | 6 min 26 s | web-chromium 139857714153 success 3 min 52 s; jobs não-success: android=failure | sim |
| PROVA-WINDOWS | `34d6f0c` | Sonda de privacidade | 45804679558 | success | 1 | 2026-11-26T10:48:06Z | 0 min 39 s |  | sim |
| PROVA-WINDOWS | `34d6f0c` | Testes dos rascunhos | 45804679330 | success | 1 | 2026-11-26T10:48:06Z | 3 min 16 s |  | sim |
| PROVA-WINDOWS | `a3d0cbc` | Aparelhos (F2) | 45805710596 | failure | 1 | 2026-11-26T10:54:50Z | 6 min 3 s | web-chromium 139861117784 success 4 min 25 s; jobs não-success: qr=failure, android=failure | **não (novo)** |
| PROVA-WINDOWS | `a3d0cbc` | Sonda de privacidade | 45805710551 | success | 1 | 2026-11-26T10:54:50Z | 0 min 41 s |  | **não (novo)** |
| PROVA-WINDOWS | `a3d0cbc` | Testes dos rascunhos | 45805710772 | success | 1 | 2026-11-26T10:54:50Z | 2 min 38 s |  | **não (novo)** |
| PROVA-WINDOWS | `7b22a95` | Aparelhos (F2) | 45813289262 | success | 1 | 2026-11-26T11:44:31Z | 5 min 34 s | web-chromium 139887303628 success 3 min 34 s | sim |
| PROVA-WINDOWS | `7b22a95` | Sonda de privacidade | 45813289301 | success | 1 | 2026-11-26T11:44:31Z | 0 min 39 s |  | **não (novo)** |
| PROVA-WINDOWS | `7b22a95` | Testes dos rascunhos | 45813289295 | success | 1 | 2026-11-26T11:44:31Z | 3 min 26 s |  | **não (novo)** |
| PROVA-WINDOWS | `cbf1d1a` | Aparelhos (F2) | 45843086527 | success | 1 | 2026-11-26T14:50:47Z | 5 min 47 s | web-chromium 139990723718 success 3 min 47 s | sim |
| PROVA-WINDOWS | `cbf1d1a` | Sonda de privacidade | 45843085942 | success | 1 | 2026-11-26T14:50:46Z | 0 min 43 s |  | sim |
| PROVA-WINDOWS | `cbf1d1a` | Testes dos rascunhos | 45843086838 | success | 1 | 2026-11-26T14:50:47Z | 3 min 19 s |  | sim |
| PROVA-WINDOWS | `7b696d0` | Aparelhos (F2) | 45844174462 | success | 1 | 2026-11-26T14:57:21Z | 6 min 6 s | web-chromium 139994466811 success 4 min 8 s | **não (novo)** |
| PROVA-WINDOWS | `7b696d0` | Sonda de privacidade | 45844174640 | success | 1 | 2026-11-26T14:57:21Z | 0 min 40 s |  | **não (novo)** |
| PROVA-WINDOWS | `7b696d0` | Testes dos rascunhos | 45844174381 | success | 1 | 2026-11-26T14:57:21Z | 3 min 5 s |  | **não (novo)** |
| F2-fecho-4dez | `5c4e689` | Aparelhos (F2) | 46031007547 | success | 1 | 2026-11-27T16:08:16Z | 5 min 4 s | web-chromium 140615280600 success 3 min 22 s | sim |
| F2-fecho-4dez | `5c4e689` | Sonda de privacidade | 46031007641 | success | 1 | 2026-11-27T16:08:16Z | 0 min 26 s |  | sim |
| F2-fecho-4dez | `5c4e689` | Testes dos rascunhos | 46031007699 | success | 1 | 2026-11-27T16:08:16Z | 2 min 26 s |  | sim |
| F2-fecho-4dez | `8541f20` | Aparelhos (F2) | 46032812667 | success | 2 | 2026-11-27T16:27:11Z | 0 min 44 s | web-chromium 140623832151 success 3 min 41 s | sim |
| F2-fecho-4dez | `8541f20` | Sonda de privacidade | 46032812726 | success | 1 | 2026-11-27T16:20:45Z | 0 min 22 s |  | sim |
| F2-fecho-4dez | `8541f20` | Testes dos rascunhos | 46032812632 | success | 1 | 2026-11-27T16:20:45Z | 2 min 21 s |  | sim |
| F2-fecho-4dez | `17015a3` | Aparelhos (F2) | 46033830951 | success | 1 | 2026-11-27T16:27:54Z | 5 min 23 s | web-chromium 140624795175 success 3 min 52 s | sim |
| F2-fecho-4dez | `17015a3` | Sonda de privacidade | 46033830721 | success | 1 | 2026-11-27T16:27:54Z | 0 min 22 s |  | sim |
| F2-fecho-4dez | `17015a3` | Testes dos rascunhos | 46033830661 | success | 1 | 2026-11-27T16:27:54Z | 2 min 38 s |  | sim |
| F2-fecho-4dez | `1d4ce44` | Aparelhos (F2) | 46035012222 | success | 1 | 2026-11-27T16:36:17Z | 5 min 3 s | web-chromium 140628799458 success 3 min 29 s | sim |
| F2-fecho-4dez | `1d4ce44` | Sonda de privacidade | 46035012164 | success | 1 | 2026-11-27T16:36:17Z | 0 min 22 s |  | sim |
| F2-fecho-4dez | `1d4ce44` | Testes dos rascunhos | 46035012214 | success | 1 | 2026-11-27T16:36:17Z | 4 min 8 s |  | sim |
| F2-fecho-4dez | `1e1de6e` | Aparelhos (F2) | 46035769848 | success | 1 | 2026-11-27T16:41:48Z | 5 min 5 s | web-chromium 140631334764 success 3 min 35 s | **não (novo)** |
| F2-fecho-4dez | `1e1de6e` | Sonda de privacidade | 46035769958 | success | 1 | 2026-11-27T16:41:48Z | 0 min 20 s |  | **não (novo)** |
| F2-fecho-4dez | `1e1de6e` | Testes dos rascunhos | 46035769865 | success | 1 | 2026-11-27T16:41:48Z | 3 min 7 s |  | **não (novo)** |
| F4-PARCIAL | `c256016` | Sonda de privacidade | 45366638791 | success | 1 | 2026-11-24T09:35:26Z | 0 min 38 s |  | sim |
| F4-PARCIAL | `c256016` | Testes dos rascunhos | 45366638939 | success | 1 | 2026-11-24T09:35:26Z | 2 min 48 s |  | sim |
| F4-PARCIAL | `ba01d1e` | Sonda de privacidade | 45367699119 | success | 1 | 2026-11-24T09:42:15Z | 0 min 37 s |  | **não (novo)** |
| F4-PARCIAL | `ba01d1e` | Testes dos rascunhos | 45367695349 | success | 1 | 2026-11-24T09:42:13Z | 3 min 22 s |  | sim |
| F4-PARCIAL | `072cefb` | Sonda de privacidade | 45374845446 | success | 1 | 2026-11-24T10:26:39Z | 0 min 37 s |  | sim |
| F4-PARCIAL | `072cefb` | Testes dos rascunhos | 45374845493 | failure | 1 | 2026-11-24T10:26:39Z | 3 min 22 s |  | sim |
| F4-PARCIAL | `aacaef6` | Sonda de privacidade | 45377021893 | success | 1 | 2026-11-24T10:40:32Z | 0 min 37 s |  | **não (novo)** |
| F4-PARCIAL | `aacaef6` | Testes dos rascunhos | 45377022272 | success | 1 | 2026-11-24T10:40:32Z | 2 min 16 s |  | **não (novo)** |
| F4-PARCIAL | `607a88b` | Sonda de privacidade | 45381580689 | success | 1 | 2026-11-24T11:09:34Z | 0 min 43 s |  | sim |
| F4-PARCIAL | `607a88b` | Testes dos rascunhos | 45381580578 | success | 1 | 2026-11-24T11:09:34Z | 2 min 43 s |  | sim |
| F4-PARCIAL | `953d550` | Sonda de privacidade | 45382057781 | success | 1 | 2026-11-24T11:12:36Z | 0 min 40 s |  | sim |
| F4-PARCIAL | `953d550` | Testes dos rascunhos | 45382057684 | success | 1 | 2026-11-24T11:12:36Z | 3 min 24 s |  | sim |
| F4-PARCIAL | `dd7d00c` | Sonda de privacidade | 45388031992 | success | 1 | 2026-11-24T11:51:36Z | 0 min 41 s |  | sim |
| F4-PARCIAL | `dd7d00c` | Testes dos rascunhos | 45388031925 | success | 1 | 2026-11-24T11:51:36Z | 3 min 23 s |  | sim |
| F4-PARCIAL | `d256202` | Sonda de privacidade | 45389033733 | success | 1 | 2026-11-24T11:58:10Z | 0 min 37 s |  | **não (novo)** |
| F4-PARCIAL | `d256202` | Testes dos rascunhos | 45389033590 | success | 1 | 2026-11-24T11:58:10Z | 3 min 11 s |  | **não (novo)** |

## Leitura

- **PROVA-WINDOWS:** as duas falhas da Aparelhos (F2) (`45804679276`, `45805710596`) são do job `android` (a falha
  anterior à ordem, F1 da sentença 595); no `45805710596` falhou também o `qr`. Daí em diante (`7b22a95`, `cbf1d1a`,
  `7b696d0`) os três workflows ficam `success`.
- **F2 (fecho-4dez):** os 15 runs são `success`. O `46032812667` (`8541f20`) teve 2 tentativas: a 1.ª (16:20:45 →
  16:26:41 UTC) deu `failure` no job `qr` (`140620615497`, o Chromium sem DevTools); a duração na tabela é a da 2.ª.
  Atenção: o `success` do `web-chromium` destes runs **não prova a repetibilidade ±10 % da V1.0** — o passo não tem
  `pipefail` (ressalva B1.3 do fecho-4dez; a correcção está em patch, item 1 desta ordem, à espera do coordenador).
- **F4:** um só `failure`, o Testes `45374845493` (`072cefb`), no job `retoma-pc` (`138378182513`) — as listas da
  retoma com SHAs velhos, corrigido em `baaa31f` (já na nota da F4-PARCIAL).
- **Novos nesta nota** (não estavam em lado nenhum do repo): os runs de `a3d0cbc`, `7b22a95` (Sonda e Testes),
  `7b696d0`, `1e1de6e`, `ba01d1e` (só a Sonda), `aacaef6` e `d256202`. Os de `953d550` já estavam no repo.

Gerada com `ferr/runs.sh` da sede (fora do repo); refazer: `bash runs.sh <grupo> <commits…>`.
