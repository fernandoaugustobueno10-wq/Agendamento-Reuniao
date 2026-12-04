# Segurança da configuração de produção

## Objetivo

O Commit 22 introduz uma política de configuração
que distingue desenvolvimento, testes e produção.

## Ambientes

A variável `APP_ENV` aceita três valores:

- `development`: ambiente local
- `test`: ambiente de testes
- `production`: ambiente de produção

Quando não definida, será utilizado `development`.

Valores desconhecidos são rejeitados.

## Banco de dados

A classe `PoliticaAmbiente` valida o usuário,
o identificador do banco e o ambiente configurado.

No modo de produção:

- Não é permitido usar `DB_USER=root`.
- Bancos com nome terminado em `_test` são bloqueados.
- A conexão exige `sslMode=VERIFY_IDENTITY`.
- A conexão possui tempos limite de rede configurados.

A conexão atualmente utiliza `127.0.0.1:3306`,
conforme o código existente do projeto.

Para utilizar `VERIFY_IDENTITY`, configure
o MySQL com um certificado confiável e cujo
certificado inclua o IP 127.0.0.1 no SAN.

Os certificados autoassinados gerados por padrão
pelo MySQL podem não funcionar com essa verificação.

Em produção, utilize uma conta MySQL dedicada.

Crie a conta de forma segura pelo administrador
do banco e conceda somente os privilégios necessários:

```sql
GRANT SELECT, INSERT, UPDATE, DELETE
ON agendamento_reunioes.*
TO 'agendamento_app'@'localhost';
```

O comando pressupõe que a conta já foi criada.
Não coloque sua senha no repositório.

Verifique os privilégios com:

```sql
SHOW GRANTS FOR 'agendamento_app'@'localhost';
```

Não conceda `ALL PRIVILEGES` à aplicação.

Migrações de esquema devem usar um usuário de
administração separado.

## Cookies de sessão

A classe `ConfiguracaoSessaoListener` ativa
as flags `Secure` e `HttpOnly` quando `APP_ENV`
corresponde a `production`.

O atributo `Secure` impede que o navegador
envie o cookie de sessão por HTTP simples.

É necessário disponibilizar a aplicação por HTTPS.

O uso de HTTPS e o correto encaminhamento das
requisições pelo proxy reverso precisam ser validados.

## Desenvolvimento local

Para manter o ambiente atual:

```powershell
$env:APP_ENV = "development"
```

A aplicação continua utilizando o MySQL local
e o Tomcat em `http://localhost:8080`.

Não exponha esse ambiente HTTP local à internet.

## Auditoria

Execute:

```powershell
.\scripts\auditar-seguranca.ps1
```

O script verifica as configurações básicas
sem imprimir senhas nem tokens.

Ele não analisa todas as possíveis vulnerabilidades.

## Testes

Execute:

```powershell
mvn clean test
mvn clean package
```

As classes de teste do Commit 22 são:

- `PoliticaAmbienteTest`
- `ConfiguracaoSessaoListenerTest`

Para testar integração, use somente o banco
`agendamento_reunioes_test` e ambiente de
desenvolvimento ou testes.

## Limitações e próximos passos

As proteções deste commit não tornam a
aplicação automaticamente pronta para produção.

Ainda é necessário revisar:

- Autenticação e limitação de tentativas
- Proteção e eventual rotação dos tokens
- Gestão de segredos no servidor
- Backups e recuperação de desastres
- Monitoramento e retenção dos logs
- Configuração HTTPS e do proxy reverso
- Auditoria das dependências
- Concorrência no envio de convites