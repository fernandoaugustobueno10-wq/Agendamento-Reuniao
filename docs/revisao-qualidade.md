# Revisão de qualidade — Commit 24

## 1. Objetivo

Conferir a organização, a rastreabilidade e a segurança
dos arquivos do repositório antes da entrega final
do projeto de Agendamento de Reuniões.

Esta revisão não modifica a lógica da aplicação.

## 2. Organização do projeto

| Pasta | Responsabilidade |
|---|---|
| `src/main/java` | Código Java da aplicação |
| `model` | Entidades e enumerações |
| `dao` e `dao/jdbc` | Contratos e acesso aos dados |
| `service` | Regras de negócio |
| `servlet` | Requisições e respostas HTTP |
| `security` | Proteções de segurança |
| `util` | Conexão e utilitários |
| `src/main/webapp` | JSP, CSS e JavaScript |
| `src/test/java` | Testes automatizados |
| `banco` | Scripts SQL |
| `docs` | Documentação técnica |
| `scripts` | Comandos de verificação |

## 3. Arquivos que não devem ser versionados

- Senhas e arquivos de ambiente reais
- Chaves privadas e certificados de autenticação
- Backups e bancos locais
- Arquivos WAR e classes compiladas
- Logs, dumps e arquivos temporários
- Dados pessoais desnecessários

O `.gitignore` evita a inclusão acidental de nomes
comuns, mas não remove arquivos já versionados.

Se uma credencial real tiver sido publicada, ela deve
ser revogada ou substituída. Apagar o arquivo de um
commit posterior não elimina o histórico anterior.

## 4. Auditoria automatizada

Executar no PowerShell:

```powershell
.\scripts\auditar-repositorio.ps1
```

A verificação inclui:

- Estrutura do projeto
- Identificação Maven e Java 17
- Configuração do empacotamento WAR
- Arquivos sensíveis já rastreados
- Funcionamento das regras de .gitignore
- Indicadores conhecidos de chaves privadas e tokens
- Problemas de formatação no diff Git

O scanner detecta apenas alguns padrões conhecidos.
A ausência de alertas não garante ausência de segredos.

## 5. Dependências

As dependências do projeto são definidas no `pom.xml`.

A revisão confirma a estrutura Maven, mas não atualiza
automaticamente as bibliotecas e não executa uma
análise de vulnerabilidades externa.

Antes de uma implantação pública, devem ser avaliadas
as versões das dependências e os avisos de segurança
vigentes.

Atualizações de versões exigem uma rodada completa
de testes de regressão.

## 6. Testes e empacotamento

Execute:

```powershell
mvn clean test
mvn clean package
```

Os testes de integração seguem o procedimento do
`docs/validacao-commit23.md` e devem utilizar somente
o banco `agendamento_reunioes_test`.

O arquivo esperado é:

`target/agendamento-reuniao.war`

Esse arquivo é gerado pelo Maven e não deve entrar
no controle de versão.

## 7. Critérios de aprovação

- [ ] Estrutura Maven correta
- [ ] Auditoria do repositório sem falhas
- [ ] Testes unitários com BUILD SUCCESS
- [ ] Empacotamento com BUILD SUCCESS
- [ ] Nenhum segredo ou artefato gerado versionado
- [ ] Alterações limitadas ao escopo do Commit 24
- [ ] Git limpo depois do push

## 8. Limitações

Esta revisão não substitui testes de penetração,
análise dinâmica, revisão de permissões no servidor,
validação de backups nem auditoria das dependências.

A aplicação não deve ser considerada pronta para
exposição pública somente por passar nesses testes.