$ErrorActionPreference = "Stop"

$raiz = (Resolve-Path (
    Join-Path $PSScriptRoot ".."
)).Path

Set-Location -LiteralPath $raiz

Write-Host ""
Write-Host "AUDITORIA DE QUALIDADE DO REPOSITORIO" -ForegroundColor Cyan

function Confirmar {
    param(
        [bool]$Condicao,
        [string]$Descricao
    )

    if (-not $Condicao) {
        throw "FALHA: $Descricao"
    }

    Write-Host "OK: $Descricao" -ForegroundColor Green
}

function VerificarArquivo {
    param([string]$Caminho)

    Confirmar `
        -Condicao (Test-Path -LiteralPath $Caminho -PathType Leaf) `
        -Descricao $Caminho
}

$arquivosObrigatorios = @(
    "pom.xml",
    ".gitignore",
    "README.md",
    "banco\schema.sql",
    "banco\schema_teste.sql",
    "src\main\java\br\ufpr\tads\agendamento\util\Conexao.java",
    "src\main\webapp\WEB-INF\web.xml",
    "docs\instalacao-windows.md",
    "docs\configuracao-ambiente.md",
    "docs\seguranca-producao.md",
    "docs\validacao-commit23.md",
    "docs\revisao-qualidade.md",
    "scripts\auditar-seguranca.ps1",
    "scripts\validar-commit23.ps1"
)

foreach ($arquivo in $arquivosObrigatorios) {
    VerificarArquivo $arquivo
}

[xml]$pom = Get-Content -LiteralPath "pom.xml" -Raw

$ns = New-Object System.Xml.XmlNamespaceManager($pom.NameTable)
$ns.AddNamespace("m", "http://maven.apache.org/POM/4.0.0")

$artefato = $pom.SelectSingleNode(
    "/m:project/m:artifactId", $ns)

$empacotamento = $pom.SelectSingleNode(
    "/m:project/m:packaging", $ns)

$java = $pom.SelectSingleNode(
    "/m:project/m:properties/m:maven.compiler.release", $ns)

$nomeWar = $pom.SelectSingleNode(
    "/m:project/m:build/m:finalName", $ns)

Confirmar `
    ($null -ne $artefato -and
        $artefato.InnerText -eq "agendamento-reuniao") `
    "ArtifactId Maven correto"

Confirmar `
    ($null -ne $empacotamento -and
        $empacotamento.InnerText -eq "war") `
    "Empacotamento WAR configurado"

Confirmar `
    ($null -ne $java -and $java.InnerText -eq "17") `
    "Java 17 configurado"

Confirmar `
    ($null -ne $nomeWar -and
        $nomeWar.InnerText -eq "agendamento-reuniao") `
    "Nome final do WAR correto"

$arquivosGit = @(git ls-files --cached)

if ($LASTEXITCODE -ne 0) {
    throw "Falha ao consultar arquivos versionados."
}

Confirmar ($arquivosGit.Count -gt 0) `
    "Lista de arquivos versionados disponivel"

$proibidos = @(
    $arquivosGit | Where-Object {
        $nome = $_ -replace '\\', '/'
        $base = Split-Path $nome -Leaf

        $nome -match '(^|/)target/' -or
        $base -match '^(?i:.*\.(class|war|log|bak|dump|p12|pfx|jks|pem|key|keystore|kdbx|sqlite|sqlite3|db))$' -or
        $base -match '^(?i:\.env(?:\..*)?)$'
    }
)

if ($proibidos.Count -gt 0) {
    Write-Host "Arquivos potencialmente sensiveis versionados:" -ForegroundColor Red

    $proibidos | ForEach-Object {
        Write-Host " - $_"
    }

    throw "Revise esses arquivos antes do commit."
}

Write-Host "OK: nenhum artefato ou segredo comum versionado." -ForegroundColor Green

foreach ($exemplo in @(
    "target/teste.class",
    ".env",
    ".env.local",
    "config/certificado.p12",
    "config/chave.key",
    "backup.sql.gz"
)) {
    & git check-ignore -q -- $exemplo

    Confirmar `
        ($LASTEXITCODE -eq 0) `
        "Ignorado pelo Git: $exemplo"
}

$extensoesTexto = @(
    ".java", ".jsp", ".js", ".css",
    ".xml", ".properties", ".yml", ".yaml",
    ".json", ".ps1", ".sql", ".md", ".txt"
)

$cabecalhoChave = '-----BEGIN '
$rodapeChave = 'PRIVATE KEY-----'

$assinaturas = @(
    ($cabecalhoChave + '.*' + $rodapeChave),
    '\bAKIA[0-9A-Z]{16}\b',
    '\bghp_[A-Za-z0-9]{36,}\b',
    '\bgithub_pat_[A-Za-z0-9_]{40,}\b',
    '\bsk-proj-[A-Za-z0-9_-]{20,}\b'
)

$possiveisSegredos = @()

foreach ($arquivo in $arquivosGit) {
    $extensao = [System.IO.Path]::GetExtension($arquivo)

    if ($extensoesTexto -notcontains $extensao) {
        continue
    }

    if (-not (Test-Path -LiteralPath $arquivo -PathType Leaf)) {
        continue
    }

    $conteudo = [System.IO.File]::ReadAllText(
        (Resolve-Path -LiteralPath $arquivo).Path
    )

    foreach ($assinatura in $assinaturas) {
        if ($conteudo -match $assinatura) {
            $possiveisSegredos += $arquivo
            break
        }
    }
}

if ($possiveisSegredos.Count -gt 0) {
    Write-Host "Possiveis credenciais encontradas:" -ForegroundColor Red

    $possiveisSegredos | Sort-Object -Unique |
        ForEach-Object { Write-Host " - $_" }

    throw "Revise os arquivos. Nao publique credenciais."
}

Write-Host "OK: nenhuma assinatura conhecida de segredo encontrada." `
    -ForegroundColor Green

& git diff --check

if ($LASTEXITCODE -ne 0) {
    throw "Problemas de espacos em arquivos modificados."
}

& git diff --cached --check

if ($LASTEXITCODE -ne 0) {
    throw "Problemas de espacos em arquivos preparados."
}

Write-Host ""
Write-Host "AUDITORIA ESTATICA CONCLUIDA!" -ForegroundColor Green
Write-Host "A revisao nao substitui uma auditoria completa de seguranca."