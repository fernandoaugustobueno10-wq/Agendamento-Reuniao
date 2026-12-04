<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<c:url value="/assets/css/agenda.css" var="cssBase"/>
<c:url value="/assets/css/disponibilidade.css" var="cssPagina"/>
<c:url value="/reunioes/disponibilidade" var="disponibilidadeUrl"/>
<c:url value="/reunioes/nova" var="novaUrl"/>

<!DOCTYPE html>
<html lang="pt-BR">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <meta name="theme-color" content="#0e2039">
    <title>Minha disponibilidade | Agenda</title>
    <link rel="stylesheet" href="${cssBase}">
    <link rel="stylesheet" href="${cssPagina}">
    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/assets/css/acessibilidade.css">
    <script src="${pageContext.request.contextPath}/assets/js/acessibilidade.js"
            defer></script>
</head>
<body class="availability-body">

<header class="availability-header">
    <div class="availability-header-inner">
        <a class="brand" href="${novaUrl}">
            <span class="brand-icon">A</span>
            <span>Agenda<span class="brand-dot">.</span></span>
        </a>
        <span class="availability-header-label">ÁREA DO PARTICIPANTE</span>
    </div>
</header>

<main class="availability-main">

    <div class="availability-heading">
        <span class="eyebrow dark">AGENDAMENTO COLABORATIVO</span>
        <h1>Minha disponibilidade</h1>
        <p>Informe em quais horários você poderá participar da reunião.</p>
    </div>

    <c:if test="${not empty erro}">
        <div class="alert" role="alert">
            <strong>Não foi possível continuar.</strong>
            <span><c:out value="${erro}"/></span>
        </div>
    </c:if>

    <c:if test="${not empty mensagem}">
        <div class="availability-success" role="status">
            <c:out value="${mensagem}"/>
        </div>
    </c:if>

    <c:choose>

        <c:when test="${empty participante}">

            <section class="form-card availability-login">
                <div class="section-head">
                    <span class="step-number">01</span>
                    <div>
                        <h3>Identifique-se</h3>
                        <p>Acesse os horários com seu token individual.</p>
                    </div>
                </div>

                <p class="availability-muted">
                    O organizador da reunião fornecerá um token exclusivo
                    para você. Não compartilhe esse código com outras pessoas.
                </p>

                <form method="post" action="${disponibilidadeUrl}">
                    <input type="hidden" name="acao" value="acessar">

                    <input type="hidden" name="csrfToken"
                           value="<c:out value='${csrfToken}'/>">

                    <div class="field">
                        <label for="token">Token do participante</label>
                        <input type="password"
                               id="token"
                               name="token"
                               maxlength="36"
                               autocomplete="off"
                               placeholder="Cole seu token individual"
                               required>
                    </div>

                    <button type="submit" class="primary-button">
                        Acessar horários
                        <span aria-hidden="true">→</span>
                    </button>
                </form>
            </section>

        </c:when>

        <c:otherwise>

            <section class="availability-welcome">
                <div>
                    <span class="eyebrow dark">SEU ACESSO</span>
                    <h2>
                        Olá,
                        <c:out value="${participante.nome}"/>!
                    </h2>
                    <p>
                        <c:out value="${participante.email}"/>
                    </p>
                </div>

                <c:choose>
                    <c:when test="${finalizada}">
                        <span class="availability-badge finalized">
                            Reunião finalizada
                        </span>
                    </c:when>
                    <c:otherwise>
                        <span class="availability-badge active">
                            Aguardando respostas
                        </span>
                    </c:otherwise>
                </c:choose>
            </section>

            <c:if test="${finalizada}">
                <section class="availability-final">
                    <span class="eyebrow dark">HORÁRIO CONFIRMADO</span>
                    <h3>A reunião foi finalizada</h3>
                    <p>
                        O organizador já escolheu o horário definitivo.
                        Suas respostas podem ser consultadas,
                        mas não podem mais ser alteradas.
                    </p>

                    <c:if test="${not empty horarioDefinitivo}">
                        <div class="availability-final-details">
                            <strong>
                                <c:out value="${horarioDefinitivo.dia}"/>
                            </strong>

                            <c:if test="${not empty horarioDefinitivo.periodo}">
                                <span>
                                    <c:out value="${horarioDefinitivo.periodo}"/>
                                </span>
                            </c:if>

                            <c:if test="${not empty horarioDefinitivo.horaInicio}">
                                <span>
                                    <c:out value="${horarioDefinitivo.horaInicio}"/>
                                    -
                                    <c:out value="${horarioDefinitivo.horaFim}"/>
                                </span>
                            </c:if>
                        </div>
                    </c:if>
                </section>
            </c:if>

            <section class="availability-section">

                <div class="availability-section-heading">
                    <div>
                        <span class="eyebrow dark">ESCOLHA SEUS HORÁRIOS</span>

                        <h2>
                            <c:choose>
                                <c:when test="${finalizada}">
                                    Histórico das respostas
                                </c:when>
                                <c:otherwise>
                                    Horários propostos
                                </c:otherwise>
                            </c:choose>
                        </h2>

                        <p>
                            Cada horário pode receber uma resposta diferente.
                            Você pode alterar sua escolha enquanto a
                            reunião estiver aberta.
                        </p>
                    </div>

                    <span class="availability-count">
                        <c:out value="${horarios.size()}"/>
                        opções
                    </span>
                </div>

                <c:choose>
                    <c:when test="${empty horarios}">
                        <div class="form-card">
                            Nenhum horário foi cadastrado nesta reunião.
                        </div>
                    </c:when>

                    <c:otherwise>
                        <div class="availability-list">

                            <c:forEach var="horario" items="${horarios}">

                                <article class="availability-slot">

                                    <div class="availability-slot-info">
                                        <div class="availability-calendar-icon"
                                             aria-hidden="true">
                                            <span>CAL</span>
                                        </div>

                                        <div>
                                            <span class="availability-slot-label">
                                                DATA PROPOSTA
                                            </span>

                                            <h3>
                                                <c:out value="${horario.dia}"/>
                                            </h3>

                                            <div class="availability-slot-details">
                                                <c:if test="${not empty horario.periodo}">
                                                    <span>
                                                        <c:out value="${horario.periodo}"/>
                                                    </span>
                                                </c:if>

                                                <c:if test="${not empty horario.horaInicio}">
                                                    <span>
                                                        <c:out value="${horario.horaInicio}"/>
                                                        -
                                                        <c:out value="${horario.horaFim}"/>
                                                    </span>
                                                </c:if>

                                                <c:if test="${empty horario.periodo and empty horario.horaInicio}">
                                                    <span>Dia inteiro</span>
                                                </c:if>
                                            </div>
                                        </div>
                                    </div>

                                    <div class="availability-slot-action">

                                        <c:choose>
                                            <c:when test="${finalizada}">

                                                <c:choose>
                                                    <c:when test="${respostasPorHorario[horario.id] eq 'SIM'}">
                                                        <span class="availability-answer yes">
                                                            SIM
                                                        </span>
                                                    </c:when>

                                                    <c:when test="${respostasPorHorario[horario.id] eq 'TALVEZ'}">
                                                        <span class="availability-answer maybe">
                                                            TALVEZ
                                                        </span>
                                                    </c:when>

                                                    <c:when test="${respostasPorHorario[horario.id] eq 'NAO'}">
                                                        <span class="availability-answer no">
                                                            NÃO
                                                        </span>
                                                    </c:when>

                                                    <c:otherwise>
                                                        <span class="availability-answer empty">
                                                            Sem resposta
                                                        </span>
                                                    </c:otherwise>
                                                </c:choose>

                                            </c:when>

                                            <c:otherwise>

                                                <form method="post"
                                                      class="availability-form"
                                                      action="${disponibilidadeUrl}">

                                                    <input type="hidden"
                                                           name="acao"
                                                           value="responder">

                                                    <input type="hidden"
                                                           name="csrfToken"
                                                           value="<c:out value='${csrfToken}'/>">

                                                    <input type="hidden"
                                                           name="horarioId"
                                                           value="<c:out value='${horario.id}'/>">

                                                    <label for="resposta-${horario.id}">
                                                        Sua resposta
                                                    </label>

                                                    <div class="availability-form-controls">
                                                        <select id="resposta-${horario.id}"
                                                                name="resposta"
                                                                required>

                                                            <option value="REMOVER"
                                                                <c:if test="${empty respostasPorHorario[horario.id]}">selected="selected"</c:if>>
                                                                Sem resposta
                                                            </option>

                                                            <option value="SIM"
                                                                <c:if test="${respostasPorHorario[horario.id] eq 'SIM'}">selected="selected"</c:if>>
                                                                SIM — Disponível
                                                            </option>

                                                            <option value="TALVEZ"
                                                                <c:if test="${respostasPorHorario[horario.id] eq 'TALVEZ'}">selected="selected"</c:if>>
                                                                TALVEZ — Talvez
                                                            </option>

                                                            <option value="NAO"
                                                                <c:if test="${respostasPorHorario[horario.id] eq 'NAO'}">selected="selected"</c:if>>
                                                                NÃO — Indisponível
                                                            </option>

                                                        </select>

                                                        <button type="submit"
                                                                class="availability-save">
                                                            Salvar
                                                        </button>
                                                    </div>
                                                </form>

                                            </c:otherwise>
                                        </c:choose>

                                    </div>
                                </article>

                            </c:forEach>
                        </div>
                    </c:otherwise>
                </c:choose>
            </section>

            <div class="availability-footer">
                <div class="availability-tip">
                    <strong>Importante</strong>
                    <p>
                        Suas respostas são individuais.
                        Elas não alteram as respostas de outros participantes.
                    </p>
                </div>

                <form method="post" action="${disponibilidadeUrl}">
                    <input type="hidden" name="acao" value="sair">
                    <input type="hidden" name="csrfToken"
                           value="<c:out value='${csrfToken}'/>">

                    <button type="submit" class="availability-logout">
                        Encerrar meu acesso
                    </button>
                </form>
            </div>

        </c:otherwise>
    </c:choose>

</main>
</body>
</html>