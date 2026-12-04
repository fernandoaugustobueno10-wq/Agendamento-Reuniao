<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<c:url value="/assets/css/agenda.css" var="cssBase"/>
<c:url value="/assets/css/excluir-reuniao.css" var="cssPagina"/>
<c:url value="/reunioes/excluir" var="excluirUrl"/>
<c:url value="/reunioes/convidados" var="convidadosUrl"/>

<!DOCTYPE html>
<html lang="pt-BR">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <meta name="theme-color" content="#0e2039">
    <title>Excluir reunião | Agenda</title>
    <link rel="stylesheet" href="${cssBase}">
    <link rel="stylesheet" href="${cssPagina}">
    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/assets/css/acessibilidade.css">
    <script src="${pageContext.request.contextPath}/assets/js/acessibilidade.js"
            defer></script>
</head>

<body class="delete-page">

<header class="delete-header">
    <div class="delete-header-inner">
        <a class="brand" href="${convidadosUrl}">
            <span class="brand-icon">A</span>
            <span>Agenda<span class="brand-dot">.</span></span>
        </a>

        <a class="delete-back" href="${convidadosUrl}">
            Voltar ao gerenciamento
        </a>
    </div>
</header>

<main class="delete-main">

    <div class="delete-heading">
        <span class="delete-eyebrow">ZONA DE PERIGO</span>
        <h1>Excluir reunião</h1>
        <p>
            Esta ação remove permanentemente a reunião
            e os dados relacionados.
        </p>
    </div>

    <c:if test="${not empty erro}">
        <div class="delete-error" role="alert">
            <strong>Não foi possível concluir.</strong>
            <span><c:out value="${erro}"/></span>
        </div>
    </c:if>

    <c:if test="${not empty reuniao}">

        <section class="delete-card">

            <div class="delete-section-title">
                <span class="step-number">!</span>
                <div>
                    <h2>Confirme a exclusão</h2>
                    <p>Confira os dados antes de continuar.</p>
                </div>
            </div>

            <div class="delete-meeting">
                <span class="delete-meeting-label">
                    REUNIÃO SELECIONADA
                </span>

                <h3><c:out value="${reuniao.titulo}"/></h3>

                <p>
                    Organizada por
                    <c:out value="${reuniao.nomeProponente}"/>
                </p>

                <div class="delete-dates">
                    <span>
                        Início:
                        <c:out value="${reuniao.dataInicio}"/>
                    </span>

                    <span>
                        Fim:
                        <c:out value="${reuniao.dataFim}"/>
                    </span>
                </div>
            </div>

            <div class="delete-warning">
                <strong>Atenção: esta ação é irreversível.</strong>

                <p>Serão removidos permanentemente:</p>

                <ul>
                    <li>O cadastro da reunião</li>
                    <li>Todos os horários propostos</li>
                    <li>Os participantes e seus tokens individuais</li>
                    <li>As respostas de disponibilidade</li>
                    <li>O horário definitivo, caso já tenha sido escolhido</li>
                </ul>

                <p>
                    Os antigos tokens e links da reunião
                    não funcionarão mais.
                </p>
            </div>

            <form method="post" action="${excluirUrl}">

                <input type="hidden"
                       name="csrfToken"
                       value="<c:out value='${csrfToken}'/>">

                <label class="delete-check">
                    <input type="checkbox"
                           name="ciencia"
                           value="SIM"
                           required>

                    <span>
                        Estou ciente de que os dados desta
                        reunião serão apagados permanentemente.
                    </span>
                </label>

                <div class="delete-confirm">
                    <label for="confirmacao">
                        Digite <strong>EXCLUIR</strong> para confirmar:
                    </label>

                    <input type="text"
                           id="confirmacao"
                           name="confirmacao"
                           maxlength="7"
                           pattern="EXCLUIR"
                           title="Digite EXCLUIR em letras maiúsculas"
                           autocomplete="off"
                           placeholder="EXCLUIR"
                           required>
                </div>

                <div class="delete-actions">
                    <button type="submit" class="delete-button">
                        Excluir reunião permanentemente
                    </button>

                    <a class="delete-cancel" href="${convidadosUrl}">
                        Cancelar e voltar
                    </a>
                </div>
            </form>

        </section>

    </c:if>
</main>
</body>
</html>