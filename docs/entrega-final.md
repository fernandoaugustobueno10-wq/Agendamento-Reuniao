
# Entrega final — Agendamento de Reuniões

## 1. Identificação

Projeto: Agendamento de Reuniões

Disciplina: Linguagem de Programação Orientada a Objetos II (LPOO2)

Instituição: Universidade Federal do Paraná (UFPR)

Integrantes:

- Fernando Augusto Bueno Canquerini — GRR20254201
- Matheus Gabriel Lino e Silva — GRR20251192

Repositório:
https://github.com/fernandoaugustobueno10-wq/Agendamento-Reuniao

## 2. Objetivo

Desenvolver uma aplicação web que permita organizar
reuniões e identificar os horários mais adequados
com base nas disponibilidades dos participantes.

O proponente cadastra a reunião, adiciona convidados
e acompanha as respostas para selecionar o horário final.

## 3. Funcionalidades

- Criação de reuniões com informações do proponente
- Geração de horários por DIA, PERIODOS ou HORAS
- Cadastro de convidados
- Tokens individuais de acesso
- Disponibilidades SIM, TALVEZ e NAO
- Atualização de respostas
- Apuração e classificação dos horários
- Gerenciamento administrativo
- Finalização com horário definitivo
- Bloqueio de alterações após a finalização
- Exclusão de reuniões e registros relacionados
- Simulação de convites em modo console
- Suporte a SMTP mediante configuração válida

A consulta de resultados aceita sessão administrativa autorizada
ou token público válido. O acesso por token público é apenas
para leitura dos resultados; a finalização e as alterações
continuam restritas à sessão administrativa.

## 4. Arquitetura

O sistema utiliza a arquitetura em camadas:

Navegador / JSP
    |
Servlets
    |
Services
    |
DAO / JDBC
    |
MySQL

Responsabilidades:

- Model: representa os objetos de domínio
- Servlet: recebe requisições e encaminha operações
- Service: executa as regras de negócio
- DAO: realiza a persistência
- Conexao: estabelece a conexão JDBC
- JSP: apresenta os dados aos usuários

A separação evita concentrar SQL e regras de negócio
nas páginas JSP.

## 5. Tecnologias

- Java 17
- Jakarta Servlet 6
- JSP e JSTL
- JDBC
- MySQL 8
- Maven
- Tomcat 10.1
- JUnit 5
- Jakarta Mail / Angus Mail
- Git e GitHub

## 6. Banco de dados

O banco principal é `agendamento_reunioes`.

O projeto inclui:

- `banco/schema.sql`
- `banco/schema_teste.sql`

Tabelas principais:

- reuniao
- horario
- participante
- disponibilidade
- reuniao_finalizacao

O banco `agendamento_reunioes_test` é reservado
exclusivamente aos testes de integração.

## 7. Execução local

Pré-requisitos:

- JDK 17
- Maven
- MySQL 8 em 127.0.0.1:3306
- Tomcat 10.1

Configure as variáveis DB_USER, DB_PASSWORD e DB_NAME
no ambiente que iniciará o Tomcat.

O modo console pode ser ativado por:

```powershell
$env:APP_ENV = "development"
$env:DB_NAME = "agendamento_reunioes"
$env:EMAIL_MODE = "console"
```

Compile:

```powershell
mvn clean package
```

O WAR gerado é:

`target/agendamento-reuniao.war`

Implante o WAR no Tomcat e acesse:

http://localhost:8080/agendamento-reuniao/

Instruções detalhadas:
`docs/instalacao-windows.md`

## 8. Validação

O projeto possui testes unitários, de integração,
concorrência, segurança e verificação de rotas.

Execute:

```powershell
mvn clean test
mvn clean package
```

Para os testes de integração, utilize somente
o banco de testes.

Documentação:

- `docs/testes.md`
- `docs/validacao-commit23.md`
- `docs/revisao-qualidade.md`

Para a conferência final:

```powershell
.\scripts\validar-entrega-final.ps1
```

## 9. Segurança

A aplicação utiliza:

- Consultas SQL parametrizadas
- Validação de dados no backend
- Tokens de acesso com permissões diferentes
- Sessões administrativas
- Proteções CSRF em operações sensíveis
- Cabeçalhos HTTP de segurança
- Transações de banco de dados
- Regras específicas para APP_ENV=production
- Credenciais obtidas de variáveis de ambiente

O token administrativo deve permanecer secreto.

O modo console não realiza entrega real de e-mails.
O funcionamento SMTP real depende de configuração
adequada e não deve ser presumido como testado.

A aprovação dos testes locais não torna a aplicação
automaticamente pronta para implantação pública.

## 10. Entrega

O código-fonte deve ser entregue pelo repositório
GitHub ou por um ZIP exportado de um commit aprovado.

Não incluir:

- .git
- target
- Arquivos WAR ou CLASS compilados
- Senhas ou tokens reais
- Backups de banco de dados
- Chaves privadas ou certificados secretos

O histórico real dos commits pode ser conferido por:

```powershell
git log --reverse --date=short --oneline
```

A quantidade efetiva de commits deve ser obtida
do Git, não presumida pela numeração do roteiro.

## 11. Considerações finais

O projeto aplica conceitos de orientação a objetos,
persistência relacional, separação de responsabilidades,
validação, transações e testes automatizados.

A finalidade acadêmica é demonstrar a integração
entre interface web Java, regras de negócio e
armazenamento consistente das disponibilidades.
