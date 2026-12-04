<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<c:url value="/assets/css/erro.css" var="cssErro"/>
<c:url value="/reunioes/nova" var="inicioUrl"/>
<c:set var="codigo" value="${requestScope['jakarta.servlet.error.status_code']}"/>

<!DOCTYPE html>
<html lang="pt-BR">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <meta name="robots" content="noindex, nofollow">
    <meta name="theme-color" content="#0e2039">

    <title>Não foi possível continuar | Agenda</title>
    <link rel="stylesheet" href="${cssErro}">
    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/assets/css/acessibilidade.css">
    <script src="${pageContext.request.contextPath}/assets/js/acessibilidade.js"
            defer></script>
</head>

<body class="erro-page">

<header class="erro-header">
    <div class="erro-header-inner">
        <a class="erro-brand" href="${inicioUrl}">
            <span class="erro-brand-icon">A</span>
            <span>Agenda<span class="erro-brand-dot">.</span></span>
        </a>
    </div>
</header>

<main class="erro-main">

    <section class="erro-card">

        <span class="erro-etiqueta">AGENDAMENTO DE REUNIÕES</span>

        <div class="erro-codigo">
            <c:out value="${codigo}" default="Erro"/>
        </div>

        <c:choose>

            <c:when test="${codigo eq 400}">
                <h1>Solicitação inválida</h1>
                <p>
                    Não foi possível processar os dados informados.
                    Confira as informações e tente novamente.
                </p>
            </c:when>

            <c:when test="${codigo eq 403}">
                <h1>Acesso não autorizado</h1>
                <p>
                    Você não possui autorização para executar
                    esta operação, ou a sessão expirou.
                </p>
            </c:when>

            <c:when test="${codigo eq 404}">
                <h1>Página não encontrada</h1>
                <p>
                    O endereço solicitado não existe
                    ou não está mais disponível.
                </p>
            </c:when>

            <c:when test="${codigo eq 405}">
                <h1>Operação não permitida</h1>
                <p>
                    Esta página não aceita o método
                    de solicitação utilizado.
                </p>
            </c:when>

            <c:otherwise>
                <h1>Não foi possível concluir</h1>
                <p>
                    Ocorreu um problema ao processar a solicitação.
                    Tente novamente mais tarde.
                </p>
            </c:otherwise>

        </c:choose>

        <div class="erro-acoes">
            <a class="erro-inicio" href="${inicioUrl}">
                Voltar ao início
            </a>
        </div>

    </section>

</main>
</body>
</html>