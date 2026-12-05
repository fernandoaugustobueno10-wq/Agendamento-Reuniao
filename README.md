
# 📅 Agendamento de Reuniões

**Sistema web desenvolvido em Java para organizar reuniões a partir da disponibilidade dos participantes.**

O proponente cadastra uma reunião, define possíveis datas e horários e convida outras pessoas. Cada participante registra sua disponibilidade individualmente, e o sistema organiza as respostas para apoiar a escolha do horário definitivo.

Projeto desenvolvido na disciplina de **Linguagem de Programação Orientada a Objetos II (LPOO2)**, do curso de **Tecnologia em Análise e Desenvolvimento de Sistemas da Universidade Federal do Paraná (UFPR)**.

---

## 🚀 Funcionalidades

- **Criação de reuniões:** cadastro de título, descrição, local, proponente e intervalo de datas.
- **Geração automática de horários:** organização por dia, períodos do dia ou intervalos de horas, conforme a configuração da reunião.
- **Gerenciamento de convidados:** cadastro de participantes e geração de links individuais.
- **Registro de disponibilidade:** respostas SIM, TALVEZ e NÃO, com possibilidade de atualização enquanto a reunião estiver aberta.
- **Apuração dos resultados:** visualização e classificação dos horários conforme as respostas registradas.
- **Finalização da reunião:** escolha do horário definitivo, com bloqueio de alterações posteriores.
- **Exclusão de reuniões:** remoção de uma reunião e dos registros relacionados, mediante autorização e confirmação.
- **Convites por e-mail:** simulação de envio no ambiente local e implementação de envio SMTP configurável.
- **Controle de acesso:** utilização de tokens públicos, tokens administrativos e sessões.
- **Consulta pública de resultados:** visualização dos resultados mediante token público válido, sem acesso às operações administrativas.

---

## 🔄 Fluxo de utilização

```text
Criar reunião
      |
      v
Gerar opções de horários
      |
      v
Cadastrar convidados
      |
      v
Compartilhar os convites
      |
      v
Participantes registram
SIM / TALVEZ / NÃO
      |
      v
Consultar os resultados
      |
      v
Escolher o horário definitivo
      |
      v
Finalizar a reunião
```

O sistema permite acompanhar as disponibilidades registradas e comparar os horários antes da definição final.

Após a finalização, novas alterações são bloqueadas conforme as regras de negócio implementadas.

---

## 🖥️ Demonstração do sistema

### 1. Criação de reuniões

O proponente informa os dados da reunião, define o intervalo de datas e escolhe como os horários serão organizados.

O sistema utiliza essas informações para gerar automaticamente as opções de horários.

![Criação de reunião](docs/imagens/01-criacao-reuniao.png)

### 2. Reunião criada com sucesso

Após o cadastro, o sistema apresenta a confirmação da reunião criada e as informações necessárias para acessar suas funcionalidades.

A reunião recebe identificadores de acesso para gerenciamento e participação.

![Reunião criada com sucesso](docs/imagens/02-reuniao-criada.png)

### 3. Gerenciamento de convidados

O proponente pode cadastrar participantes, organizar os convidados e acompanhar o gerenciamento da reunião.

As operações administrativas exigem autenticação por token e sessão autorizada.

![Gerenciamento de convidados](docs/imagens/03-gerenciamento-convidados.png)

### 4. Registro de disponibilidade

Cada participante acessa sua página individual e informa sua disponibilidade para os horários propostos.

As respostas disponíveis são:

- **SIM:** o participante pode comparecer.
- **TALVEZ:** o participante possui disponibilidade incerta.
- **NÃO:** o participante não pode comparecer.

Enquanto a reunião estiver aberta, o participante pode atualizar suas respostas.

![Registro de disponibilidade](docs/imagens/04-disponibilidade.png)

### 5. Resultados e classificação

O sistema reúne as disponibilidades registradas e apresenta os horários classificados conforme as respostas dos participantes.

A análise considera a quantidade de respostas SIM e, em caso de empate, as respostas TALVEZ, conforme a regra implementada.

Também são apresentadas as respostas NÃO e os participantes que ainda não registraram disponibilidade.

![Resultados da reunião](docs/imagens/05-resultados.png)

### 6. Finalização da reunião

Após analisar os resultados, o administrador escolhe o horário definitivo da reunião.

A finalização encerra o processo de escolha e impede novas alterações nas disponibilidades.

![Finalização da reunião](docs/imagens/06-finalizacao.png)

---

## 🛠️ Tecnologias utilizadas

