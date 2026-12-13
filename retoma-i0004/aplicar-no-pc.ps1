<#
aplicar-no-pc.ps1 - I0004, 08/11/2026. Poe o original do PC igual ao ramo i0004/ci4-protocolo.

So copia ficheiros e confere SHA-256. Nao corre codigo do jogo (os testes ja correram no CI).
Por defeito e um ENSAIO: confere tudo e nao escreve nada. Para copiar, correr com -Aplicar.

  powershell -ExecutionPolicy Bypass -File .\retoma-i0004\aplicar-no-pc.ps1
  powershell -ExecutionPolicy Bypass -File .\retoma-i0004\aplicar-no-pc.ps1 -Aplicar

Para se:
  - o clone nao bater com depois.txt: entrada listada que nao existe, ou SHA diferente;
  - houver em rascunhos/ do clone um ficheiro fora das listas: nao esta em depois.txt e nao e
    igual ao do 9cbaca8 (novo ou mexido sem correr actualizar-listas.py). Conta tanto o que esta
    cometido como o que esta solto na arvore (menos o que o .gitignore exclui). Precisa do git
    e do 9cbaca8 no clone (clone completo; no CI, fetch-depth: 0);
  - algum dos ficheiros a substituir no PC (os de antes.txt; 38 na ponta d4f9514) ja nao for o do 9cbaca8;
  - algum ficheiro novo ja existir no PC com outro conteudo.
Nesses casos NAO copia nada: avisar o Muse (CM-000009).
#>
param(
  [string]$Clone = (Split-Path -Parent $PSScriptRoot),
  [string]$Original = 'C:\Users\txcga\RPG_Local\jogo-verdadeiro',
  [switch]$Aplicar
)
$ErrorActionPreference = 'Stop'

