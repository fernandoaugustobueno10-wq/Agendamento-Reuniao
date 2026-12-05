
<%@ page contentType="text/html; charset=UTF-8"
         pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="pt-BR">
<head>
    <meta charset="UTF-8">
    <meta name="viewport"
          content="width=device-width, initial-scale=1">

    <title>Resultados da reunião</title>

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/assets/css/resultado.css">
    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/assets/css/acessibilidade.css">
    <script src="${pageContext.request.contextPath}/assets/js/acessibilidade.js"
            defer></script>
</head>

<body class="resultado-body">

<header class="results-topbar">
    <div class="results-topbar-inner">
        <a class="results-brand"
           href="${pageContext.request.contextPath}/reunioes/convidados">
            <span class="results-brand-icon">A</span>
            <span>Agenda<span class="results-brand-dot">.</span></span>
        </a>

        <c:if test="${not acessoPublico}">
            <a class="results-back"
               href="${pageContext.request.contextPath}/reunioes/convidados">
                Voltar ao gerenciamento
            </a>
        </c:if>
    </div>
</header>

<div class="results-hero">
    <div class="results-hero-inner">

        <c:if test="${not acessoPublico}">
            <a class="results-finalize-link"
               href="${pageContext.request.contextPath}/reunioes/finalizar">
                Escolher horário definitivo
            </a>
        </c:if>

        <span class="results-eyebrow">
            <c:choose>
                <c:when test="${acessoPublico}">
                    CONSULTA PÚBLICA
                </c:when>
                <c:otherwise>
                    PAINEL ADMINISTRATIVO
                </c:otherwise>
            </c:choose>
        </span>

        <h2>Resultados da reunião</h2>

        <p>
            Compare as disponibilidades registradas e analise
            os horários propostos para encontrar a melhor opção.
        </p>
    </div>
</div>

