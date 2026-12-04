<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<c:url value="/assets/css/agenda.css" var="cssBase"/>
<c:url value="/assets/css/finalizacao.css" var="cssPagina"/>
<c:url value="/reunioes/finalizar" var="finalizarUrl"/>
<c:url value="/reunioes/resultado" var="resultadoUrl"/>
<c:url value="/reunioes/convidados" var="convidadosUrl"/>

<!DOCTYPE html>
<html lang="pt-BR">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <meta name="theme-color" content="#0e2039">
    <title>Finalizar reunião | Agenda</title>
    <link rel="stylesheet" href="${cssBase}">
    <link rel="stylesheet" href="${cssPagina}">
    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/assets/css/acessibilidade.css">
    <script src="${pageContext.request.contextPath}/assets/js/acessibilidade.js"
            defer></script>
</head>
<body class="fin-page">

<header class="fin-header">
    <div class="fin-header-inner">
        <a class="brand" href="${convidadosUrl}">
            <span class="brand-icon">A</span>
            <span>Agenda<span class="brand-dot">.</span></span>
        </a>
        <a class="fin-back" href="${resultadoUrl}">
            Voltar aos resultados
        </a>
    </div>
</header>

<main class="fin-main">

    <div class="fin-intro">
        <span class="eyebrow dark">ETAPA FINAL</span>
        <h1>Finalização da reunião</h1>
        <p>Escolha o horário definitivo para realizar a reunião.</p>
    </div>

    <c:if test="${not empty erro}">
        <div class="alert" role="alert">
            <strong>Não foi possível continuar.</strong>
            <span><c:out value="${erro}"/></span>
        </div>
    </c:if>

    <c:if test="${not empty mensagem}">
        <div class="fin-success" role="status">
            <c:out value="${mensagem}"/>
        </div>
    </c:if>

    <c:if test="${not empty reuniao}">

        <section class="fin-meeting">
            <span class="eyebrow dark">REUNIÃO SELECIONADA</span>
            <h2><c:out value="${reuniao.titulo}"/></h2>
            <p>Organizada por
                <c:out value="${reuniao.nomeProponente}"/>
            </p>
        </section>

        <c:choose>
            <c:when test="${not empty horarioDefinitivo}">
                <section class="fin-card fin-confirmed">
                    <div class="fin-check" aria-hidden="true">✓</div>
                    <h2>Reunião finalizada!</h2>
                    <p>
                        O horário definitivo foi registrado.
                        Os participantes não poderão mais alterar
                        suas disponibilidades.
                    </p>

                    <c:forEach var="horario" items="${horarios}">
                        <c:if test="${horario.id eq horarioDefinitivo}">
                            <div class="fin-confirmed-slot">
                                <strong>
                                    <c:out value="${horario.dia}"/>
                                </strong>
                                <c:if test="${not empty horario.periodo}">
                                    <span>
                                        <c:out value="${horario.periodo}"/>
                                    </span>
                                </c:if>
                                <c:if test="${not empty horario.horaInicio}">
                                    <span>
                                        <c:out value="${horario.horaInicio}"/>
                                        –
                                        <c:out value="${horario.horaFim}"/>
                                    </span>
                                </c:if>
                                <c:if test="${empty horario.periodo and empty horario.horaInicio}">
                                    <span>Dia inteiro</span>
                                </c:if>
                            </div>
                        </c:if>
                    </c:forEach>
                </section>
            </c:when>

            <c:otherwise>
                <section class="fin-card">
                    <div class="section-head">
                        <span class="step-number">01</span>
                        <div>
                            <h3>Escolher horário definitivo</h3>
                            <p>Selecione uma opção para confirmar a reunião.</p>
                        </div>
                    </div>

                    <c:choose>
                        <c:when test="${empty horarios}">
                            <p>Nenhum horário disponível para finalizar.</p>
                        </c:when>

                        <c:otherwise>
                            <form method="post" action="${finalizarUrl}">
                                <input type="hidden" name="csrfToken"
                                       value="<c:out value='${csrfToken}'/>">

                                <fieldset class="fin-fieldset">
                                    <legend>Horários propostos</legend>

                                    <div class="fin-slots">
                                        <c:forEach var="horario" items="${horarios}">
                                            <label class="fin-slot">
                                                <input type="radio"
                                                       name="horarioId"
                                                       value="<c:out value='${horario.id}'/>"
                                                       required>

                                                <span class="fin-slot-info">
                                                    <strong>
                                                        <c:out value="${horario.dia}"/>
                                                    </strong>

                                                    <c:if test="${not empty horario.periodo}">
                                                        <span>
                                                            <c:out value="${horario.periodo}"/>
                                                        </span>
                                                    </c:if>

                                                    <c:if test="${not empty horario.horaInicio}">
                                                        <span>
                                                            <c:out value="${horario.horaInicio}"/>
                                                            –
                                                            <c:out value="${horario.horaFim}"/>
                                                        </span>
                                                    </c:if>

                                                    <c:if test="${empty horario.periodo and empty horario.horaInicio}">
                                                        <span>Dia inteiro</span>
                                                    </c:if>
                                                </span>
                                            </label>
                                        </c:forEach>
                                    </div>
                                </fieldset>

                                <div class="fin-warning">
                                    <strong>Atenção: decisão definitiva</strong>
                                    <p>
                                        Depois de confirmar, nenhuma nova resposta
                                        será aceita nesta reunião.
                                    </p>
                                    <a href="${resultadoUrl}">
                                        Revisar resultados
                                    </a>
                                </div>

                                <div class="field fin-confirm-input">
                                    <label for="confirmacao">
                                        Digite CONFIRMAR para continuar
                                    </label>

                                    <input id="confirmacao"
                                           name="confirmacao"
                                           type="text"
                                           maxlength="9"
                                           pattern="CONFIRMAR"
                                           placeholder="CONFIRMAR"
                                           autocomplete="off"
                                           required>
                                </div>

                                <div class="fin-actions">
                                    <button type="submit"
                                            class="fin-submit">
                                        Confirmar horário definitivo
                                    </button>
                                    <a href="${resultadoUrl}">
                                        Cancelar
                                    </a>
                                </div>
                            </form>
                        </c:otherwise>
                    </c:choose>
                </section>
            </c:otherwise>
        </c:choose>

        <div class="fin-footer">
            <a href="${convidadosUrl}">Voltar ao gerenciamento</a>
        </div>
    </c:if>
</main>
</body>
</html>