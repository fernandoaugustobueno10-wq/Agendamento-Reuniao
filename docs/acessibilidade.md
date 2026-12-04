# Acessibilidade e experiência do usuário

## Objetivo

Melhorar a navegação pelo teclado, os avisos para
leitores de tela e a adaptação da interface a celulares.

## Implementação

Arquivos centrais:

- `src/main/webapp/assets/css/acessibilidade.css`
- `src/main/webapp/assets/js/acessibilidade.js`

Todas as páginas JSP carregam esses dois recursos.

O JavaScript adiciona um atalho de navegação para
o conteúdo principal quando o navegador o executa.

Também acrescenta o atributo `scope="col"` aos
cabeçalhos de tabelas e identifica mensagens de
sucesso e erro por meio de papéis ARIA.

O CSS reforça indicadores visíveis de foco,
limita o transbordamento de conteúdo e respeita
a preferência por movimento reduzido.

## Testes automatizados

Execute:

    mvn clean test

Confira a classe:

    AcessibilidadeRecursosTest

## Testes manuais

1. Abrir cada página e pressionar Tab.
2. Confirmar que o primeiro atalho permite pular
   ao conteúdo principal.
3. Navegar por formulários usando Tab, Shift+Tab,
   setas, Espaço e Enter.
4. Conferir a visibilidade do foco.
5. Testar as páginas com a largura de 375 px.
6. Verificar erros, mensagens e resultados com
   leitor de tela, por exemplo NVDA.
7. Habilitar a preferência do sistema operacional
   para reduzir animações e verificar o comportamento.
8. Conferir se o fluxo de cadastro, disponibilidade,
   resultados, convites e finalização continua funcional.

## Limitações

Este commit não certifica conformidade completa com WCAG.
Ainda são necessárias avaliações manuais de contraste,
navegação, nomes acessíveis e leitores de tela.

O atalho de conteúdo é inserido por JavaScript.
Se scripts estiverem desabilitados, esse atalho não
será adicionado automaticamente.

A aplicação não deve depender exclusivamente de cor
para comunicar resultados ou erros.