function Sha([string]$p) { (Get-FileHash -Algorithm SHA256 -LiteralPath $p).Hash.ToLower() }
function Ler([string]$f) {
  $r = @()
  foreach ($l in Get-Content -LiteralPath $f -Encoding UTF8) {
    if ($l -match '^[0-9a-f]{64}  ') { $r += ,@($l.Substring(0, 64), $l.Substring(66)) }
  }
  return ,$r
}
function Caminho([string]$base, [string]$rel) { Join-Path $base ($rel -replace '/', '\') }

$antes = Ler (Join-Path $PSScriptRoot 'antes.txt')
$depois = Ler (Join-Path $PSScriptRoot 'depois.txt')
$substituir = @{}
foreach ($par in $antes) { $substituir[$par[1]] = $par[0] }
Write-Host ("Clone: {0}" -f $Clone)
Write-Host ("Original: {0}" -f $Original)
Write-Host ("{0} a substituir, {1} no total" -f $antes.Count, $depois.Count)

$erros = 0
# 1. O clone tem exactamente os ficheiros do ramo.
foreach ($par in $depois) {
  $p = Caminho $Clone $par[1]
  if (-not (Test-Path -LiteralPath $p -PathType Leaf)) { Write-Host ("LISTADO MAS NAO EXISTE NO CLONE: {0}" -f $par[1]); $erros++ }
  elseif ((Sha $p) -ne $par[0]) { Write-Host ("CLONE DIFERENTE: {0}" -f $par[1]); $erros++ }
}

# 1b. Nenhum ficheiro de rascunhos/ fica de fora das listas. Os que nao estao em depois.txt
#     tem de ser iguais ao 9cbaca8 (comparados pelo objecto git, como o actualizar-listas.py).
$BASE = '9cbaca88b6e4951d41e518579afd3b32d846fee6'
function Correr-Git([string[]]$a) {
  $enc = [Console]::OutputEncoding
  try { [Console]::OutputEncoding = [Text.Encoding]::UTF8 } catch {}
  try { $o = & git -C $Clone -c core.quotepath=false @a } finally { try { [Console]::OutputEncoding = $enc } catch {} }
  if ($LASTEXITCODE -ne 0) { throw ("PARAR: falhou 'git {0}' no clone (e preciso o git e o 9cbaca8 no clone)." -f ($a -join ' ')) }
  return ,@($o | Where-Object { $_ })
}
$listados = New-Object 'System.Collections.Generic.HashSet[string]' ([StringComparer]::Ordinal)
foreach ($par in $depois) { [void]$listados.Add($par[1]) }
$naBase = New-Object 'System.Collections.Generic.Dictionary[string,string]' ([StringComparer]::Ordinal)
foreach ($l in (Correr-Git @('ls-tree', '-r', $BASE, '--', 'rascunhos'))) {
  $t = $l.IndexOf("`t")  # <modo> blob <objecto>\t<caminho>
  $naBase[$l.Substring($t + 1)] = $l.Substring(0, $t).Split(' ')[2]
}
$foraDaLista = @()
foreach ($rel in (Correr-Git @('ls-files', '--cached', '--others', '--exclude-standard', '--', 'rascunhos'))) {
  if ($listados.Contains($rel)) { continue }
  if (-not (Test-Path -LiteralPath (Caminho $Clone $rel) -PathType Leaf)) { continue }  # apagado na arvore: nao e ficheiro
  $foraDaLista += $rel
}
$deFora = 0
if ($foraDaLista.Count -gt 0) {
  $obj = Correr-Git (@('hash-object', '--') + $foraDaLista)
  for ($i = 0; $i -lt $foraDaLista.Count; $i++) {
    $rel = $foraDaLista[$i]
    if ($naBase.ContainsKey($rel) -and $naBase[$rel] -eq $obj[$i]) { continue }  # igual ao 9cbaca8: nao se lista
    if ($naBase.ContainsKey($rel)) { Write-Host ("MEXIDO E POR LISTAR: {0}" -f $rel) } else { Write-Host ("NOVO E POR LISTAR: {0}" -f $rel) }
    $deFora++; $erros++
  }
}
Write-Host ("Conferencia das listas: {0} listados, {1} iguais ao 9cbaca8, {2} fora das listas" -f $listados.Count, ($foraDaLista.Count - $deFora), $deFora)
if ($deFora -gt 0) { Write-Host 'Correr python3 retoma-i0004/actualizar-listas.py (depois de cometer) e cometer as listas.' }
if ($erros -gt 0) { throw 'PARAR: o clone nao bate com depois.txt.' }

# 2. O original do PC ainda esta no 9cbaca8 (os que mudam) e os novos nao existem com outro conteudo.
foreach ($par in $depois) {
  $p = Caminho $Original $par[1]
  $existe = Test-Path -LiteralPath $p
  if ($substituir.ContainsKey($par[1])) {
    if (-not $existe) { Write-Host ("FALTA NO PC: {0}" -f $par[1]); $erros++ }
    elseif ((Sha $p) -ne $substituir[$par[1]]) {
      if ((Sha $p) -eq $par[0]) { Write-Host ("JA IGUAL AO RAMO: {0}" -f $par[1]) }
      else { Write-Host ("PC DIFERENTE DO 9cbaca8: {0}" -f $par[1]); $erros++ }
    }
  } elseif ($existe -and (Sha $p) -ne $par[0]) {
    Write-Host ("NOVO JA EXISTE NO PC COM OUTRO CONTEUDO: {0}" -f $par[1]); $erros++
  }
}
if ($erros -gt 0) { throw ("PARAR: {0} diferenca(s). Nao copiar; avisar o Muse." -f $erros) }

if (-not $Aplicar) { Write-Host 'ENSAIO OK: nada foi escrito. Correr de novo com -Aplicar para copiar.'; return }

# 3. Copia de seguranca dos que vao ser substituidos (os de antes.txt).
$bk = '{0}-antes-i0004-{1}' -f $Original, (Get-Date -Format 'yyyyMMdd-HHmm')
foreach ($par in $antes) {
  $de = Caminho $Original $par[1]
  $para = Caminho $bk $par[1]
  New-Item -ItemType Directory -Force -Path (Split-Path -Parent $para) | Out-Null
  Copy-Item -LiteralPath $de -Destination $para -Force
}
Write-Host ("Copia de seguranca: {0}" -f $bk)

# 4. Copiar do clone para o original.
foreach ($par in $depois) {
  $de = Caminho $Clone $par[1]
  $para = Caminho $Original $par[1]
  New-Item -ItemType Directory -Force -Path (Split-Path -Parent $para) | Out-Null
  Copy-Item -LiteralPath $de -Destination $para -Force
}

# 5. Conferir depois de copiar.
foreach ($par in $depois) {
  if ((Sha (Caminho $Original $par[1])) -ne $par[0]) { Write-Host ("DEPOIS DE COPIAR, DIFERENTE: {0}" -f $par[1]); $erros++ }
}
if ($erros -gt 0) { throw 'ERRO: a copia nao confere. Repor a partir da copia de seguranca e avisar o Muse.' }
Write-Host ("FEITO: {0} ficheiros no PC iguais ao ramo (SHA conferido)." -f $depois.Count)
