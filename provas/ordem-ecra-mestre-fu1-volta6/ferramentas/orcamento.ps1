# regra de 04/12: corre dentro do orçamento (sem jogo/transmissão do dono e GPU <= 90 %); não espera pelo LIVRE
$jogo = Get-Process gta_sa,"TikTok LIVE Studio",obs64,javaw,FiveM*,RobloxPlayerBeta,steam_game* -ErrorAction SilentlyContinue
$gpu = 0; $vram = 0
try { $q = (& nvidia-smi --query-gpu=utilization.gpu,memory.used --format=csv,noheader,nounits | Select-Object -First 1).Split(','); $gpu = [int]$q[0]; $vram = [int]$q[1] } catch {}
$s = if ($jogo) { "PAUSA" } elseif ($gpu -le 90) { "DENTRO" } else { "FORA" }
"$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') $s gpu=$gpu% vram=${vram}MiB jogo=$(($jogo | Select-Object -Expand ProcessName -Unique) -join ',')"
