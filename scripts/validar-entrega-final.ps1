$ErrorActionPreference = "Stop"

$raiz = (Resolve-Path (
    Join-Path $PSScriptRoot ".."
)).Path

Set-Location -LiteralPath $raiz

Write-Host ""
Write-Host "VALIDACAO FINAL - AGENDAMENTO DE REUNIOES" `
    -ForegroundColor Cyan

function Confirmar {
    param(
        [bool]$Condicao,
        [string]$Mensagem
    )

    if (-not $Condicao) {
        throw "FALHA: $Mensagem"
    }

    Write-Host "OK: $Mensagem" -ForegroundColor Green
}

$arquivos = @(
    "pom.xml",
    "README.md",
    ".gitignore",
    "banco\schema.sql",
    "banco\schema_teste.sql",
    "docs\entrega-final.md",
    "docs\roteiro-apresentacao.md",
    "docs\instalacao-windows.md",
    "docs\seguranca-producao.md",
    "docs\validacao-commit23.md",
    "docs\revisao-qualidade.md",
    "src\main\webapp\WEB-INF\web.xml",
    "src\main\java\br\ufpr\tads\agendamento\util\Conexao.java",
    "src\main\java\br\ufpr\tads\agendamento\dao\jdbc\ReuniaoDAOImpl.java",
    "src\main\java\br\ufpr\tads\agendamento\service\ReuniaoService.java",
    "src\main\java\br\ufpr\tads\agendamento\service\GeradorHorarios.java",
    "src\main\java\br\ufpr\tads\agendamento\servlet\NovaReuniaoServlet.java",
    "src\main\webapp\WEB-INF\views\nova-reuniao.jsp",
    "src\main\webapp\WEB-INF\views\resultado.jsp",
    "scripts\auditar-repositorio.ps1",
    "scripts\auditar-seguranca.ps1",
    "scripts\validar-commit23.ps1"
)

foreach ($arquivo in $arquivos) {
    Confirmar `
        -Condicao (Test-Path -LiteralPath $arquivo -PathType Leaf) `
        -Mensagem "Arquivo: $arquivo"
}

[xml]$pom = Get-Content "pom.xml" -Raw

$ns = New-Object System.Xml.XmlNamespaceManager($pom.NameTable)
$ns.AddNamespace("m", "http://maven.apache.org/POM/4.0.0")

$artefato = $pom.SelectSingleNode(
    "/m:project/m:artifactId", $ns)

$empacotamento = $pom.SelectSingleNode(
    "/m:project/m:packaging", $ns)

$finalName = $pom.SelectSingleNode(
    "/m:project/m:build/m:finalName", $ns)

Confirmar `
    -Condicao ($null -ne $artefato -and
        $artefato.InnerText -eq "agendamento-reuniao") `
    -Mensagem "Projeto Maven correto"

Confirmar `
    -Condicao ($null -ne $empacotamento -and
        $empacotamento.InnerText -eq "war") `
    -Mensagem "Empacotamento WAR"

Confirmar `
    -Condicao ($null -ne $finalName -and
        $finalName.InnerText -eq "agendamento-reuniao") `
    -Mensagem "Nome final do WAR"

& git check-ignore -q -- ".env"

Confirmar `
    -Condicao ($LASTEXITCODE -eq 0) `
    -Mensagem "Arquivo .env ignorado pelo Git"

& ".\scripts\auditar-repositorio.ps1"

if (-not $?) {
    throw "Auditoria do repositorio falhou."
}

& ".\scripts\auditar-seguranca.ps1"

if (-not $?) {
    throw "Auditoria de seguranca falhou."
}

Write-Host ""
Write-Host "EXECUTANDO TESTES E COMPILACAO..." -ForegroundColor Cyan

$env:APP_ENV = "development"

& mvn clean package

if ($LASTEXITCODE -ne 0) {
    throw "Maven falhou. Nao finalize a entrega."
}

$relatorios = @(
    Get-ChildItem `
        "target\surefire-reports" `
        -Filter "TEST-*.xml" `
        -File `
        -ErrorAction SilentlyContinue
)

Confirmar `
    -Condicao ($relatorios.Count -gt 0) `
    -Mensagem "Relatorios de testes presentes"

$total = 0
$falhas = 0

foreach ($arquivo in $relatorios) {
    [xml]$xml = Get-Content $arquivo.FullName -Raw
    $suite = $xml.DocumentElement

    if ($suite.LocalName -ne "testsuite") {
        throw "Relatorio de testes invalido: $($arquivo.Name)"
    }

    $total += [int]$suite.GetAttribute("tests")
    $falhas += [int]$suite.GetAttribute("failures")
    $falhas += [int]$suite.GetAttribute("errors")
}

Confirmar `
    -Condicao ($total -gt 0 -and $falhas -eq 0) `
    -Mensagem "Testes: $total; falhas: $falhas"

$warPath = "target\agendamento-reuniao.war"

Confirmar `
    -Condicao (Test-Path $warPath -PathType Leaf) `
    -Mensagem "WAR gerado"

Add-Type -AssemblyName System.IO.Compression.FileSystem

$zip = [System.IO.Compression.ZipFile]::OpenRead(
    (Resolve-Path $warPath).Path
)

try {
    $entradas = @(
        $zip.Entries | ForEach-Object { $_.FullName }
    )

    foreach ($entrada in @(
        "WEB-INF/web.xml",
        "WEB-INF/classes/br/ufpr/tads/agendamento/util/Conexao.class",
        "WEB-INF/classes/br/ufpr/tads/agendamento/dao/jdbc/ReuniaoDAOImpl.class",
        "WEB-INF/classes/br/ufpr/tads/agendamento/servlet/NovaReuniaoServlet.class",
        "WEB-INF/views/nova-reuniao.jsp",
        "WEB-INF/views/resultado.jsp"
    )) {
        Confirmar `
            -Condicao ($entradas -contains $entrada) `
            -Mensagem "WAR: $entrada"
    }
}
finally {
    $zip.Dispose()
}

& git diff --check

if ($LASTEXITCODE -ne 0) {
    throw "Problemas no diff Git."
}

& git diff --cached --check

if ($LASTEXITCODE -ne 0) {
    throw "Problemas nos arquivos preparados."
}

Write-Host ""
Write-Host "ENTREGA FINAL VALIDADA COM SUCESSO!" `
    -ForegroundColor Green

Write-Host "A validacao nao executa testes de integracao destrutivos."
Write-Host "Para integracao, utilize o banco de testes do Commit 23."