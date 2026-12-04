param(
    [ValidateSet("unitarios", "integracao", "http")]
    [string]$Etapa = "unitarios"
)

$ErrorActionPreference = "Stop"

$raiz = (Resolve-Path (
    Join-Path $PSScriptRoot ".."
)).Path

Set-Location -LiteralPath $raiz

function VerificarRelatorios {
    param(
        [string]$Pasta,
        [string]$Nome
    )

    if (-not (Test-Path $Pasta -PathType Container)) {
        throw "Relatorios ausentes: $Pasta"
    }

    $arquivos = @(
        Get-ChildItem -LiteralPath $Pasta `
            -Filter "TEST-*.xml" -File
    )

    if ($arquivos.Count -eq 0) {
        throw "Nenhum teste encontrado em $Pasta"
    }

    $total = 0
    $falhas = 0
    $ignorados = 0

    foreach ($arquivo in $arquivos) {
        [xml]$xml = Get-Content -LiteralPath $arquivo.FullName -Raw

        $suite = $xml.testsuite

        if ($null -eq $suite) {
            throw "Relatorio JUnit invalido: $($arquivo.Name)"
        }

        $total += [int]$suite.tests
        $falhas += [int]$suite.failures
        $falhas += [int]$suite.errors
        $ignorados += [int]$suite.skipped
    }

    $executados = $total - $ignorados

    if ($executados -lt 1 -or $falhas -gt 0) {
        throw "$Nome falhou: executados=$executados; falhas=$falhas"
    }

    Write-Host (
        "$Nome - executados: $executados; " +
        "ignorados: $ignorados; falhas: $falhas"
    ) -ForegroundColor Green
}

function VerificarWar {

    $arquivo = Join-Path $raiz "target\agendamento-reuniao.war"

    if (-not (Test-Path $arquivo -PathType Leaf)) {
        throw "Arquivo WAR nao encontrado."
    }

    Add-Type -AssemblyName System.IO.Compression.FileSystem

    $zip = [System.IO.Compression.ZipFile]::OpenRead($arquivo)

    try {
        $entradas = @(
            $zip.Entries | ForEach-Object { $_.FullName }
        )

        $necessarios = @(
            "WEB-INF/web.xml",
            "WEB-INF/classes/br/ufpr/tads/agendamento/util/Conexao.class",
            "WEB-INF/classes/br/ufpr/tads/agendamento/servlet/NovaReuniaoServlet.class",
            "WEB-INF/classes/br/ufpr/tads/agendamento/servlet/DisponibilidadeServlet.class",
            "WEB-INF/classes/br/ufpr/tads/agendamento/servlet/ResultadoServlet.class",
            "WEB-INF/classes/br/ufpr/tads/agendamento/servlet/FinalizacaoServlet.class",
            "WEB-INF/classes/br/ufpr/tads/agendamento/servlet/ExclusaoReuniaoServlet.class",
            "WEB-INF/views/erro.jsp",
            "assets/css/acessibilidade.css",
            "assets/js/acessibilidade.js"
        )

        foreach ($entrada in $necessarios) {
            if ($entradas -notcontains $entrada) {
                throw "Arquivo ausente no WAR: $entrada"
            }
        }

        Write-Host "Empacotamento WAR: OK" -ForegroundColor Green
    }
    finally {
        $zip.Dispose()
    }
}

function Requisicao {
    param(
        [string]$Caminho,
        [string]$Metodo = "GET",
        [string]$Dados = ""
    )

    $baseUrl = "http://127.0.0.1:8080/agendamento-reuniao"

    $cabecalhos = [System.IO.Path]::GetTempFileName()
    $corpo = [System.IO.Path]::GetTempFileName()

    try {
        $argumentos = @(
            "--silent",
            "--show-error",
            "--max-time", "20",
            "--noproxy", "*",
            "--request", $Metodo,
            "--dump-header", $cabecalhos,
            "--output", $corpo,
            "--write-out", "%{http_code}"
        )

        if ($Metodo -eq "POST") {
            $argumentos += @("--data", $Dados)
        }

        $resposta = & curl.exe @argumentos "$baseUrl$Caminho"

        if ($LASTEXITCODE -ne 0) {
            throw "Falha de comunicacao: $Caminho"
        }

        $codigo = 0

        if (-not [int]::TryParse(
            ([string]$resposta).Trim(),
            [ref]$codigo
        )) {
            throw "Resposta HTTP invalida: $Caminho"
        }

        return [PSCustomObject]@{
            Status = $codigo
            Headers = [System.IO.File]::ReadAllText($cabecalhos)
            Body = [System.IO.File]::ReadAllText($corpo)
        }
    }
    finally {
        Remove-Item -LiteralPath $cabecalhos -Force `
            -ErrorAction SilentlyContinue

        Remove-Item -LiteralPath $corpo -Force `
            -ErrorAction SilentlyContinue
    }
}

function VerificarStatus {
    param(
        [string]$Caminho,
        [int[]]$Aceitos,
        [string]$Metodo = "GET",
        [string]$Dados = ""
    )

    $resposta = Requisicao `
        -Caminho $Caminho `
        -Metodo $Metodo `
        -Dados $Dados

    if ($Aceitos -notcontains $resposta.Status) {
        throw (
            "$Metodo $Caminho retornou HTTP " +
            "$($resposta.Status). Esperado: $($Aceitos -join ', ')"
        )
    }

    Write-Host (
        "OK: $Metodo $Caminho - HTTP $($resposta.Status)"
    ) -ForegroundColor Green

    return $resposta
}

switch ($Etapa) {

    "unitarios" {
        & mvn clean test

        if ($LASTEXITCODE -ne 0) {
            throw "Falha no Maven."
        }

        VerificarRelatorios `
            -Pasta "target\surefire-reports" `
            -Nome "Testes unitarios"
    }

    "integracao" {

        if ($env:DB_NAME -cne "agendamento_reunioes_test") {
            throw "DB_NAME deve ser agendamento_reunioes_test."
        }

        if ($env:APP_ENV -eq "production") {
            throw "Testes destrutivos proibidos em producao."
        }

        if ([string]::IsNullOrWhiteSpace($env:DB_USER) -or
            [string]::IsNullOrEmpty($env:DB_PASSWORD)) {
            throw "Configure DB_USER e DB_PASSWORD."
        }

        $fonteConexao = Get-Content `
            "src\main\java\br\ufpr\tads\agendamento\util\Conexao.java" `
            -Raw

        if (-not $fonteConexao.Contains(
            'System.getenv("DB_NAME")'
        )) {
            throw "Conexao JDBC nao utiliza DB_NAME."
        }

        & mvn clean verify -Pintegracao

        if ($LASTEXITCODE -ne 0) {
            throw "Falha nos testes de integracao."
        }

        VerificarRelatorios `
            -Pasta "target\surefire-reports" `
            -Nome "Testes unitarios"

        VerificarRelatorios `
            -Pasta "target\failsafe-reports" `
            -Nome "Testes de integracao"

        VerificarWar
    }

    "http" {

        if (-not (Get-Command curl.exe -ErrorAction SilentlyContinue)) {
            throw "curl.exe nao encontrado."
        }

        $nova = VerificarStatus `
            -Caminho "/reunioes/nova" `
            -Aceitos @(200)

        $convidados = VerificarStatus `
            -Caminho "/reunioes/convidados" `
            -Aceitos @(200)

        $erro = VerificarStatus `
            -Caminho "/reunioes/pagina-inexistente-commit23" `
            -Aceitos @(404)

        $acessibilidadeCss = VerificarStatus `
            -Caminho "/assets/css/acessibilidade.css" `
            -Aceitos @(200)

        $acessibilidadeJs = VerificarStatus `
            -Caminho "/assets/js/acessibilidade.js" `
            -Aceitos @(200)

        foreach ($caminho in @(
            "/reunioes/resultado",
            "/reunioes/finalizar",
            "/reunioes/excluir",
            "/reunioes/enviar-convites"
        )) {
            $null = VerificarStatus `
                -Caminho $caminho `
                -Aceitos @(302, 303)
        }

        foreach ($caminho in @(
            "/reunioes/excluir",
            "/reunioes/enviar-convites"
        )) {
            $null = VerificarStatus `
                -Caminho $caminho `
                -Metodo "POST" `
                -Dados "confirmacao=EXCLUIR" `
                -Aceitos @(403)
        }

        foreach ($cabecalho in @(
            "X-Content-Type-Options",
            "X-Frame-Options",
            "Referrer-Policy",
            "Content-Security-Policy",
            "Cache-Control"
        )) {
            $padrao = "(?im)^" +
                [regex]::Escape($cabecalho) +
                ":\s*\S+"

            if ($nova.Headers -notmatch $padrao) {
                throw "Cabecalho ausente: $cabecalho"
            }
        }

        if ($nova.Headers -notmatch
            '(?im)^Cache-Control:\s*.*no-store') {
            throw "Cache no-store nao configurado."
        }

        if ($erro.Body -match
            '(?i)java\.lang\.\w+Exception|SQLException|org\.apache\.catalina\.|at br\.ufpr\.') {
            throw "Possivel stack trace exposta na pagina de erro."
        }

        Write-Host (
            "Rotas publicas, restritas e cabecalhos HTTP: OK"
        ) -ForegroundColor Green
    }
}

Write-Host ""
Write-Host "ETAPA $Etapa CONCLUIDA!" -ForegroundColor Green