<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:url value="/assets/css/agenda.css" var="cssUrl"/>
<c:url value="/assets/js/convidados.js" var="jsUrl"/>
<c:url value="/reunioes/convidados" var="convidadosUrl"/>
<c:url value="/reunioes/nova" var="novaUrl"/>
<!DOCTYPE html>
<html lang="pt-BR">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <meta name="theme-color" content="#0e2039">
    <title>Gerenciar convidados | Agenda</title>
    <link rel="stylesheet" href="${cssUrl}">
    <script src="${jsUrl}" defer></script>
    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/assets/css/acessibilidade.css">
    <script src="${pageContext.request.contextPath}/assets/js/acessibilidade.js"
            defer></script>
</head>
<body>
<div class="guests-shell">
    <header class="guests-header">
        <div class="guests-header-inner">
            <a class="brand" href="${novaUrl}">
                <span class="brand-icon">A</span>
                <span>Agenda<span class="brand-dot">.</span></span>
            </a>
            <a class="guests-header-link" href="${novaUrl}">
                Nova reunião
            </a>
        </div>
    </header>

    <main class="guests-main">
        <div class="guests-intro">
            <span class="eyebrow dark">PAINEL ADMINISTRATIVO</span>
            <h1>Gerenciar convidados</h1>
            <p>Organize os participantes e acompanhe o andamento da reunião.</p>
        </div>

        <c:if test="${not empty erro}">
            <div class="alert" role="alert">
                <strong>Não foi possível continuar.</strong>
                <span><c:out value="${erro}"/></span>
            </div>
        </c:if>

        <c:if test="${not empty mensagem}">
            <div class="guests-success" role="status">
                <c:out value="${mensagem}"/>
            </div>
        </c:if>

        <c:choose>
            <c:when test="${empty reuniao}">
                <section class="form-card guests-login">
                    <div class="section-head">
                        <span class="step-number">01</span>
                        <div>
                            <h3>Acesso administrativo</h3>
                            <p>Entre com o token da reunião.</p>
                        </div>
                    </div>

                    <p class="guests-muted">
                        Use o token administrativo exibido quando você criou
                        a reunião. Ele não deve ser compartilhado com convidados.
                    </p>

                    <form method="post" action="${convidadosUrl}">
                        <input type="hidden" name="acao" value="acessar">
                        <input type="hidden" name="csrfToken"
                               value="<c:out value='${csrfToken}'/>">

                        <div class="field">
                            <label for="tokenAdmin">Token administrativo</label>
                            <input id="tokenAdmin" type="password"
                                   name="tokenAdmin" maxlength="36"
                                   autocomplete="off" required
                                   placeholder="Cole seu token administrativo">
                        </div>

                        <button class="primary-button" type="submit">
                            Acessar gerenciamento
                            <span aria-hidden="true">→</span>
                        </button>
                    </form>
                </section>
            </c:when>

            <c:otherwise>
                <a class="guests-results-link"
   href="${pageContext.request.contextPath}/reunioes/finalizar">
    Escolher horário definitivo
</a>

<section class="guests-danger-zone">
    <div>
        <span class="guests-danger-label">ZONA DE PERIGO</span>
        <h3>Excluir reunião</h3>
        <p>
            Remove permanentemente a reunião,
            os convidados e as respostas.
        </p>
    </div>

    <a class="guests-delete-link"
       href="${pageContext.request.contextPath}/reunioes/excluir">
        Excluir reunião
    </a>
</section>

