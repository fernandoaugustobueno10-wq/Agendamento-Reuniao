
# Sistema de Agendamento de Reuniões

Projeto desenvolvido para a disciplina de Linguagem de Programação Orientada a Objetos II (LPOO2), do curso de Tecnologia em Análise e Desenvolvimento de Sistemas da Universidade Federal do Paraná (UFPR).

## Integrantes

- Fernando Augusto Bueno Canquerini — GRR20254201
- Matheus Gabriel Lino e Silva — GRR20251192

## Objetivo

Desenvolver uma aplicação Web para facilitar o agendamento de reuniões, permitindo que participantes informem suas disponibilidades e que o organizador selecione o horário mais adequado.

## Tecnologias previstas

- Java 17
- Maven
- Jakarta Servlet
- JSP
- JDBC
- MySQL
- HTML, CSS e JavaScript
- Apache Tomcat 10

## Organização

O projeto será desenvolvido em camadas, separando apresentação, controle, regras de negócio e persistência.

## Desenvolvimento

O sistema será implementado gradualmente, com commits organizados por funcionalidade.

<!-- INICIO_GUIA_COMMIT_21 -->

## Guia de instalação e manutenção

A documentação técnica atualizada está organizada nos arquivos abaixo.

| Documento | Conteúdo |
|---|---|
| [Instalação no Windows](docs/instalacao-windows.md) | JDK, Maven, MySQL, Tomcat e implantação |
| [Configuração de ambiente](docs/configuracao-ambiente.md) | Banco de dados, SMTP, sessões e segurança |
| [Solução de problemas](docs/solucao-de-problemas.md) | Erros comuns e diagnóstico |
| [Testes automatizados](docs/testes.md) | Testes unitários, integração e concorrência |
| [Acessibilidade](docs/acessibilidade.md) | Navegação por teclado e testes de interface |

O ambiente local pode ser verificado executando:

```powershell
.\scripts\verificar-ambiente.ps1
```

A rota `/reunioes/resultado` exige autenticação administrativa na implementação atual.

O modo `EMAIL_MODE=console` simula o processamento dos convites sem realizar entregas e sem registrar os tokens no console.

<!-- FIM_GUIA_COMMIT_21 -->

<!-- INICIO_COMMIT_22 -->

## Segurança de produção

O sistema inclui regras adicionais de segurança
quando `APP_ENV=production`.

Consulte [Segurança de produção](docs/seguranca-producao.md)
para configurar MySQL com privilégios mínimos,
TLS verificado e cookies de sessão seguros.

Para verificar as configurações locais:

```powershell
.\scripts\auditar-seguranca.ps1
```

<!-- FIM_COMMIT_22 -->

<!-- INICIO_COMMIT_24 -->

## Revisão de qualidade do repositório

Antes da entrega final, execute a auditoria:

```powershell
.\scripts\auditar-repositorio.ps1
```

Consulte o [guia de revisão de qualidade](docs/revisao-qualidade.md)
para conhecer os critérios de organização, segurança
e empacotamento do sistema.

<!-- FIM_COMMIT_24 -->
<!-- INICIO_COMMIT_25 -->

## Entrega final do projeto

A documentação para a entrega acadêmica está disponível em:

- [Documentação da entrega final](docs/entrega-final.md)
- [Roteiro de apresentação ao professor](docs/roteiro-apresentacao.md)
- [Validação completa do sistema](docs/validacao-commit23.md)
- [Revisão de qualidade do repositório](docs/revisao-qualidade.md)

Para executar a conferência final:

```powershell
.\scripts\validar-entrega-final.ps1
```

A consulta de resultados na implementação atual exige
uma sessão administrativa autorizada.

O modo de e-mail `console` não realiza entregas reais.

<!-- FIM_COMMIT_25 -->
