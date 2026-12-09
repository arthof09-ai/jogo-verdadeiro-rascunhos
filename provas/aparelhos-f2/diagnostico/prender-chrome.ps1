param([string]$Log, [int]$Mascara = 1)
# Espera pela marca «[diag] CPU» no log da prova e prende todos os chrome.exe ao(s) núcleo(s) da máscara.
while (-not (Select-String -Path $Log -Pattern '\[diag\] CPU' -Quiet -ErrorAction SilentlyContinue)) { Start-Sleep -Milliseconds 500 }
for ($i = 0; $i -lt 600; $i++) {
  Get-Process chrome -ErrorAction SilentlyContinue | ForEach-Object { try { $_.ProcessorAffinity = [IntPtr]$Mascara; $_.PriorityClass = 'BelowNormal' } catch {} }
  if (Select-String -Path $Log -Pattern 'PROVA WEB' -Quiet) { break }
  Start-Sleep -Seconds 1
}
"preso"
