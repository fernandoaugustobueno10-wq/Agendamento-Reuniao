$ErrorActionPreference = "Stop"

$raiz = Split-Path -Parent $PSScriptRoot
Set-Location -LiteralPath $raiz

$falhas = 0

function VerificarArquivo {
    param([string]$Caminho)

    if (Test-Path -LiteralPath $Caminho -PathType Leaf) {
        Write-Host "OK: $Caminho" -ForegroundColor Green
    } else {
        Write-Host "FALTA: $Caminho" -ForegroundColor Red
        $script:falhas++
    }
}

Write-Host "VERIFICACAO DO AMBIENTE - AGENDAMENTO" -ForegroundColor Cyan

foreach ($arquivo in @(
    "pom.xml",
    "README.md",
    "banco\schema.sql",
    "banco\schema_teste.sql",
    "src\main\java\br\ufpr\tads\agendamento\util\Conexao.java",
    "src\main\webapp\WEB-INF\web.xml",
    "docs\instalacao-windows.md",
    "docs\configuracao-ambiente.md",
    "docs\solucao-de-problemas.md",
    "docs\testes.md",
    "docs\acessibilidade.md"
)) {
    VerificarArquivo $arquivo
}

foreach ($comando in @("java", "mvn", "git")) {
    if (Get-Command $comando -ErrorAction SilentlyContinue) {
        Write-Host "OK: comando $comando" -ForegroundColor Green
    } else {
        Write-Host "FALTA: comando $comando" -ForegroundColor Red
        $falhas++
    }
}

if ([string]::IsNullOrWhiteSpace($env:DB_USER)) {
    Write-Warning "DB_USER nao configurada neste terminal."
} else {
    Write-Host "OK: DB_USER configurada." -ForegroundColor Green
}

if ([string]::IsNullOrEmpty($env:DB_PASSWORD)) {
    Write-Warning "DB_PASSWORD nao configurada neste terminal."
} else {
    Write-Host "OK: DB_PASSWORD configurada (valor oculto)." -ForegroundColor Green
}

if ($env:DB_NAME -eq "agendamento_reunioes_test") {
    Write-Warning "DB_NAME aponta para o banco de TESTES."
} elseif ([string]::IsNullOrWhiteSpace($env:DB_NAME)) {
    Write-Host "DB_NAME nao definida: sera usado o nome padrao." -ForegroundColor Yellow
} else {
    Write-Host "DB_NAME configurada." -ForegroundColor Green
}

$tomcat = Join-Path $env:LOCALAPPDATA `
    "Tomcat\apache-tomcat-10.1.62"

if (Test-Path (Join-Path $tomcat "bin\startup.bat")) {
    Write-Host "OK: Tomcat local encontrado." -ForegroundColor Green
} else {
    Write-Warning "Tomcat nao localizado no caminho usado no desenvolvimento."
}

$gitignore = ".gitignore"

if (Test-Path $gitignore) {
    $ignorar = Get-Content $gitignore -Raw

    if ($ignorar -notmatch '(?m)^\s*target/?\s*$') {
        Write-Warning "Inclua target/ no .gitignore."
    }

    if ($ignorar -notmatch '(?m)^\s*\.env\s*$') {
        Write-Warning "Inclua .env no .gitignore."
    }
}

if ($falhas -gt 0) {
    throw "Verificacao terminou com $falhas falha(s)."
}

Write-Host ""
Write-Host "VERIFICACAO ESTRUTURAL CONCLUIDA!" -ForegroundColor Green
Write-Host "Execute mvn clean test para validar o codigo."