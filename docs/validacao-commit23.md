# Validação do sistema — Commit 23

## Objetivo

Validar o sistema completo de agendamento de reuniões
sem executar operações destrutivas no banco principal.

Este commit reúne verificações automatizadas do Maven,
rotas HTTP, autorização, WAR e um roteiro manual de ponta a ponta.

## Arquivos

- `scripts/validar-commit23.ps1`
- `src/test/java/br/ufpr/tads/agendamento/servlet/ContratoRotasTest.java`
- `docs/validacao-commit23.md`

## Testes unitários

Executar:

```powershell
.\scripts\validar-commit23.ps1 -Etapa unitarios
```

O script executa `mvn clean test` e confere se
foram realmente executados testes.

## Testes de integração

O banco deve ser exclusivamente:

`agendamento_reunioes_test`

Configure as variáveis DB_USER e DB_PASSWORD,
sem colocá-las no código ou no repositório.

Configure:

```powershell
$env:APP_ENV = "test"
$env:DB_NAME = "agendamento_reunioes_test"
```

Execute:

```powershell
.\scripts\validar-commit23.ps1 -Etapa integracao
```

Os testes já existentes verificam cadastro,
disponibilidades, finalização, exclusão e concorrência.

A aplicação JDBC deve utilizar o catálogo de testes.
Os próprios testes de integração verificam esse catálogo.

## Testes HTTP

Com o Tomcat local iniciado:

```powershell
.\scripts\validar-commit23.ps1 -Etapa http
```

O script verifica, sem enviar cookies administrativos:

- Página de criação e gerenciamento
- Página de erro 404
- Arquivos CSS e JavaScript
- Redirecionamento de rotas administrativas
- Rejeição de POST não autorizado
- Cabeçalhos HTTP de segurança

Não são enviados tokens individuais nem administrativos.
O teste HTTP não cria nem exclui reuniões.

O teste HTTP valida a versão que está implantada no Tomcat.
Ele não garante que o Tomcat esteja executando o último WAR
se uma versão anterior ainda estiver implantada.

## Validação manual do fluxo completo

Utilize somente reuniões criadas para teste.

- [ ] Criar reunião `TESTE_C23_DIA`, com dois convidados
- [ ] Criar reunião `TESTE_C23_PERIODOS`
- [ ] Criar reunião `TESTE_C23_HORAS`
- [ ] Conferir as opções de horários geradas
- [ ] Conferir os tokens de cada participante
- [ ] Copiar um convite completo sem revelar token administrativo
- [ ] Simular convites com `EMAIL_MODE=console`
- [ ] Confirmar que tokens não aparecem nos logs
- [ ] Registrar respostas SIM, TALVEZ e NAO
- [ ] Alterar uma resposta e verificar que não duplicou
- [ ] Conferir os totais e a classificação dos resultados
- [ ] Verificar a finalização com horário da reunião correta
- [ ] Confirmar o bloqueio de novas respostas após finalizar
- [ ] Confirmar que usuário não autenticado não pode excluir
- [ ] Excluir somente as reuniões temporárias criadas no teste
- [ ] Confirmar invalidação de links e tokens das reuniões excluídas
- [ ] Navegar com teclado e conferir o layout em 375 px

Os testes manuais devem ser realizados no navegador.
Os testes de serviços não substituem um teste de ponta a ponta.

Não registre tokens reais, senhas ou dados pessoais
em relatórios, imagens ou commits.

## Critérios para concluir o commit

1. `mvn clean test` com testes executados e zero falhas
2. `mvn clean verify -Pintegracao` com testes executados e zero falhas
3. WAR contendo as classes e recursos essenciais
4. Testes HTTP aprovados no Tomcat
5. Roteiro manual realizado e conferido
6. Git limpo após o commit e o push

Se algum teste falhar, a causa deve ser corrigida
antes da publicação do commit.

## Limites da validação

A validação é adequada ao ambiente local de desenvolvimento,
mas não constitui auditoria de segurança ou certificação WCAG.

O modo SMTP real exige testes específicos de entrega,
TLS, autenticação, falhas de rede e limitação de envios.
Esses testes não são executados automaticamente neste commit.