| Tecnologia | Aplicação no projeto |
| --- | --- |
| **Java 17** | Lógica de negócio e backend |
| **Jakarta Servlets** | Processamento de requisições HTTP |
| **JSP e JSTL** | Construção das páginas web |
| **HTML, CSS e JavaScript** | Interface e interatividade |
| **JDBC** | Comunicação com o banco de dados |
| **MySQL 8** | Persistência relacional |
| **Maven** | Dependências, testes e empacotamento WAR |
| **Apache Tomcat 10.1** | Execução da aplicação web |
| **JUnit 5** | Testes automatizados |
| **Jakarta Mail / Angus Mail** | Integração SMTP |
| **Git e GitHub** | Versionamento e colaboração |
| **GitHub Actions** | Integração contínua |

---

## 🏗️ Arquitetura do sistema

O projeto utiliza uma **arquitetura em camadas**, separando responsabilidades entre apresentação, controle de requisições, regras de negócio e persistência.

```text
         Navegador
             |
             v
       JSP / HTML / CSS
             |
             v
          Servlets
             |
             v
          Services
             |
             v
        DAO / JDBC
             |
             v
           MySQL
```

### Camada de apresentação

Responsável pela interface utilizada pelos participantes e administradores.

As páginas JSP apresentam os formulários, as informações das reuniões, os horários e os resultados.

### Camada de controle

Os Servlets recebem as requisições HTTP, identificam a operação solicitada e encaminham o processamento para os serviços correspondentes.

Também participam do controle de sessão, autenticação e validação das requisições.

### Camada de serviço

As classes Service concentram as principais regras de negócio.

Entre suas responsabilidades estão:

- Criação e validação de reuniões.
- Geração de horários.
- Cadastro de participantes.
- Registro de disponibilidades.
- Classificação dos resultados.
- Finalização e exclusão de reuniões.
- Verificação de regras e restrições.

### Camada de persistência

A camada DAO é responsável pela comunicação com o MySQL.

O projeto utiliza JDBC e consultas parametrizadas com `PreparedStatement`.

As operações relacionadas podem compartilhar conexões e utilizar transações para preservar a consistência dos registros.

### Camada de modelo

As classes Model representam as entidades e os conceitos utilizados pelo sistema.

Entre elas:

- `Reuniao`
- `Participante`
- `Horario`
- `Disponibilidade`
- `ResultadoHorario`

---

## 📁 Estrutura principal do projeto

```text
Agendamento-Reuniao/
|
|-- banco/
|   |-- schema.sql
|   |-- schema_teste.sql
|
|-- src/
|   |-- main/
|   |   |-- java/
|   |   |   `-- br/ufpr/tads/agendamento/
|   |   |       |-- model/
|   |   |       |-- dao/
|   |   |       |-- service/
|   |   |       |-- servlet/
|   |   |       |-- security/
|   |   |       `-- util/
|   |   |
|   |   `-- webapp/
|   |       |-- WEB-INF/
|   |       |   `-- views/
|   |       `-- assets/
|   |
|   `-- test/
|       `-- java/
|
|-- docs/
|   |-- imagens/
|   |   |-- 01-criacao-reuniao.png
|   |   |-- 02-reuniao-criada.png
|   |   |-- 03-gerenciamento-convidados.png
|   |   |-- 04-disponibilidade.png
|   |   |-- 05-resultados.png
|   |   `-- 06-finalizacao.png
|   |
|   |-- instalacao-windows.md
|   |-- configuracao-ambiente.md
|   |-- seguranca-producao.md
|   |-- validacao-commit23.md
|   `-- revisao-qualidade.md
|
|-- scripts/
|
|-- .github/
|   `-- workflows/
|       `-- java-ci.yml
|
|-- pom.xml
`-- README.md
```

---

## 🗄️ Banco de dados

O sistema utiliza o **MySQL 8** para armazenar as informações das reuniões e disponibilidades.

O banco principal é:

`agendamento_reunioes`

As principais tabelas incluem:

| Tabela | Responsabilidade |
| --- | --- |
| `reuniao` | Armazena as reuniões cadastradas |
| `participante` | Armazena os convidados e seus dados |
| `horario` | Armazena os horários propostos |
| `disponibilidade` | Registra as respostas dos participantes |
| `reuniao_finalizacao` | Registra a definição do horário final |

O projeto também disponibiliza scripts SQL para criação e preparação das estruturas necessárias.

### Banco de testes

Os testes de integração utilizam exclusivamente:

`agendamento_reunioes_test`

Esse banco é separado do principal para permitir a execução de testes sem modificar os dados de uso normal.

---

## 🔐 Qualidade e segurança

O projeto incorpora mecanismos para reduzir riscos comuns em aplicações web.

### Consultas SQL parametrizadas

A camada de persistência utiliza `PreparedStatement`, separando os valores fornecidos pelos usuários das instruções SQL.

Essa abordagem contribui para prevenir SQL Injection.

