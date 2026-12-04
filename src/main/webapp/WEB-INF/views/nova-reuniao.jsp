<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:url value="/assets/css/agenda.css" var="cssUrl"/>
<c:url value="/assets/js/nova-reuniao.js" var="jsUrl"/>
<c:url value="/reunioes/nova" var="formUrl"/>
<!DOCTYPE html>
<html lang="pt-BR">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <meta name="theme-color" content="#0e2039">
    <title>Nova reunião | Agenda</title>
    <link rel="stylesheet" href="${cssUrl}">
    <script src="${jsUrl}" defer></script>
    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/assets/css/acessibilidade.css">
    <script src="${pageContext.request.contextPath}/assets/js/acessibilidade.js"
            defer></script>
</head>
<body>
    <div class="app-shell">
        <aside class="sidebar">
            <a class="brand" href="${formUrl}" aria-label="Agenda - início">
                <span class="brand-icon">A</span>
                <span>Agenda<span class="brand-dot">.</span></span>
            </a>

            <div class="sidebar-content">
                <span class="eyebrow">PLANEJE EM CONJUNTO</span>
                <h1>Encontre o melhor momento para todos.</h1>
                <p>Crie uma reunião, defina os horários possíveis e organize a participação de maneira simples.</p>

                <div class="feature-list">
                    <div><span class="feature-number">01</span> Defina os detalhes</div>
                    <div><span class="feature-number">02</span> Escolha os horários</div>
                    <div><span class="feature-number">03</span> Compartilhe a reunião</div>
                </div>
            </div>

            <p class="sidebar-footer">Agendamento de Reuniões</p>
        </aside>

        <main class="main-content">
            <div class="topline">
                <span class="status-dot"></span>
                NOVO AGENDAMENTO
            </div>

            <div class="page-header">
                <span class="eyebrow dark">CADASTRO DE REUNIÃO</span>
                <h2>Criar uma reunião</h2>
                <p>Preencha as informações abaixo para começar a organizar seu encontro.</p>
            </div>

            <c:if test="${not empty erro}">
                <div class="alert" role="alert">
                    <strong>Não foi possível continuar.</strong>
                    <span><c:out value="${erro}"/></span>
                </div>
            </c:if>

            <form action="${formUrl}" method="post" class="meeting-form">
                <input type="hidden" name="csrfToken"
                       value="<c:out value='${csrfToken}'/>">

                <section class="form-card">
                    <div class="section-head">
                        <span class="step-number">01</span>
                        <div>
                            <h3>Informações da reunião</h3>
                            <p>Comece pelo essencial.</p>
                        </div>
                    </div>

                    <div class="field">
                        <label for="titulo">Título da reunião <span>*</span></label>
                        <input id="titulo" name="titulo" type="text"
                               maxlength="150" required
                               placeholder="Ex.: Planejamento do projeto"
                               value="<c:out value='${param.titulo}'/>">
                    </div>

                    <div class="field">
                        <label for="descricao">Descrição</label>
                        <textarea id="descricao" name="descricao"
                                  maxlength="1000" rows="3"
                                  placeholder="Descreva brevemente o objetivo da reunião"><c:out value="${param.descricao}"/></textarea>
                    </div>

                    <div class="field">
                        <label for="localReuniao">Local da reunião</label>
                        <input id="localReuniao" name="localReuniao"
                               type="text" maxlength="200"
                               placeholder="Ex.: Sala 04 ou reunião online"
                               value="<c:out value='${param.localReuniao}'/>">
                    </div>
                </section>

                <section class="form-card">
                    <div class="section-head">
                        <span class="step-number">02</span>
                        <div>
                            <h3>Dados do proponente</h3>
                            <p>Quem está organizando este encontro?</p>
                        </div>
                    </div>

                    <div class="form-grid">
                        <div class="field">
                            <label for="nomeProponente">Nome completo <span>*</span></label>
                            <input id="nomeProponente" name="nomeProponente"
                                   type="text" maxlength="100" required
                                   autocomplete="name"
                                   placeholder="Seu nome"
                                   value="<c:out value='${param.nomeProponente}'/>">
                        </div>

                        <div class="field">
                            <label for="emailProponente">E-mail <span>*</span></label>
                            <input id="emailProponente" name="emailProponente"
                                   type="email" maxlength="254" required
                                   autocomplete="email"
                                   placeholder="voce@exemplo.com"
                                   value="<c:out value='${param.emailProponente}'/>">
                        </div>
                    </div>
                </section>

                <section class="form-card">
                    <div class="section-head">
                        <span class="step-number">03</span>
                        <div>
                            <h3>Datas e horários</h3>
                            <p>Configure as opções que serão disponibilizadas.</p>
                        </div>
                    </div>

                    <div class="form-grid">
                        <div class="field">
                            <label for="dataInicio">Data inicial <span>*</span></label>
                            <input id="dataInicio" name="dataInicio"
                                   type="date" required
                                   value="<c:out value='${param.dataInicio}'/>">
                        </div>

                        <div class="field">
                            <label for="dataFim">Data final <span>*</span></label>
                            <input id="dataFim" name="dataFim"
                                   type="date" required
                                   value="<c:out value='${param.dataFim}'/>">
                        </div>
                    </div>

                    <div class="field">
                        <label for="modoDivisao">Como dividir os horários? <span>*</span></label>
                        <select id="modoDivisao" name="modoDivisao" required>
                            <option value="DIA" ${param.modoDivisao eq 'DIA' ? 'selected' : ''}>Um horário por dia</option>
                            <option value="PERIODOS" ${param.modoDivisao eq 'PERIODOS' ? 'selected' : ''}>Manhã, tarde e noite</option>
                            <option value="HORAS" ${param.modoDivisao eq 'HORAS' ? 'selected' : ''}>Intervalos personalizados</option>
                        </select>
                        <p class="field-hint" id="modoAjuda">Cada dia do intervalo será uma opção de disponibilidade.</p>
                    </div>

                    <div class="time-panel" id="camposHoras">
                        <div class="form-grid three-cols">
                            <div class="field">
                                <label for="horaInicio">Hora inicial</label>
                                <input id="horaInicio" name="horaInicio"
                                       type="time"
                                       value="<c:out value='${param.horaInicio}'/>">
                            </div>

                            <div class="field">
                                <label for="horaFim">Hora final</label>
                                <input id="horaFim" name="horaFim"
                                       type="time"
                                       value="<c:out value='${param.horaFim}'/>">
                            </div>

                            <div class="field">
                                <label for="duracaoMinutos">Duração (min)</label>
                                <input id="duracaoMinutos" name="duracaoMinutos"
                                       type="number" min="1" max="99999"
                                       placeholder="60"
                                       value="<c:out value='${param.duracaoMinutos}'/>">
                            </div>
                        </div>
                    </div>
                </section>

                <div class="form-footer">
                    <p><span>*</span> Campos obrigatórios</p>
                    <button type="submit" class="primary-button">
                        Criar reunião <span aria-hidden="true">→</span>
                    </button>
                </div>
            </form>
        </main>
    </div>
</body>
</html>