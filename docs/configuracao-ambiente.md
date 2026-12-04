# Configuração do ambiente

## 1. Banco de dados

A classe `Conexao.java` usa as variáveis:

| Variável | Finalidade |
|---|---|
| `DB_USER` | Usuário de acesso ao MySQL |
| `DB_PASSWORD` | Senha de acesso ao MySQL |
| `DB_NAME` | Nome do banco de dados |

Quando `DB_NAME` não é configurada, a aplicação usa
`agendamento_reunioes`.

O endereço JDBC atual utiliza `localhost:3306`.
A implementação não oferece uma variável `DB_HOST`
para trocar esse endereço sem modificar o código.

Use `agendamento_reunioes_test` apenas para integração.

## 2. Configuração de envio de e-mail

| Variável | Finalidade |
|---|---|
| `EMAIL_MODE` | `console` ou `smtp` |
| `EMAIL_SMTP_HOST` | Servidor SMTP |
| `EMAIL_SMTP_PORT` | Porta SMTP; padrão 587 |
| `EMAIL_SMTP_USER` | Identidade de autenticação |
| `EMAIL_SMTP_PASSWORD` | Credencial de autenticação |
| `EMAIL_FROM` | Endereço remetente |
| `EMAIL_PUBLIC_BASE_URL` | URL HTTPS pública da aplicação |

O modo padrão é `console`.

Esse modo apenas simula o processamento dos convites.
Não ocorre entrega real, e o conteúdo do convite não
deve ser impresso nos logs.

Para envios reais, configure:

```powershell
$env:EMAIL_MODE = "smtp"

$env:EMAIL_SMTP_HOST = "smtp.exemplo.com"
$env:EMAIL_SMTP_PORT = "587"
$env:EMAIL_SMTP_USER = "usuario-do-servidor"
$env:EMAIL_FROM = "convites@exemplo.com"
$env:EMAIL_PUBLIC_BASE_URL = "https://exemplo.com/agendamento-reuniao"
```

Esses valores são ilustrativos.

Defina `EMAIL_SMTP_PASSWORD` por um mecanismo seguro
de configuração do ambiente do servidor.

A implementação SMTP utiliza autenticação,
STARTTLS obrigatório e verificação de identidade TLS.

Não habilite o modo SMTP real antes de testar
a configuração com um servidor autorizado.

## 3. Segurança das credenciais

Nunca coloque valores reais de `DB_PASSWORD`,
`EMAIL_SMTP_PASSWORD` ou tokens de reunião em:

- Arquivos versionados
- Capturas de tela
- Logs públicos
- Issues ou mensagens de commit
- Documentação de exemplo

As variáveis configuradas em um terminal PowerShell
são herdadas pelos processos iniciados a partir dele.

Se o Tomcat já estiver em execução, configurar uma
variável posteriormente não altera seu processo.

O usuário administrativo MySQL do ambiente local não
deve ser reutilizado em produção.

Em produção, use um usuário de banco específico para
a aplicação, com privilégios mínimos sobre suas tabelas.

## 4. Tokens de acesso

O sistema utiliza credenciais distintas:

**Token administrativo:** permite gerenciar a reunião,
consultar os resultados, finalizar e excluir.

**Token individual:** permite a cada participante
registrar sua própria disponibilidade.

Esses tokens devem ser tratados como credenciais.

Não exponha tokens administrativos nos convites.
Não compartilhe convites individuais em locais públicos.

## 5. Sessões e requisições

A aplicação configura sessão por cookie HTTP-only
e tempo de inatividade no `web.xml`.

As ações administrativas sensíveis utilizam
verificações de autorização e tokens CSRF.

Os cabeçalhos HTTP também incluem restrições
de enquadramento e cache de páginas sensíveis.

Para uma implantação pública, ainda é necessário
habilitar HTTPS e configurar cookies `Secure`,
além de revisar proteção contra força bruta.

## 6. Bancos de desenvolvimento e testes

Banco principal:

`agendamento_reunioes`

Banco exclusivo de testes:

`agendamento_reunioes_test`

Os bancos devem permanecer separados.

Não execute scripts de limpeza ou migrações
destrutivas no banco principal sem backup e revisão.

## 7. Logs e privacidade

Não imprima a mensagem completa dos convites.

Não registre senhas, tokens ou dados pessoais
desnecessários nas mensagens de diagnóstico.

O log deve informar falhas técnicas sem vazar
detalhes internos para o navegador.

Revise permissões de acesso aos logs do Tomcat
e defina um período de retenção adequado.