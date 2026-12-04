<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:url value="/assets/css/agenda.css" var="cssUrl"/>
<c:url value="/reunioes/nova" var="novaUrl"/>
<c:url value="/reunioes/convidados" var="gerenciarUrl"/>
<!DOCTYPE html>
<html lang="pt-BR">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Reunião criada | Agenda</title>
    <link rel="stylesheet" href="${cssUrl}">
    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/assets/css/acessibilidade.css">
    <script src="${pageContext.request.contextPath}/assets/js/acessibilidade.js"
            defer></script>
</head>
<body class="success-body">
    <main class="success-card">
        <a class="brand brand-dark" href="${novaUrl}">
            <span class="brand-icon">A</span>
            <span>Agenda<span class="brand-dot">.</span></span>
        </a>

        <div class="success-symbol" aria-hidden="true">✓</div>
        <span class="eyebrow dark">CADASTRO CONCLUÍDO</span>
        <h1>Sua reunião foi criada!</h1>
        <p class="success-subtitle">Os dados foram registrados e os horários foram gerados.</p>

        <div class="summary-panel">
            <div class="summary-row">
                <span>Reunião</span>
                <strong><c:out value="${reuniao.titulo}"/></strong>
            </div>
            <div class="summary-row">
                <span>Responsável</span>
                <strong><c:out value="${reuniao.nomeProponente}"/></strong>
            </div>
            <div class="summary-row">
                <span>Período</span>
                <strong>
                    <c:out value="${reuniao.dataInicio}"/>
                    até
                    <c:out value="${reuniao.dataFim}"/>
                </strong>
            </div>
            <div class="summary-row">
                <span>Modo de divisão</span>
                <strong><c:out value="${reuniao.modoDivisao}"/></strong>
            </div>
        </div>

        <div class="access-panel">
            <h2>Seus acessos</h2>
            <p>Guarde essas informações. Elas serão utilizadas nas próximas funcionalidades do sistema.</p>

            <label for="tokenPublico">Token público</label>
            <input id="tokenPublico" type="text" readonly
                   value="<c:out value='${reuniao.tokenPublico}'/>">

            <label for="tokenAdmin">Token administrativo — não compartilhe</label>
            <input id="tokenAdmin" type="text" readonly
                   value="<c:out value='${reuniao.tokenAdmin}'/>">

            <p class="security-note">O token administrativo permite acesso privilegiado à reunião. Compartilhe apenas o acesso público com os participantes.</p>
        </div>

        <a class="secondary-link" href="${gerenciarUrl}">Gerenciar convidados</a>
        <a class="primary-button button-link" href="${novaUrl}">
            Criar outra reunião <span aria-hidden="true">→</span>
        </a>
    </main>
</body>
</html>