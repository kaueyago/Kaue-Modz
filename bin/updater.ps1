# Kauê Modz - atualizador automatico.
# Chamado pelo launcher (copia em %TEMP%) ao clicar no aviso de nova versao:
# espera o launcher fechar, copia os arquivos novos por cima da pasta atual
# mantendo saves/configuracoes/pasta do jogo, e abre o launcher de novo.
param(
    [Parameter(Mandatory = $true)][string]$Source,
    [Parameter(Mandatory = $true)][string]$Dest,
    [string]$LauncherExe = '',
    [int]$WaitPid = 0
)
$ErrorActionPreference = 'Stop'
$log = Join-Path $Dest 'kaue-modz-update.log'
function Log($m) { try { Add-Content -Path $log -Value "$(Get-Date -Format o) $m" -Encoding UTF8 } catch {} }

# arquivos/pastas do usuario: nunca sobrescrever nem apagar
$preserve = @(
    'game-dir.txt',
    'bin\launcher.json',
    'kaue-modz-update.log',
    'kaue-modz-install.log'
)
$preserveDirs = @('cache', 'logs', 'data\7952987A\saves', 'data\7952987A\saves-backup', 'data\7952987A\temp', 'data\7952987A\storage')

try {
    if ($WaitPid -gt 0) {
        try { Wait-Process -Id $WaitPid -Timeout 60 -ErrorAction Stop } catch {}
    }
    Start-Sleep -Milliseconds 500
    Log "UPDATE start source=$Source dest=$Dest"

    $srcRoot = (Resolve-Path $Source).Path.TrimEnd('\')
    $dstRoot = (Resolve-Path $Dest).Path.TrimEnd('\')
    $copied = 0
    Get-ChildItem $srcRoot -Recurse -File | ForEach-Object {
        $rel = $_.FullName.Substring($srcRoot.Length + 1)
        if ($preserve -contains $rel) { return }
        foreach ($d in $preserveDirs) { if ($rel -like "$d\*") { return } }
        $target = Join-Path $dstRoot $rel
        $dir = Split-Path -Parent $target
        if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Force $dir | Out-Null }
        Copy-Item $_.FullName $target -Force
        $copied++
    }
    Log "UPDATE copied=$copied"
    if ($LauncherExe -and (Test-Path $LauncherExe)) {
        Start-Process $LauncherExe -WorkingDirectory $dstRoot
        Log "UPDATE relaunched $LauncherExe"
    }
    Log "UPDATE done"
} catch {
    Log "UPDATE ERROR $($_.Exception.Message)"
    Add-Type -AssemblyName PresentationFramework
    [void][Windows.MessageBox]::Show("A atualização do Kauê Modz não terminou:`n$($_.Exception.Message)`n`nDetalhes em kaue-modz-update.log, na pasta do Kauê Modz.", 'Kauê Modz', 'OK', 'Error')
}
