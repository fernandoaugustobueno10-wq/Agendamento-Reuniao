# Guia de instalação — Windows 11

## 1. Objetivo

Este documento explica como preparar e executar o sistema
Agendamento de Reuniões em um computador Windows.

A aplicação utiliza Java 17, Maven, JSP, Jakarta Servlet 6,
JDBC, MySQL 8 e Apache Tomcat 10.1.

O ambiente descrito é destinado ao desenvolvimento local.

## 2. Pré-requisitos

Instale:

- JDK 17
- Apache Maven
- MySQL Server 8
- MySQL Workbench
- Apache Tomcat 10.1
- Git
- VS Code ou outra IDE Java

Confira no PowerShell:

```powershell
java -version
mvn -version
git --version
```

O compilador deve utilizar o JDK 17.

O MySQL deve estar acessível em `localhost:3306`,
conforme a implementação atual de `Conexao.java`.

## 3. Abrir o projeto

No ambiente local utilizado durante o desenvolvimento:

```powershell
cd "$env:USERPROFILE\OneDrive - ufpr.br\Área de Trabalho\Agendamento-Reuniao-Fernando"
code .
```

Para uma instalação nova, clone o repositório:

```powershell
git clone https://github.com/fernandoaugustobueno10-wq/Agendamento-Reuniao.git
cd Agendamento-Reuniao
```

Os comandos seguintes devem ser executados na pasta
que contém `pom.xml`.

## 4. Criar o banco de dados

No MySQL Workbench, abra:

`banco/schema.sql`

Execute esse arquivo em uma instalação nova.

O script deve criar o banco `agendamento_reunioes`
e as tabelas:

- reuniao
- horario
- participante
- disponibilidade
- reuniao_finalizacao

Valide com:

```sql
USE agendamento_reunioes;
SHOW TABLES;

SHOW CREATE TABLE disponibilidade;
```

A restrição da coluna `resposta` deve permitir os valores
`SIM`, `TALVEZ` e `NAO`.

Em bancos previamente criados, verifique a estrutura
antes de executar uma alteração. O histórico do projeto
inclui uma correção da restrição de disponibilidade.

Não execute novamente uma migração já aplicada.
Não apague nem recrie o banco principal durante a
instalação de uma nova versão da aplicação.

## 5. Configurar as variáveis de ambiente

No PowerShell que iniciará o Tomcat:

```powershell
$env:DB_USER = "root"
$env:DB_NAME = "agendamento_reunioes"

$senha = Read-Host "Senha MySQL" -AsSecureString
$env:DB_PASSWORD = [System.Net.NetworkCredential]::new(
    "", $senha
).Password

Remove-Variable senha

$env:EMAIL_MODE = "console"
```

A conta `root` é mencionada apenas para reproduzir o
ambiente local já utilizado no desenvolvimento.

Para ambientes compartilhados ou de produção,
crie um usuário MySQL próprio com privilégios mínimos.

Consulte `docs/configuracao-ambiente.md`.

## 6. Compilar a aplicação

Execute:

```powershell
mvn clean package
```

O Maven deve informar `BUILD SUCCESS`.

O arquivo WAR gerado fica em:

`target/agendamento-reuniao.war`

## 7. Executar no Tomcat

O ambiente local utilizado no projeto possui o Tomcat em:

`%LOCALAPPDATA%\Tomcat\apache-tomcat-10.1.62`

No PowerShell, depois de configurar as variáveis:

```powershell
$tomcat = Join-Path $env:LOCALAPPDATA "Tomcat\apache-tomcat-10.1.62"

$env:CATALINA_HOME = $tomcat
$env:JAVA_HOME = "C:\Program Files\Java\jdk-17"
$env:JRE_HOME = $env:JAVA_HOME

Copy-Item `
    ".\target\agendamento-reuniao.war" `
    (Join-Path $tomcat "webapps\agendamento-reuniao.war")

& (Join-Path $tomcat "bin\startup.bat")
```

O comando acima é para uma instalação ainda não
implantada. Se o Tomcat estiver executando uma versão
anterior, desligue-o primeiro, faça backup do WAR antigo
e substitua a implantação com o servidor parado.

Caso o Tomcat seja iniciado como serviço Windows,
configure as variáveis no ambiente desse serviço.

## 8. Acessar o sistema

Página inicial:

`http://localhost:8080/agendamento-reuniao/`

Cadastro:

`http://localhost:8080/agendamento-reuniao/reunioes/nova`

Gerenciamento administrativo:

`http://localhost:8080/agendamento-reuniao/reunioes/convidados`

Disponibilidade do participante:

`http://localhost:8080/agendamento-reuniao/reunioes/disponibilidade`

Resultados:

`http://localhost:8080/agendamento-reuniao/reunioes/resultado`

Finalização:

`http://localhost:8080/agendamento-reuniao/reunioes/finalizar`

Exclusão:

`http://localhost:8080/agendamento-reuniao/reunioes/excluir`

As páginas administrativas exigem uma sessão de
administrador autenticada pelo token administrativo.

A página de disponibilidade exige o acesso individual
do participante.

## 9. Testar o projeto

Testes unitários:

```powershell
mvn clean test
```

Para integração, primeiro crie o banco separado
`agendamento_reunioes_test` com `banco/schema_teste.sql`.

Configure `DB_NAME` para esse banco exclusivamente
no terminal que executará os testes:

```powershell
$env:DB_NAME = "agendamento_reunioes_test"

mvn clean verify -Pintegracao
```

Depois restaure o banco principal no terminal:

```powershell
$env:DB_NAME = "agendamento_reunioes"
```

ATENÇÃO: os testes de integração criam e removem
registros temporários. Nunca execute esses testes
contra o banco principal.

Mais detalhes estão em `docs/testes.md`.

## 10. Validar o ambiente

Execute:

```powershell
.\scripts\verificar-ambiente.ps1
```

O verificador confere arquivos essenciais,
configuração básica e disponibilidade das ferramentas.

Ele não imprime senhas ou tokens.

## 11. Publicação

O ambiente HTTP local não deve ser exposto diretamente
na internet como se fosse um ambiente de produção.

Antes de publicar, configure HTTPS, cookies seguros,
usuário MySQL restrito, proteção contra tentativas
repetidas de acesso, backup e monitoramento seguro.

Consulte `docs/configuracao-ambiente.md` e
`docs/solucao-de-problemas.md`.