# Testes automatizados

## Objetivo

Executar testes de regressão para o sistema de agendamento de reuniões.

## Pré-requisitos

- Java 17
- Maven
- MySQL 8 para os testes de integração

## Testes unitários

Executar:

    mvn clean test

Os testes unitários não precisam de conexão com o banco de dados.

## Banco de testes

O banco principal é `agendamento_reunioes`.

Os testes de integração devem usar exclusivamente:

    agendamento_reunioes_test

O script de criação está em:

    banco/schema_teste.sql

Execute esse script no MySQL Workbench antes da primeira execução.

Configure as variáveis de ambiente DB_USER, DB_PASSWORD e DB_NAME.

DB_NAME deve ser exatamente `agendamento_reunioes_test`.

Os testes também conferem o catálogo da conexão JDBC e falham
se estiverem conectados ao banco incorreto.

## Testes de integração

Execute:

    mvn clean verify -Pintegracao

Os testes criam reuniões temporárias e verificam:

- Criação de reuniões e participantes
- Respostas SIM, TALVEZ e NAO
- Alteração e remoção de respostas
- Finalização de reuniões
- Exclusão dos registros relacionados
- Bloqueio de operações após a finalização
- Finalizações simultâneas
- Concorrência entre resposta e finalização

As reuniões de teste são identificadas por IDs próprios e
removidas ao término dos casos.

Nunca utilize o banco principal para testes destrutivos.

## Relatórios

Testes unitários:

    target/surefire-reports/

Testes de integração:

    target/failsafe-reports/

## Segurança

As credenciais não devem ser adicionadas ao repositório.

O modo console de e-mail não deve registrar tokens,
destinatários ou conteúdo completo dos convites.

Falhas de teste impedem a conclusão normal do Maven.