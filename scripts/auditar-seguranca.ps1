$ErrorActionPreference = "Stop"

$raiz = Split-Path -Parent $PSScriptRoot
Set-Location -LiteralPath $raiz

Write-Host "AUDITORIA DE CONFIGURACAO - AGENDAMENTO" -ForegroundColor Cyan

$ambiente = $env:APP_ENV

if ([string]::IsNullOrWhiteSpace($ambiente)) {
    $ambiente = "development"
}

$ambiente = $ambiente.Trim().ToLowerInvariant()

if ($ambiente -notin @("development", "test", "production")) {
    throw "APP_ENV invalida."
}

Write-Host "Ambiente configurado: $ambiente"

if ($ambiente -eq "production") {

    if ([string]::IsNullOrWhiteSpace($env:DB_USER)) {
        throw "Configure DB_USER em producao."
    }

    if ($env:DB_USER.Trim().ToLowerInvariant() -eq "root") {
        throw "Nao utilize root em producao."
    }

    if ([string]::IsNullOrWhiteSpace($env:DB_PASSWORD)) {
        throw "DB_PASSWORD nao configurada."
    }

    if ([string]::IsNullOrWhiteSpace($env:DB_NAME)) {
        throw "Defina DB_NAME explicitamente em producao."
    }

    if ($env:DB_NAME.EndsWith(
        "_test",
        [System.StringComparison]::OrdinalIgnoreCase
    )) {
        throw "Banco de testes nao permitido em producao."
    }

    Write-Host "OK: conta MySQL restrita configurada." -ForegroundColor Green
    Write-Host "OK: credencial MySQL presente (valor oculto)." -ForegroundColor Green

    Write-Warning (
        "Confirme que o certificado MySQL e confiavel " +
        "e corresponde ao IP 127.0.0.1."
    )

} else {
    Write-Host "Ambiente local: regras de producao nao ativadas." -ForegroundColor Yellow
}

$arquivosSensiveis = @(
    git ls-files -- `
        ".env" `
        ".env.*" `
        "*.p12" `
        "*.pfx" `
        "*.jks" `
        "*.key" `
        "*.pem" |
        Where-Object { -not [string]::IsNullOrWhiteSpace($_) }
)

if ($LASTEXITCODE -ne 0) {
    throw "Nao foi possivel verificar os arquivos versionados."
}

if ($arquivosSensiveis.Count -gt 0) {
    Write-Host "Arquivos sensiveis localizados:" -ForegroundColor Red
    $arquivosSensiveis | ForEach-Object { Write-Host $_ }
    throw "Revise os arquivos antes de publicar."
}

Write-Host "OK: nenhum arquivo sensivel comum versionado." -ForegroundColor Green

$fonteConexao = "src/main/java/br/ufpr/tads/agendamento/util/Conexao.java"
$fontePolitica = "src/main/java/br/ufpr/tads/agendamento/util/PoliticaAmbiente.java"
$fonteSessao = "src/main/java/br/ufpr/tads/agendamento/security/ConfiguracaoSessaoListener.java"

foreach ($arquivo in @(
    $fonteConexao,
    $fontePolitica,
    $fonteSessao
)) {
    if (-not (Test-Path $arquivo -PathType Leaf)) {
        throw "Arquivo de seguranca ausente: $arquivo"
    }
}

$politica = Get-Content $fontePolitica -Raw -Encoding UTF8
$sessao = Get-Content $fonteSessao -Raw -Encoding UTF8

if (-not $politica.Contains("VERIFY_IDENTITY")) {
    throw "Configuracao TLS de producao ausente."
}

if (-not $politica.Contains('equalsIgnoreCase(usuario.trim())')) {
    throw "Bloqueio de root nao encontrado."
}

if (-not $sessao.Contains("cookies.setSecure(true)")) {
    throw "Protecao Secure dos cookies nao encontrada."
}

Write-Host "OK: regras essenciais de producao presentes." -ForegroundColor Green
Write-Host ""
Write-Host "AUDITORIA ESTATICA CONCLUIDA!" -ForegroundColor Green
Write-Host "Esta auditoria nao substitui testes de penetracao."