# Roteiro de apresentação ao professor

## 1. Introdução

"Nosso projeto é um sistema web de agendamento de
reuniões. O proponente cadastra uma reunião, define
as opções de horário e convida os participantes.

Cada convidado informa sua disponibilidade.
O sistema organiza as respostas para que o
proponente escolha o melhor horário."

## 2. Página inicial e cadastro

Arquivos principais:

- `src/main/webapp/index.jsp`
- `src/main/webapp/WEB-INF/views/nova-reuniao.jsp`
- `src/main/java/br/ufpr/tads/agendamento/servlet/NovaReuniaoServlet.java`

O formulário recebe os dados da reunião.

O Servlet processa a requisição, valida os dados
e aciona a camada de serviço.

O token CSRF protege a operação de cadastro.

## 3. Geração de horários

Arquivo:

`src/main/java/br/ufpr/tads/agendamento/service/GeradorHorarios.java`

O sistema oferece três modalidades:

- DIA: opções por data
- PERIODOS: opções por períodos do dia
- HORAS: opções conforme intervalo e duração

O serviço verifica datas e horários inválidos.

## 4. Cadastro e persistência

Arquivos principais:

- `src/main/java/br/ufpr/tads/agendamento/service/ReuniaoService.java`
- `src/main/java/br/ufpr/tads/agendamento/dao/jdbc/ReuniaoDAOImpl.java`
- `src/main/java/br/ufpr/tads/agendamento/util/Conexao.java`

"O Service contém as regras de negócio. O DAO
executa as operações SQL, enquanto Conexao.java
estabelece a ligação com o MySQL por JDBC."

O comando INSERT para reuniões está no
método de inserção de ReuniaoDAOImpl.

Para localizar as linhas reais no VS Code:

```powershell
Select-String `
  -Path "src/main/java/br/ufpr/tads/agendamento/dao/jdbc/ReuniaoDAOImpl.java" `
  -Pattern "INSERT INTO"
```

O número da linha deve ser consultado na versão
atual do repositório.

O cadastro utiliza transações para preservar a
consistência dos registros relacionados.

## 5. Página de convidados

Arquivos:

- `src/main/webapp/WEB-INF/views/convidados.jsp`
- `src/main/java/br/ufpr/tads/agendamento/servlet/ParticipanteServlet.java`
- `src/main/java/br/ufpr/tads/agendamento/service/ParticipanteService.java`

O administrador acompanha os convidados
e gerencia os acessos individuais.

O token administrativo não deve ser
compartilhado como um convite comum.

## 6. Convites por e-mail

Arquivos:

- `src/main/java/br/ufpr/tads/agendamento/service/EnvioConvitesService.java`
- `src/main/java/br/ufpr/tads/agendamento/service/ConsoleEmailService.java`
- `src/main/java/br/ufpr/tads/agendamento/service/SMTPEmailService.java`

"O sistema possui um modo de simulação de envio
e um modo SMTP configurável.

No modo console, o e-mail não chega ao destinatário.
Para entrega real, é preciso configurar e testar
um servidor SMTP autorizado."

## 7. Página de disponibilidade

Arquivos:

- `src/main/webapp/WEB-INF/views/disponibilidade.jsp`
- `src/main/java/br/ufpr/tads/agendamento/servlet/DisponibilidadeServlet.java`
- `src/main/java/br/ufpr/tads/agendamento/service/DisponibilidadeService.java`

O participante utiliza seu token individual.

As respostas disponíveis são SIM, TALVEZ e NAO.

A aplicação verifica a associação do participante
e do horário à mesma reunião.

O registro pode ser atualizado enquanto a reunião
não estiver finalizada.

## 8. Resultados

Arquivos:

- `src/main/webapp/WEB-INF/views/resultado.jsp`
- `src/main/java/br/ufpr/tads/agendamento/servlet/ResultadoServlet.java`
- `src/main/java/br/ufpr/tads/agendamento/service/ResultadoService.java`

"Os resultados são calculados com base nas
disponibilidades salvas no banco.

A camada de serviço realiza a apuração, e a página
JSP apresenta os horários classificados."

Na implementação atual, a rota de resultados
depende de autorização administrativa.

## 9. Finalização e exclusão

Arquivos:

- `src/main/java/br/ufpr/tads/agendamento/service/FinalizacaoService.java`
- `src/main/java/br/ufpr/tads/agendamento/service/ExclusaoReuniaoService.java`
- `src/main/java/br/ufpr/tads/agendamento/servlet/FinalizacaoServlet.java`
- `src/main/java/br/ufpr/tads/agendamento/servlet/ExclusaoReuniaoServlet.java`

O proponente escolhe um horário definitivo.

Após a finalização, novas alterações de
disponibilidade são bloqueadas.

A exclusão exige autorização e confirmação.

As operações sensíveis utilizam mecanismos
de segurança e consistência transacional.

## 10. Segurança

"Utilizamos PreparedStatement para parametrizar
consultas SQL, validação no backend, tokens
separados para administradores e participantes,
proteção CSRF e controle de sessão."

Arquivos úteis:

- `src/main/java/br/ufpr/tads/agendamento/security/`
- `src/main/java/br/ufpr/tads/agendamento/util/PoliticaAmbiente.java`
- `src/main/webapp/WEB-INF/web.xml`

Os detalhes de configuração estão em:
`docs/seguranca-producao.md`

## 11. Testes

O projeto inclui:

- Testes unitários
- Testes de integração JDBC
- Testes de concorrência
- Testes de rotas
- Testes de configurações de segurança

Comandos:

```powershell
mvn clean test
mvn clean package
```

Para integração, utilizar exclusivamente o banco
`agendamento_reunioes_test`.

## 12. Demonstração sugerida

1. Abrir o cadastro.
2. Criar reunião fictícia.
3. Mostrar horários gerados.
4. Entrar na administração.
5. Mostrar convidados e convites.
6. Registrar uma disponibilidade.
7. Consultar resultados.
8. Finalizar uma reunião fictícia.
9. Mostrar o bloqueio após a finalização.
10. Explicar as camadas e o SQL.

A demonstração não deve divulgar tokens reais
nem excluir dados que não sejam de teste.

## 13. Conclusão para apresentar

"O principal aprendizado foi organizar uma
aplicação web Java em camadas, aplicar orientação
a objetos, integrar o MySQL e garantir que
as operações mantenham a consistência dos dados.

Os testes automatizados e a validação do fluxo
nos ajudaram a identificar erros antes da entrega."