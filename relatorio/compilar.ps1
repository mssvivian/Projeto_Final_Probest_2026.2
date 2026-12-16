# Compila o relatório no Windows e abre o PDF.
#
# Uso (no PowerShell, dentro da pasta relatorio):
#   .\compilar.ps1            # compila a Parte 1
#   .\compilar.ps1 parte2     # compila a Parte 2
#
# Se o PowerShell recusar o script por política de execução, rode uma vez:
#   powershell -ExecutionPolicy Bypass -File .\compilar.ps1

param([ValidateSet('parte1', 'parte2')][string]$Parte = 'parte1')

$ErrorActionPreference = 'Stop'

function Find-Latexmk {
    $cmd = Get-Command latexmk -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    $candidatos = @(
        "$env:LOCALAPPDATA\Programs\MiKTeX\miktex\bin\x64\latexmk.exe",
        "$env:ProgramFiles\MiKTeX\miktex\bin\x64\latexmk.exe"
    )
    $candidatos += Get-ChildItem 'C:\texlive\*\bin\windows\latexmk.exe', 'C:\texlive\*\bin\win64\latexmk.exe' -ErrorAction SilentlyContinue |
        ForEach-Object { $_.FullName }
    foreach ($c in $candidatos) { if (Test-Path $c) { return $c } }
    return $null
}

$latexmk = Find-Latexmk

if (-not $latexmk) {
    Write-Host 'LaTeX (MiKTeX) não encontrado. Instalando com o winget...' -ForegroundColor Yellow
    if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
        Write-Host 'winget não está disponível. Instale o MiKTeX manualmente em https://miktex.org/download e rode o script de novo.' -ForegroundColor Red
        exit 1
    }
    winget install --id MiKTeX.MiKTeX --exact --accept-package-agreements --accept-source-agreements
    $latexmk = Find-Latexmk
    if (-not $latexmk) {
        Write-Host 'O MiKTeX foi instalado, mas o latexmk não foi encontrado. Feche e reabra o PowerShell e rode o script de novo.' -ForegroundColor Red
        exit 1
    }
}

$binDir = Split-Path $latexmk
$env:Path = "$binDir;$env:Path"

# MiKTeX: instalar pacotes que faltarem sem perguntar
$initexmf = Join-Path $binDir 'initexmf.exe'
if (Test-Path $initexmf) {
    & $initexmf --set-config-value='[MPM]AutoInstall=1' | Out-Null
}

# O latexmk do MiKTeX precisa de Perl
if (-not (Get-Command perl -ErrorAction SilentlyContinue)) {
    Write-Host 'Perl não encontrado (o latexmk precisa dele). Instalando o Strawberry Perl com o winget...' -ForegroundColor Yellow
    winget install --id StrawberryPerl.StrawberryPerl --exact --accept-package-agreements --accept-source-agreements
    $env:Path = "C:\Strawberry\perl\bin;C:\Strawberry\c\bin;$env:Path"
}

$pasta = Join-Path $PSScriptRoot $Parte
Push-Location $pasta
try {
    Write-Host "Compilando $Parte (a primeira vez pode demorar, porque o MiKTeX baixa os pacotes)..." -ForegroundColor Cyan
    & $latexmk -interaction=nonstopmode
    if ($LASTEXITCODE -ne 0) {
        Write-Host "Erro na compilação. Veja $pasta\build\main.log" -ForegroundColor Red
        exit $LASTEXITCODE
    }
    $pdf = Join-Path $pasta 'build\main.pdf'
    Write-Host "PDF gerado: $pdf" -ForegroundColor Green
    Start-Process $pdf
}
finally {
    Pop-Location
}