<section class="guests-meeting">
    <a class="guests-results-link"
       href="${pageContext.request.contextPath}/reunioes/resultado">
        Consultar resultados da reunião
    </a>
                    <div class="guests-meeting-heading">
                        <div>
                            <span class="eyebrow dark">REUNIÃO SELECIONADA</span>
                            <h2><c:out value="${reuniao.titulo}"/></h2>
                            <p>Organizada por
                                <c:out value="${reuniao.nomeProponente}"/>
                            </p>
                        </div>

                        <c:choose>
                            <c:when test="${finalizada}">
                                <span class="guests-status closed">Finalizada</span>
                            </c:when>
                            <c:otherwise>
                                <span class="guests-status open">Aberta</span>
                            </c:otherwise>
                        </c:choose>
                    </div>

                    <form method="post" action="${convidadosUrl}">
                        <input type="hidden" name="acao" value="sair">
                        <input type="hidden" name="csrfToken"
                               value="<c:out value='${csrfToken}'/>">
                        <button type="submit" class="guests-logout">
                            Encerrar acesso administrativo
                        </button>
                    </form>
                </section>

                <c:choose>
                    <c:when test="${finalizada}">
                        <div class="guests-notice">
                            Esta reunião já foi finalizada. Não é possível
                            adicionar novos convidados.
                        </div>
                    </c:when>
                    <c:otherwise>
                        <section class="form-card guests-section">
                            <div class="section-head">
                                <span class="step-number">02</span>
                                <div>
                                    <h3>Adicionar convidado</h3>
                                    <p>Cadastre uma pessoa para participar da reunião.</p>
                                </div>
                            </div>

                            <form method="post" action="${convidadosUrl}">
                                <input type="hidden" name="acao" value="adicionar">
                                <input type="hidden" name="csrfToken"
                                       value="<c:out value='${csrfToken}'/>">

                                <div class="form-grid">
                                    <div class="field">
                                        <label for="nome">Nome do convidado</label>
                                        <input id="nome" name="nome"
                                               type="text" maxlength="100"
                                               placeholder="Nome completo">
                                    </div>

                                    <div class="field">
                                        <label for="email">E-mail <span>*</span></label>
                                        <input id="email" name="email"
                                               type="email" maxlength="254"
                                               placeholder="convidado@exemplo.com"
                                               required>
                                    </div>
                                </div>

                                <div class="guests-form-actions">
                                    <button class="primary-button" type="submit">
                                        Adicionar convidado
                                        <span aria-hidden="true">+</span>
                                    </button>
                                </div>
                            </form>
                        </section>
                    </c:otherwise>
                </c:choose>

                <section class="form-card guests-section">
                    <div class="section-head">
                        <span class="step-number">03</span>
                        <div>
                            <h3>Participantes cadastrados</h3>
                            <p>Confira os convidados e seus acessos individuais.</p>
                        </div>
                    </div>

                    <c:choose>
                        <c:when test="${empty participantes}">
                            <p class="guests-muted">
                                Ainda não existem participantes cadastrados.
                            </p>
                        </c:when>
                        <c:otherwise>
                            <div class="guests-table-wrap">
                                <table class="guests-table">
                                    <thead>
                                    <tr>
                                        <th>Participante</th>
                                        <th>Disponibilidade</th>
                                        <th>Convite</th>
                                        <th>Token individual</th>
                                    </tr>
                                    </thead>
                                    <tbody>
                                    <c:forEach var="p" items="${participantes}">
                                        <tr>
                                            <td>
                                                <strong><c:out value="${p.nome}"/></strong>
                                                <c:if test="${p.proponente}">
                                                    <span class="guests-tag">Proponente</span>
                                                </c:if>
                                                <span class="guests-email">
                                                    <c:out value="${p.email}"/>
                                                </span>
                                            </td>
                                            <td>
                                                <c:choose>
                                                    <c:when test="${not empty p.respondidoEm}">
                                                        <span class="guests-status open">Respondeu</span>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <span class="guests-status pending">Pendente</span>
                                                    </c:otherwise>
                                                </c:choose>
                                            </td>
                                            <td>
                                                <c:choose>
                                                    <c:when test="${not empty p.emailEnviadoEm}">
                                                        <span class="guests-status open">Enviado</span>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <span class="guests-status pending">Não enviado</span>
                                                    </c:otherwise>
                                                </c:choose>
                                            </td>
                                            <td>
                                                <code class="guests-token">
                                                    <c:out value="${p.token}"/>
                                                </code>
                                                <button type="button"
                                                        class="guests-copy"
                                                        data-token="<c:out value='${p.token}'/>">
                                                    Copiar token
                                                </button>
                                                <button type="button"
                                                        class="guests-invite-copy"
                                                        data-token="<c:out value='${p.token}'/>"
                                                        data-nome="<c:out value='${p.nome}'/>"
                                                        data-email="<c:out value='${p.email}'/>"
                                                        data-reuniao="<c:out value='${reuniao.titulo}'/>"
                                                        data-url="<c:out value='${pageContext.request.contextPath}'/>/reunioes/disponibilidade">
                                                    Copiar convite completo
                                                </button>
                                            </td>
                                        </tr>
                                    </c:forEach>
                                    </tbody>
                                </table>
                            </div>
                            <p class="guests-copy-message" id="copyMessage"
                               role="status" aria-live="polite"></p>
                        </c:otherwise>
                    </c:choose>
                </section>

                <div class="guests-notice">
                    Cada participante possui um token individual.
                    Compartilhe-o apenas com a pessoa correspondente.
                    A página de disponibilidade já está disponível.
                    <a class="secondary-link"
                       href="${pageContext.request.contextPath}/reunioes/disponibilidade">
                        Abrir página de disponibilidade
                    </a>
                    <p>
                        Você já pode copiar convites individuais
                        ou processar os envios pelo servidor.
                    </p>

                    <c:if test="${not finalizada}">
                        <section class="guests-mail-actions">
                            <h3>Enviar convites pendentes</h3>

                            <p>
                                No modo de simulação, nenhuma mensagem
                                é enviada de verdade. Para entregas reais,
                                o servidor precisa estar configurado em SMTP.
                            </p>

                            <form method="post"
                                  action="${pageContext.request.contextPath}/reunioes/enviar-convites">

                                <input type="hidden"
                                       name="csrfToken"
                                       value="<c:out value='${csrfToken}'/>">

                                <label class="guests-mail-confirm">
                                    <input type="checkbox"
                                           name="confirmacaoEnvio"
                                           value="ENVIAR"
                                           required>

                                    <span>
                                        Confirmo o processamento dos
                                        convites pendentes desta reunião.
                                    </span>
                                </label>

                                <button type="submit"
                                        class="guests-mail-send">
                                    Processar convites pendentes
                                </button>
                            </form>
                        </section>
                    </c:if>
                </div>
            </c:otherwise>
        </c:choose>
    </main>
</div>
</body>
</html>