### Validação de entradas

As informações recebidas são verificadas no backend, conforme as regras de negócio e as restrições das operações.

### Proteção CSRF

Operações sensíveis utilizam tokens associados à sessão para validar os formulários enviados.

### Controle de sessões

O gerenciamento administrativo utiliza sessões HTTP.

O sistema também implementa:

- Renovação do identificador da sessão após autenticação administrativa.
- Expiração de sessões.
- Cookies com atributo `HttpOnly`.
- Configuração `SameSite=Lax`.
- Uso de cookies `Secure` no ambiente de produção.

### Limitação de tentativas administrativas

O acesso por token administrativo possui um mecanismo de limitação de tentativas.

A implementação utiliza uma janela de 10 minutos e limita a quantidade de tentativas por origem.

Quando o limite é ultrapassado, o sistema responde com HTTP 429 e informa um período de espera.

### Separação dos tokens

O sistema utiliza tokens com finalidades diferentes:

- **Token público:** permite consultar os resultados da reunião.
- **Token administrativo:** permite autenticar o gerenciamento da reunião.
- **Token individual:** identifica o acesso do participante à sua disponibilidade.

As consultas gerais de reuniões foram ajustadas para evitar recuperar desnecessariamente os tokens armazenados no banco.

### Cabeçalhos HTTP

A aplicação configura cabeçalhos de segurança, incluindo:

- Content-Security-Policy.
- Referrer-Policy.
- X-Content-Type-Options.
- Cache-Control.

### Credenciais

As credenciais do MySQL e do SMTP são obtidas de variáveis de ambiente.

Não é necessário armazenar senhas diretamente no código-fonte.

### Observações de segurança

As melhorias implementadas reduzem riscos, mas não substituem uma auditoria completa de produção.

Os tokens existentes ainda são armazenados em formato recuperável no banco de dados.

Antes de uma implantação pública, devem ser avaliados mecanismos de proteção adicional, revogação de tokens, configuração HTTPS e permissões mínimas para o banco.

O limitador de tentativas atual utiliza memória local e não substitui uma solução compartilhada para ambientes com múltiplas instâncias.

Consulte:

[Documentação de segurança de produção](docs/seguranca-producao.md)

---

## 🧪 Testes automatizados

Na validação realizada em dezembro de 2026, o projeto apresentou:

**68 testes automatizados aprovados, sem falhas ou erros.**

| Categoria | Quantidade | Resultado |
| --- | ---: | --- |
| Testes unitários | 55 | Aprovados |
| Testes de integração | 13 | Aprovados |
| **Total** | **68** | **Aprovados** |

A execução completa terminou com:

```text
Tests run: 55, Failures: 0, Errors: 0, Skipped: 0

Tests run: 13, Failures: 0, Errors: 0, Skipped: 0

BUILD SUCCESS
```

### Testes unitários

Execute:

```powershell
mvn clean test
```

Os testes verificam funcionalidades e comportamentos das diferentes camadas do sistema.

Entre os cenários testados estão:

- Geração automática de horários.
- Validação de rotas.
- Proteção de recursos.
- Configuração de cookies.
- Limitação de tentativas de acesso.
- Regras de ambiente.
- Comportamentos dos Servlets.
- Recursos de acessibilidade.

### Testes de integração

Os testes de integração utilizam o banco `agendamento_reunioes_test`.

Primeiro, configure as variáveis de ambiente no PowerShell:

```powershell
$env:APP_ENV = "test"
$env:DB_NAME = "agendamento_reunioes_test"
$env:EMAIL_MODE = "console"

$env:DB_USER = Read-Host "Usuario do MySQL"

$credencial = Get-Credential -UserName $env:DB_USER

if ($null -eq $credencial) {
    throw "Configuracao cancelada."
}

$env:DB_PASSWORD = $credencial.GetNetworkCredential().Password
Remove-Variable credencial
```

Depois, execute:

```powershell
mvn clean verify -Pintegracao
```

Os testes de integração verificam operações reais de persistência e regras envolvendo o banco de dados.

**Importante:** utilize somente `agendamento_reunioes_test`. Esses testes podem criar e excluir registros.

### Validação funcional

O projeto também passou por verificações manuais dos principais fluxos no navegador, incluindo:

- Criação de reuniões.
- Autenticação administrativa.
- Cadastro de convidados.
- Registro de disponibilidades.
- Consulta de resultados.
- Restrições de acesso.
- Finalização de reuniões.
- Exibição e funcionamento das páginas.

As capturas apresentadas na seção de demonstração ilustram as principais etapas de utilização.

---

## ⚙️ Integração contínua — GitHub Actions

O projeto possui um workflow de integração contínua configurado no GitHub Actions.