<div class="container">

    <h1>Resultados da reunião</h1>

    <div class="acesso">
        <c:choose>
            <c:when test="${acessoPublico}">
                Consulta pública
            </c:when>
            <c:otherwise>
                Área administrativa
            </c:otherwise>
        </c:choose>
    </div>

    <p class="descricao">
        Consulte os horários com maior disponibilidade
        entre os participantes cadastrados.
    </p>

    <c:if test="${not empty reuniao}">

        <div class="informacoes">

            <p>
                <strong>Reunião:</strong>
                <c:out value="${reuniao.titulo}"/>
            </p>

            <p>
                <strong>Descrição:</strong>
                <c:out value="${reuniao.descricao}"/>
            </p>

            <p>
                <strong>Local:</strong>
                <c:out value="${reuniao.localReuniao}"/>
            </p>

            <p>
                <strong>Proponente:</strong>
                <c:out value="${reuniao.nomeProponente}"/>
            </p>

            <p>
                <strong>Data inicial:</strong>
                <c:out value="${reuniao.dataInicio}"/>
            </p>

            <p>
                <strong>Data final:</strong>
                <c:out value="${reuniao.dataFim}"/>
            </p>

            <p>
                <strong>Modo de divisão:</strong>
                <c:out value="${reuniao.modoDivisao}"/>
            </p>

        </div>

        <c:choose>

            <c:when test="${empty resultados}">

                <h2>Nenhum horário encontrado</h2>

                <p class="descricao">
                    Ainda não existem horários disponíveis
                    para calcular os resultados desta reunião.
                </p>

            </c:when>

            <c:otherwise>

                <c:set var="melhor"
                       value="${resultados[0]}"/>

                <div class="destaque">

                    <h2>Horário mais bem classificado</h2>

                    <p>
                        <strong>Data:</strong>
                        <c:out value="${melhor.horario.dia}"/>
                    </p>

                    <c:if test="${not empty melhor.horario.periodo}">
                        <p>
                            <strong>Período:</strong>
                            <c:out value="${melhor.horario.periodo}"/>
                        </p>
                    </c:if>

                    <c:if test="${not empty melhor.horario.horaInicio}">
                        <p>
                            <strong>Início:</strong>
                            <c:out value="${melhor.horario.horaInicio}"/>
                        </p>
                    </c:if>

                    <c:if test="${not empty melhor.horario.horaFim}">
                        <p>
                            <strong>Fim:</strong>
                            <c:out value="${melhor.horario.horaFim}"/>
                        </p>
                    </c:if>

                    <p>
                        <strong>Disponíveis:</strong>
                        <c:out value="${melhor.quantidadeSim}"/>
                    </p>

                    <p>
                        <strong>Talvez:</strong>
                        <c:out value="${melhor.quantidadeTalvez}"/>
                    </p>

                    <p>
                        <strong>Indisponíveis (NÃO):</strong>
                        <c:out value="${melhor.quantidadeNao}"/>
                    </p>

                    <p>
                        <strong>Sem resposta registrada:</strong>
                        <c:out value="${melhor.quantidadeSemResposta}"/>
                    </p>

                </div>

                <h2>Classificação dos horários</h2>

                <div class="tabela-container">

                    <table>
                        <thead>
                            <tr>
                                <th>Posição</th>
                                <th>Data</th>
                                <th>Período</th>
                                <th>Início</th>
                                <th>Fim</th>
                                <th>SIM</th>
                                <th>TALVEZ</th>
                                <th>NÃO</th>
                                <th>Sem resposta</th>
                            </tr>
                        </thead>

                        <tbody>

                            <c:forEach var="resultado"
                                       items="${resultados}"
                                       varStatus="status">

                                <tr class="${status.first ? 'primeiro' : ''}">

                                    <td>
                                        <c:out value="${status.count}"/>
                                    </td>

                                    <td>
                                        <c:out value="${resultado.horario.dia}"/>
                                    </td>

                                    <td>
                                        <c:choose>
                                            <c:when test="${not empty resultado.horario.periodo}">
                                                <c:out value="${resultado.horario.periodo}"/>
                                            </c:when>
                                            <c:otherwise>-</c:otherwise>
                                        </c:choose>
                                    </td>

                                    <td>
                                        <c:choose>
                                            <c:when test="${not empty resultado.horario.horaInicio}">
                                                <c:out value="${resultado.horario.horaInicio}"/>
                                            </c:when>
                                            <c:otherwise>-</c:otherwise>
                                        </c:choose>
                                    </td>

                                    <td>
                                        <c:choose>
                                            <c:when test="${not empty resultado.horario.horaFim}">
                                                <c:out value="${resultado.horario.horaFim}"/>
                                            </c:when>
                                            <c:otherwise>-</c:otherwise>
                                        </c:choose>
                                    </td>

                                    <td class="numero status-sim">
                                        <c:out value="${resultado.quantidadeSim}"/>
                                    </td>

                                    <td class="numero status-talvez">
                                        <c:out value="${resultado.quantidadeTalvez}"/>
                                    </td>

                                    <td class="numero status-nao">
                                        <c:out value="${resultado.quantidadeNao}"/>
                                    </td>

                                    <td class="numero status-sem">
                                        <c:out value="${resultado.quantidadeSemResposta}"/>
                                    </td>

                                </tr>

                            </c:forEach>

                        </tbody>
                    </table>

                </div>

                <div class="aviso">

                    <strong>Como funciona a classificação?</strong>

                    <p>
                        Os horários são ordenados pela quantidade
                        de respostas SIM. Em caso de empate,
                        a quantidade de TALVEZ é considerada.
                    </p>

                    <p>
                        A opção NÃO indica indisponibilidade explícita.
                        Sem resposta significa que o participante
                        ainda não registrou uma escolha nesse horário.
                    </p>

                    <p>
                        A classificação poderá mudar enquanto
                        novas disponibilidades forem registradas.
                    </p>

                </div>

            </c:otherwise>

        </c:choose>

        <c:if test="${not acessoPublico}">

            <div class="finalizacao">

                <h2>Definir horário definitivo</h2>

                <p>
                    Após analisar os resultados,
                    o proponente pode escolher o horário
                    em que a reunião será realizada.
                </p>

                <a class="botao botao-finalizar"
                   href="${pageContext.request.contextPath}/reunioes/finalizar">
                    Finalizar ou consultar reunião
                </a>

            </div>

        </c:if>

    </c:if>

    <div class="acoes">

        <c:if test="${not acessoPublico}">

            <a class="botao"
               href="${pageContext.request.contextPath}/reunioes/convidados">
                Voltar aos convidados
            </a>

        </c:if>

        <a class="link"
           href="${pageContext.request.contextPath}/reunioes/nova">
            Criar outra reunião
        </a>

    </div>

</div>

</body>
</html>
