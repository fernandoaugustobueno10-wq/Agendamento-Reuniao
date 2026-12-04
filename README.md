
# Agendamento de Reuniões

**Sistema web em Java para organizar reuniões a partir da disponibilidade dos participantes.**

O proponente cadastra uma reunião, define possíveis datas e horários e convida outras pessoas. Cada participante registra sua disponibilidade individualmente, e o sistema organiza as respostas para apoiar a escolha do horário definitivo.

Projeto desenvolvido na disciplina de **Linguagem de Programação Orientada a Objetos II (LPOO2)**, do curso de **Tecnologia em Análise e Desenvolvimento de Sistemas da Universidade Federal do Paraná (UFPR)**.

## Funcionalidades

- **Criação de reuniões:** título, descrição, local, proponente e intervalo de datas.
- **Geração automática de horários:** por **dia**, **períodos do dia** ou **intervalos de horas**, conforme a configuração da reunião.
- **Gerenciamento de convidados:** cadastro de participantes e geração de links individuais.
- **Registro de disponibilidade:** respostas **SIM**, **TALVEZ** e **NÃO**, com possibilidade de atualização enquanto a reunião estiver aberta.
- **Apuração:** visualização e classificação dos horários conforme as respostas registradas.
- **Finalização:** escolha de um horário definitivo, com bloqueio de alterações posteriores.
- **Exclusão:** remoção de uma reunião e dos dados relacionados, mediante autorização e confirmação.
- **Convites por e-mail:** simulação local e implementação de envio SMTP configurável.

### Fluxo de utilização

```text
Criar reunião
      |
Gerar opções de horários
      |
Cadastrar convidados e compartilhar convites
      |
Participantes respondem SIM / TALVEZ / NÃO
      |
Consultar resultados
      |
Definir horário final
```

## Tecnologias

| Tecnologia | Aplicação no projeto |
| --- | --- |
| **Java 17** | Lógica de negócio e backend |
| **Jakarta Servlets + JSP/JSTL** | Requisições HTTP e páginas web |
| **JDBC + MySQL 8** | Persistência relacional |
| **Maven** | Dependências, testes e empacotamento WAR |
| **Apache Tomcat 10.1** | Execução da aplicação web |
| **JUnit 5** | Testes automatizados |
| **Jakarta Mail / Angus Mail** | Integração de e-mail SMTP |
| **Git + GitHub** | Versionamento e colaboração |

## Arquitetura

O projeto separa responsabilidades entre interface, controle das requisições, regras de negócio e persistência.

```text
Navegador
   |
   v
JSP (interface)
   |
   v
Servlets (requisições HTTP)
   |
   v
Services (validações e regras de negócio)
   |
   v
DAOs JDBC (consultas parametrizadas)
   |
   v
MySQL (armazenamento)
```

As classes em `model` representam os objetos do domínio; `util/Conexao.java` gerencia a abertura das conexões JDBC. A persistência usa **PreparedStatement**, e operações relacionadas utilizam **transações** para preservar a consistência dos dados.

### Estrutura principal

```text
banco/                       Scripts SQL
src/main/java/br/ufpr/tads/agendamento/
  model/                     Entidades e enumerações
  dao/                       Interfaces e implementações JDBC
  service/                   Regras de negócio
  servlet/                   Controladores HTTP
  security/                  Recursos de segurança
  util/                      Conexão e utilitários
src/main/webapp/             JSP, CSS, JavaScript e configuração web
src/test/java/               Testes automatizados
docs/                        Documentação técnica
scripts/                     Verificações e validações
pom.xml                      Configuração Maven
```

## Qualidade e segurança

A implementação contempla validação de entradas no backend, consultas SQL parametrizadas, separação entre tokens individuais e administrativos, controle de sessão e proteção CSRF em operações sensíveis. Também utiliza transações e verificações de integridade para evitar operações inconsistentes.

As credenciais do MySQL e do SMTP são obtidas de **variáveis de ambiente**, sem necessidade de colocá-las no código-fonte. O ambiente `production` possui regras adicionais de configuração, descritas em [`docs/seguranca-producao.md`](docs/seguranca-producao.md).

> **Nota:** as verificações locais não equivalem a uma auditoria de segurança de produção. Uma publicação pública exige configuração adequada de HTTPS, banco de dados, certificados, permissões e proteção dos tokens.

## Testes

Na última validação local, o projeto apresentou **39 testes unitários aprovados, sem falhas ou erros**, com **BUILD SUCCESS** e geração do arquivo WAR.

```powershell
mvn clean test
mvn clean package
```

Há também testes de integração e concorrência, que devem utilizar **exclusivamente** o banco `agendamento_reunioes_test`. As instruções estão em [`docs/validacao-commit23.md`](docs/validacao-commit23.md).

## Como executar localmente

### Pré-requisitos

- JDK 17 e Maven;
- MySQL 8, acessível em `127.0.0.1:3306`;
- Apache Tomcat 10.1;
- Git.

### 1. Clonar o projeto

```powershell
git clone https://github.com/fernandoaugustobueno10-wq/Agendamento-Reuniao.git
cd Agendamento-Reuniao
```

### 2. Preparar o banco

Execute o arquivo [`banco/schema.sql`](banco/schema.sql) no MySQL Workbench. Ele contém a estrutura do banco `agendamento_reunioes`.

### 3. Configurar o ambiente

No **mesmo PowerShell que será utilizado para iniciar o Tomcat**:

```powershell
$env:APP_ENV = "development"
$env:DB_NAME = "agendamento_reunioes"
$env:DB_USER = "root"  # Apenas para desenvolvimento local

$senha = Read-Host "Senha do MySQL" -AsSecureString
$env:DB_PASSWORD = [System.Net.NetworkCredential]::new("", $senha).Password
Remove-Variable senha

$env:EMAIL_MODE = "console"
```

O modo `console` **não envia e-mails reais**. Para uso em produção, configure um usuário de banco com permissões restritas e as demais variáveis conforme [`docs/configuracao-ambiente.md`](docs/configuracao-ambiente.md).

### 4. Compilar e implantar

```powershell
mvn clean package
```

O arquivo `target/agendamento-reuniao.war` deve ser copiado para a pasta `webapps` do Tomcat 10.1. Inicie o Tomcat no ambiente configurado no passo anterior.

Abra:

**http://localhost:8080/agendamento-reuniao/reunioes/nova**

Para o procedimento detalhado de instalação e atualização do WAR, consulte [`docs/instalacao-windows.md`](docs/instalacao-windows.md).

## Documentação complementar

| Documento | Conteúdo |
| --- | --- |
| [Instalação no Windows](docs/instalacao-windows.md) | MySQL, Maven e Tomcat |
| [Configuração de ambiente](docs/configuracao-ambiente.md) | Credenciais e envio de e-mails |
| [Segurança de produção](docs/seguranca-producao.md) | Restrições e cuidados de implantação |
| [Validação do sistema](docs/validacao-commit23.md) | Testes automatizados e fluxo manual |
| [Revisão de qualidade](docs/revisao-qualidade.md) | Organização e auditoria do repositório |
| [Roteiro de apresentação](docs/roteiro-apresentacao.md) | Explicação técnica das funcionalidades |

## Autores

- **Fernando Augusto Bueno Canquerini** — GRR20254201
- **Matheus Gabriel Lino e Silva** — GRR20251192

Desenvolvido como projeto acadêmico na **UFPR — Tecnologia em Análise e Desenvolvimento de Sistemas**.
