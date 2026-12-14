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
# v1.1 beta: preserva tambem settings/options/sm86/bindings/menu_style e os dois caches de shader
$preserve = @(
    'game-dir.txt',
    'bin\launcher.json',
    'bin\sm86\dlssg_sm86.ini',
    'options.ini',
    'bindings.ini',
    'data\7952987A\settings.ini',
    'data\7952987A\menu_style.ini',
    'kaue-modz-update.log',
    'kaue-modz-install.log'
)
$preserveDirs = @('cache', 'cache-amd', 'logs', 'data\7952987A\saves', 'data\7952987A\saves-backup', 'data\7952987A\temp', 'data\7952987A\storage', 'bin\mods')

# janela de progresso da instalacao (preto/vermelho), para nao parecer travado
$script:progWin = $null; $script:progBar = $null; $script:progTxt = $null
try {
    Add-Type -AssemblyName PresentationFramework
    [xml]$px = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
 Title="Kauê Modz" Width="520" Height="210" WindowStartupLocation="CenterScreen" WindowStyle="None" ResizeMode="NoResize"
 Background="#0B0B0F" BorderBrush="#E10600" BorderThickness="1" FontFamily="Segoe UI" Foreground="#F2F2F5">
 <StackPanel Margin="30,24">
  <TextBlock Text="Instalando a atualização" FontSize="20" FontWeight="Black"/>
  <TextBlock x:Name="T" Text="Preparando..." FontSize="12.5" Foreground="#A3A3B5" Margin="0,8,0,14"/>
  <ProgressBar x:Name="B" Minimum="0" Maximum="100" Value="0" Height="14" Foreground="#E10600" Background="#2A2A36" BorderThickness="0"/>
  <TextBlock x:Name="P" Text="0%" FontSize="12.5" FontWeight="Bold" Foreground="#FF4D4D" HorizontalAlignment="Right" Margin="0,8,0,0"/>
 </StackPanel>
</Window>
'@
    $script:progWin = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $px))
    $script:progBar = $script:progWin.FindName('B'); $script:progTxt = $script:progWin.FindName('T'); $script:progPct = $script:progWin.FindName('P')
    $script:progWin.Show()
} catch {}
function Set-Prog([int]$pct, [string]$msg) {
    if (-not $script:progWin) { return }
    try { $script:progBar.Value = $pct; $script:progPct.Text = "$pct%"; $script:progTxt.Text = $msg
          $script:progWin.Dispatcher.Invoke([action]{}, [Windows.Threading.DispatcherPriority]::Background) } catch {}
}

try {
    if ($WaitPid -gt 0) {
        try { Wait-Process -Id $WaitPid -Timeout 60 -ErrorAction Stop } catch {}
    }
    Start-Sleep -Milliseconds 500
    Log "UPDATE start source=$Source dest=$Dest"

    $srcRoot = (Resolve-Path $Source).Path.TrimEnd('\')
    $dstRoot = (Resolve-Path $Dest).Path.TrimEnd('\')
    # backup restauravel da configuracao antes de copiar qualquer arquivo
    try {
        $bkDir = Join-Path $dstRoot ('backup-pre-update-' + (Get-Date -Format 'yyyy-MM-dd_HH-mm-ss'))
        foreach ($rel in $preserve) { $s = Join-Path $dstRoot $rel; if (Test-Path $s) { $d = Join-Path $bkDir $rel; New-Item -ItemType Directory -Force (Split-Path $d) | Out-Null; Copy-Item $s $d -Force } }
        Log "UPDATE config backup=$bkDir"
    } catch { Log "UPDATE config backup falhou: $($_.Exception.Message)" }
    $copied = 0
    $allFiles = @(Get-ChildItem $srcRoot -Recurse -File)
    $totalFiles = [Math]::Max(1, $allFiles.Count); $seen = 0
    $allFiles | ForEach-Object {
        $seen++
        if (($seen % 5) -eq 0 -or $seen -eq $totalFiles) { Set-Prog ([int](100 * $seen / $totalFiles)) "Instalando arquivos... $seen de $totalFiles" }
        $rel = $_.FullName.Substring($srcRoot.Length + 1)
        if ($preserve -contains $rel) { return }
        foreach ($d in $preserveDirs) { if ($rel -like "$d\*") { return } }
        $target = Join-Path $dstRoot $rel
        $dir = Split-Path -Parent $target
        if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Force $dir | Out-Null }
        Copy-Item $_.FullName $target -Force
        $copied++
    }
    Set-Prog 100 "Pronto! Reabrindo o Kauê Modz..."
    Log "UPDATE copied=$copied"
    # integridade do shader-replace novo: contagem e hashes do manifesto empacotado
    try {
        $man = Join-Path $dstRoot 'bin\shader-replace-manifest.txt'
        if (Test-Path $man) {
            $bad = 0; $n = 0
            foreach ($line in Get-Content $man) { if ($line -match '^([0-9A-Fa-f]{64})\s+(.+)$') { $n++; $f = Join-Path $dstRoot ('bin\shader-replace\' + $Matches[2].Trim()); if (-not (Test-Path $f) -or (Get-FileHash $f).Hash -ne $Matches[1].ToUpper()) { $bad++ } } }
            Log "UPDATE shader-replace manifesto arquivos=$n divergentes=$bad"
            if ($bad -gt 0) { throw "shader-replace incompleto ($bad de $n arquivos). Baixe o pacote completo da Release e copie por cima, mantendo data/cache." }
        }
    } catch { if ($_.Exception.Message -like 'shader-replace incompleto*') { throw }; Log "UPDATE manifesto nao conferido: $($_.Exception.Message)" }
    if ($LauncherExe -and (Test-Path $LauncherExe)) {
        Start-Process $LauncherExe -WorkingDirectory $dstRoot
        Log "UPDATE relaunched $LauncherExe"
    }
    Log "UPDATE done"
    if ($script:progWin) { try { $script:progWin.Close() } catch {} }
} catch {
    Log "UPDATE ERROR $($_.Exception.Message)"
    Add-Type -AssemblyName PresentationFramework
    [void][Windows.MessageBox]::Show("A atualização do Kauê Modz não terminou:`n$($_.Exception.Message)`n`nDetalhes em kaue-modz-update.log, na pasta do Kauê Modz.", 'Kauê Modz', 'OK', 'Error')
}
