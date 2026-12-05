
# Solução de problemas

## Maven informa BUILD FAILURE

Confirme o Java:

```powershell
java -version
mvn -version
```

Ambos devem utilizar um ambiente compatível com Java 17.

Reexecute:

```powershell
mvn clean test
mvn clean package
```

Confira os erros de compilação antes de alterar dependências.

## Erro: Configure DB_USER e DB_PASSWORD

O processo Java não recebeu as variáveis necessárias.

Configure-as no terminal que iniciará o Tomcat.

Se o Tomcat já estava aberto, pare-o e inicie novamente
depois de configurar as variáveis.

Nunca coloque a senha diretamente no código Java.

## Connection refused: localhost:3306

O MySQL pode estar parado, em outra porta ou bloqueado.

Verifique o serviço e a conexão no MySQL Workbench.

A implementação atual utiliza `localhost:3306`.

## Check constraint ck_disp_resposta is violated

Verifique se a tabela `disponibilidade` permite
`SIM`, `TALVEZ` e `NAO`.

No MySQL:

```sql
SHOW CREATE TABLE agendamento_reunioes.disponibilidade;
```

Bancos antigos podem usar uma restrição que permite
somente duas respostas.

Não execute uma migração duas vezes.

Confirme o nome real da restrição no banco e consulte
as migrações já registradas no projeto.

## Erro 404 após a implantação

Confirme que o arquivo implantado se chama:

`agendamento-reuniao.war`

O contexto da aplicação deve ser:

`/agendamento-reuniao`

Se a implantação foi atualizada, confira se o Tomcat
descompactou corretamente o WAR mais recente.

Páginas dentro de `WEB-INF/views` não devem ser
acessadas diretamente pelo navegador.

## Acesso à página de resultados redireciona

A rota `/reunioes/resultado` pode ser consultada de duas formas:

- Com uma sessão administrativa, após autenticação no gerenciamento;
- Com um token público válido no parâmetro `token`, somente para leitura.

Sem sessão administrativa nem token público válido, o sistema
redireciona ao gerenciamento ou rejeita a consulta.
O token administrativo nunca deve ser divulgado publicamente.

## Erro HTTP 403

Pode indicar ausência de autenticação administrativa,
token CSRF inválido ou sessão expirada.

Abra novamente a página de origem e repita
a operação usando uma sessão autorizada.

Não tente contornar a validação CSRF.

## Erro ao enviar e-mails

Confirme `EMAIL_MODE`.

No modo `console`, os convites são apenas simulados.

No modo `smtp`, confira as variáveis SMTP, a porta,
as credenciais, a configuração STARTTLS e
`EMAIL_PUBLIC_BASE_URL`.

A URL pública precisa usar HTTPS e incluir o contexto
da aplicação.

Uma resposta de sucesso do modo console não representa
entrega real por e-mail.

## Teste de integração falha

Confira se `DB_NAME` corresponde exatamente a:

`agendamento_reunioes_test`

Execute `banco/schema_teste.sql` no Workbench
se a estrutura ainda não existir.

Nunca troque o banco de testes pelo principal para
contornar uma falha.

## CSS ou JavaScript não atualiza

Confirme que o WAR mais recente foi implantado.

Faça uma recarga completa no navegador e confira
se os arquivos existem sob `/assets/`.

As páginas JSP devem carregar os recursos do
Commit 20 de acessibilidade.

## Erro HTTP 500

Verifique os logs locais do Tomcat com acesso restrito.

Não compartilhe logs completos sem revisar informações
sensíveis. Não exiba stack traces na resposta HTTP.

## Antes de pedir suporte

Informe a operação realizada, o código HTTP,
a mensagem de erro sem senhas nem tokens e
o resultado de `mvn clean test`.

Nunca envie credenciais ou tokens reais.
