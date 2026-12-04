package br.ufpr.tads.agendamento.servlet;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.sql.SQLException;
import java.time.LocalDate;
import java.time.LocalTime;
import java.util.Base64;

import br.ufpr.tads.agendamento.model.ModoDivisao;
import br.ufpr.tads.agendamento.model.Reuniao;
import br.ufpr.tads.agendamento.service.ReuniaoService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet(urlPatterns = {
        "/reunioes/nova",
        "/reunioes/criada"
})
public class NovaReuniaoServlet extends HttpServlet {

    private static final String CSRF_SESSION = "csrfNovaReuniao";
    private static final SecureRandom RANDOM = new SecureRandom();

    private final ReuniaoService reuniaoService = new ReuniaoService();

    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        configurarResposta(response);

        if ("/reunioes/criada".equals(request.getServletPath())) {
            mostrarConfirmacao(request, response);
            return;
        }

        abrirFormulario(request, response);
    }

    @Override
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        configurarResposta(response);
        request.setCharacterEncoding("UTF-8");

        if (!"/reunioes/nova".equals(request.getServletPath())) {
            response.sendError(HttpServletResponse.SC_METHOD_NOT_ALLOWED);
            return;
        }

        if (!validarCsrf(request)) {
            response.sendError(
                    HttpServletResponse.SC_FORBIDDEN,
                    "Formulario expirado ou requisicao invalida.");
            return;
        }

        try {
            Reuniao reuniao = montarReuniao(request);

            reuniaoService.criar(reuniao);

            HttpSession sessao = request.getSession(false);
            sessao.removeAttribute(CSRF_SESSION);
            sessao.setAttribute("reuniaoCriada", reuniao);

            response.sendRedirect(
                    request.getContextPath() + "/reunioes/criada");

        } catch (IllegalArgumentException e) {
            request.setAttribute("erro", e.getMessage());
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            abrirFormulario(request, response);

        } catch (SQLException e) {
            getServletContext().log(
                    "Falha ao salvar reuniao. Estado SQL: "
                    + e.getSQLState());

            request.setAttribute(
                    "erro",
                    "Nao foi possivel cadastrar a reuniao. "
                    + "Confira os dados e tente novamente.");

            response.setStatus(
                    HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            abrirFormulario(request, response);
        }
    }

    private Reuniao montarReuniao(HttpServletRequest request) {
        Reuniao reuniao = new Reuniao();

        reuniao.setTitulo(campo(request, "titulo", 150, true));
        reuniao.setDescricao(campo(request, "descricao", 1000, false));
        reuniao.setLocalReuniao(campo(request, "localReuniao", 200, false));
        reuniao.setNomeProponente(
                campo(request, "nomeProponente", 100, true));
        reuniao.setEmailProponente(
                campo(request, "emailProponente", 254, true));

        try {
            reuniao.setDataInicio(
                    LocalDate.parse(campo(request, "dataInicio", 10, true)));

            reuniao.setDataFim(
                    LocalDate.parse(campo(request, "dataFim", 10, true)));

            reuniao.setModoDivisao(
                    ModoDivisao.valueOf(
                            campo(request, "modoDivisao", 10, true)));

            if (reuniao.getModoDivisao() == ModoDivisao.HORAS) {
                reuniao.setHoraInicio(LocalTime.parse(
                        campo(request, "horaInicio", 5, true)));

                reuniao.setHoraFim(LocalTime.parse(
                        campo(request, "horaFim", 5, true)));

                reuniao.setDuracaoMinutos(Integer.valueOf(
                        campo(request, "duracaoMinutos", 5, true)));
            }
        } catch (RuntimeException e) {
            throw new IllegalArgumentException(
                    "Confira as datas, o modo de divisao e os horarios.");
        }

        return reuniao;
    }

    private String campo(
            HttpServletRequest request,
            String nome,
            int limite,
            boolean obrigatorio) {

        String valor = request.getParameter(nome);

        if (valor == null) {
            valor = "";
        }

        valor = valor.trim();

        if (obrigatorio && valor.isEmpty()) {
            throw new IllegalArgumentException(
                    "Preencha todos os campos obrigatorios.");
        }

        if (valor.length() > limite) {
            throw new IllegalArgumentException(
                    "Um dos campos ultrapassou o tamanho permitido.");
        }

        return valor;
    }

    private void abrirFormulario(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession sessao = request.getSession();

        String token = (String) sessao.getAttribute(CSRF_SESSION);

        if (token == null) {
            byte[] bytes = new byte[32];
            RANDOM.nextBytes(bytes);

            token = Base64.getUrlEncoder()
                    .withoutPadding()
                    .encodeToString(bytes);

            sessao.setAttribute(CSRF_SESSION, token);
        }

        request.setAttribute("csrfToken", token);

        request.getRequestDispatcher(
                "/WEB-INF/views/nova-reuniao.jsp")
                .forward(request, response);
    }

    private boolean validarCsrf(HttpServletRequest request) {
        HttpSession sessao = request.getSession(false);

        if (sessao == null) {
            return false;
        }

        Object esperado = sessao.getAttribute(CSRF_SESSION);
        String recebido = request.getParameter("csrfToken");

        if (!(esperado instanceof String token)
                || recebido == null) {
            return false;
        }

        return MessageDigest.isEqual(
                token.getBytes(StandardCharsets.UTF_8),
                recebido.getBytes(StandardCharsets.UTF_8));
    }

    private void mostrarConfirmacao(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession sessao = request.getSession(false);
        Reuniao reuniao = null;

        if (sessao != null) {
            reuniao = (Reuniao) sessao.getAttribute("reuniaoCriada");
            sessao.removeAttribute("reuniaoCriada");
        }

        if (reuniao == null) {
            response.sendRedirect(
                    request.getContextPath() + "/reunioes/nova");
            return;
        }

        request.setAttribute("reuniao", reuniao);

        request.getRequestDispatcher(
                "/WEB-INF/views/reuniao-criada.jsp")
                .forward(request, response);
    }

    private void configurarResposta(HttpServletResponse response) {
        response.setCharacterEncoding("UTF-8");
        response.setHeader("Cache-Control", "no-store");
        response.setHeader("Referrer-Policy", "no-referrer");
        response.setHeader("X-Content-Type-Options", "nosniff");
        response.setHeader(
                "Content-Security-Policy",
                "default-src 'self'; "
                + "script-src 'self'; "
                + "style-src 'self'; "
                + "img-src 'self' data:; "
                + "object-src 'none'; "
                + "base-uri 'self'; "
                + "frame-ancestors 'none'; "
                + "form-action 'self'");
    }
}