A cada envio de alterações para a branch `main` ou abertura de um Pull Request direcionado a ela, o workflow executa:

- Preparação do ambiente com Java 17.
- Configuração do cache Maven.
- Execução dos testes padrão.
- Compilação e empacotamento da aplicação em WAR.

Comando utilizado:

```powershell
mvn -B -ntp clean package
```

Os testes de integração que dependem do MySQL são executados separadamente, em ambiente de testes configurado.

**Acompanhe as execuções:**

[GitHub Actions — Agendamento de Reuniões](https://github.com/fernandoaugustobueno10-wq/Agendamento-Reuniao/actions)

---

## 💻 Como executar localmente

### Pré-requisitos

Para executar a aplicação, é necessário ter:

- JDK 17.
- Apache Maven.
- MySQL 8.
- Apache Tomcat 10.1.
- Git.

### 1. Clonar o repositório

Abra o PowerShell:

```powershell
git clone https://github.com/fernandoaugustobueno10-wq/Agendamento-Reuniao.git

cd Agendamento-Reuniao
```

### 2. Preparar o banco de dados

Abra o MySQL Workbench.

Execute o arquivo:

`banco/schema.sql`

Esse script contém a estrutura necessária para o banco principal:

`agendamento_reunioes`

### 3. Configurar as variáveis de ambiente

No PowerShell que será utilizado para iniciar o Tomcat:

```powershell
$env:APP_ENV = "development"

$env:DB_NAME = "agendamento_reunioes"

$env:DB_USER = Read-Host "Usuario do MySQL"

$credencial = Get-Credential -UserName $env:DB_USER

if ($null -eq $credencial) {
    throw "Configuracao cancelada."
}

$env:DB_PASSWORD = $credencial.GetNetworkCredential().Password

Remove-Variable credencial

$env:EMAIL_MODE = "console"
```

O modo `console` permite testar o fluxo de convites sem realizar envios reais de e-mail.

Em ambientes de produção, utilize um usuário MySQL com permissões restritas e configure adequadamente as variáveis SMTP, TLS e HTTPS.

### 4. Compilar o projeto

Na pasta do repositório, execute:

```powershell
mvn clean package
```

Após a compilação, o Maven gera:

```text
target/agendamento-reuniao.war
```

### 5. Implantar no Tomcat

Copie o arquivo WAR gerado para a pasta `webapps` do Apache Tomcat 10.1.

Configure `JAVA_HOME` para apontar para a instalação do JDK 17.

Inicie o Tomcat utilizando o ambiente em que as variáveis do banco de dados foram configuradas.

### 6. Acessar a aplicação

Abra no navegador:

http://localhost:8080/agendamento-reuniao/reunioes/nova

O sistema estará disponível para criação de reuniões e utilização dos recursos implementados.

Para informações mais detalhadas, consulte:

[Guia de instalação no Windows](docs/instalacao-windows.md)

---

## 📖 Documentação complementar

O repositório disponibiliza documentação adicional para instalação, configuração e compreensão da implementação.

| Documento | Conteúdo |
| --- | --- |
| [Instalação no Windows](docs/instalacao-windows.md) | Configuração do ambiente e implantação no Tomcat |
| [Configuração de ambiente](docs/configuracao-ambiente.md) | Variáveis de ambiente e envio de e-mails |
| [Segurança de produção](docs/seguranca-producao.md) | Restrições e cuidados de implantação |
| [Validação do sistema](docs/validacao-commit23.md) | Procedimentos de testes e validação |
| [Revisão de qualidade](docs/revisao-qualidade.md) | Organização e verificações do projeto |
| [Roteiro de apresentação](docs/roteiro-apresentacao.md) | Explicação técnica das funcionalidades |

---

## 👨‍💻 Autores

**Fernando Augusto Bueno Canquerini**  
GRR20254201

**Matheus Gabriel Lino e Silva**  
GRR20251192

Projeto acadêmico desenvolvido na **Universidade Federal do Paraná (UFPR)**, no curso de **Tecnologia em Análise e Desenvolvimento de Sistemas (TADS)**.

---

## 📌 Considerações finais

O Sistema de Agendamento de Reuniões foi desenvolvido para aplicar conceitos de programação orientada a objetos, desenvolvimento web Java, arquitetura em camadas e persistência de dados relacionais.

O projeto também permitiu trabalhar com regras de negócio, tratamento de requisições HTTP, controle de sessões, validação de entradas, segurança da informação, testes automatizados e integração contínua.

A implementação demonstra a construção de uma aplicação web que integra interface, processamento, persistência e gerenciamento de reuniões de forma organizada.

---

**Repositório:** [Agendamento-Reuniao](https://github.com/fernandoaugustobueno10-wq/Agendamento-Reuniao)
