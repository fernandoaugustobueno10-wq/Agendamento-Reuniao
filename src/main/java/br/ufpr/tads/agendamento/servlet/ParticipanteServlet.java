
package br.ufpr.tads.agendamento.servlet;

import java.io.IOException;
import java.sql.SQLException;
import java.util.UUID;
import java.util.regex.Pattern;

import br.ufpr.tads.agendamento.dao.jdbc.ReuniaoDAOImpl;
import br.ufpr.tads.agendamento.model.Reuniao;
import br.ufpr.tads.agendamento.security.LimiteTentativasAcesso;
import br.ufpr.tads.agendamento.service.FinalizacaoService;
import br.ufpr.tads.agendamento.service.ParticipanteService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/reunioes/convidados")
public class ParticipanteServlet extends HttpServlet {

    private static final int HTTP_MUITAS_TENTATIVAS = 429;
    private static final Pattern PADRAO_TOKEN_ADMIN = Pattern.compile(
            "[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-"
            + "[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-"
            + "[0-9a-fA-F]{12}");

    private final LimiteTentativasAcesso limiteTentativas =
            new LimiteTentativasAcesso();

    private final ParticipanteService participanteService =
            new ParticipanteService();

    private final FinalizacaoService finalizacaoService =
            new FinalizacaoService();

    private final ReuniaoDAOImpl reuniaoDAO =
            new ReuniaoDAOImpl();

    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        configurarResposta(response);

        HttpSession sessao = request.getSession(false);
        Long reuniaoId = obterReuniaoId(sessao);

        if (reuniaoId == null) {
            abrirPagina(request, response);
            return;
        }

        try {
            Reuniao reuniao =
                    reuniaoDAO.buscarPorId(reuniaoId);

            if (reuniao == null) {
                sessao.removeAttribute("adminReuniaoId");

                request.setAttribute(
                        "erro",
                        "Reuniao nao encontrada.");

                abrirPagina(request, response);
                return;
            }

            Long horarioDefinitivoId =
                    finalizacaoService.buscarHorarioDefinitivo(
                            reuniaoId);

            boolean finalizada =
                    horarioDefinitivoId != null;

            request.setAttribute("reuniao", reuniao);

            request.setAttribute(
                    "finalizada",
                    finalizada);

            request.setAttribute(
                    "participantes",
                    participanteService.listarPorReuniao(
                            reuniaoId));

            String csrfToken =
                    (String) sessao.getAttribute(
                            "csrfConvidados");

            if (csrfToken == null) {
                csrfToken = UUID.randomUUID().toString();

                sessao.setAttribute(
                        "csrfConvidados",
                        csrfToken);
            }

            request.setAttribute("csrfToken", csrfToken);

            Object mensagem =
                    sessao.getAttribute("mensagemConvidados");

            if (mensagem != null) {
                request.setAttribute(
                        "mensagem",
                        mensagem);

                sessao.removeAttribute(
                        "mensagemConvidados");
            }

            abrirPagina(request, response);

        } catch (SQLException e) {

            registrarErro(e);

            request.setAttribute(
                    "erro",
                    "Nao foi possivel consultar os convidados.");

            abrirPagina(request, response);
        }
    }

    @Override
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        configurarResposta(response);

        if (!csrfValido(request)) {
            response.sendError(
                    HttpServletResponse.SC_FORBIDDEN,
                    "Formulario invalido ou expirado.");
            return;
        }

        String acao = request.getParameter("acao");

        if ("acessar".equals(acao)) {
            acessarGerenciamento(request, response);
            return;
        }

        if ("adicionar".equals(acao)) {
            adicionarConvidado(request, response);
            return;
        }

        if ("sair".equals(acao)) {
            sair(request, response);
            return;
        }

        response.sendError(
                HttpServletResponse.SC_BAD_REQUEST,
                "Acao invalida.");
    }

    private void acessarGerenciamento(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        String origem = request.getRemoteAddr();
        long esperaSegundos = limiteTentativas.registrarTentativa(origem);

        if (esperaSegundos > 0) {
            response.setHeader(
                    "Retry-After", Long.toString(esperaSegundos));
            response.sendError(
                    HTTP_MUITAS_TENTATIVAS,
                    "Muitas tentativas de acesso. Tente novamente mais tarde.");
            return;
        }

        String tokenAdmin = request.getParameter("tokenAdmin");

        if (tokenAdmin == null || tokenAdmin.isBlank()) {
            request.setAttribute(
                    "erro", "Informe o token administrativo.");
            abrirPagina(request, response);
            return;
        }

        if (tokenAdmin.length() > 64) {
            request.setAttribute(
                    "erro", "Token administrativo invalido.");
            abrirPagina(request, response);
            return;
        }

        tokenAdmin = tokenAdmin.trim();

        if (!PADRAO_TOKEN_ADMIN.matcher(tokenAdmin).matches()) {
            request.setAttribute(
                    "erro", "Token administrativo invalido.");
            abrirPagina(request, response);
            return;
        }

        try {
            Reuniao reuniao =
                    reuniaoDAO.buscarPorTokenAdmin(tokenAdmin);

            if (reuniao == null) {
                request.setAttribute(
                        "erro", "Token administrativo invalido.");
                abrirPagina(request, response);
                return;
            }

            limiteTentativas.registrarSucesso(origem);
            HttpSession sessao = request.getSession();

            request.changeSessionId();

            sessao.setAttribute(
                    "adminReuniaoId",
                    reuniao.getId());

            sessao.removeAttribute("csrfConvidados");

            response.sendRedirect(
                    request.getContextPath()
                    + "/reunioes/convidados");

        } catch (SQLException e) {

            registrarErro(e);

            request.setAttribute(
                    "erro",
                    "Nao foi possivel acessar a reuniao.");

            abrirPagina(request, response);
        }
    }

    private void adicionarConvidado(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession sessao = request.getSession(false);
        Long reuniaoId = obterReuniaoId(sessao);

        if (reuniaoId == null) {

            response.sendError(
                    HttpServletResponse.SC_FORBIDDEN,
                    "Acesso administrativo necessario.");
            return;
        }

        String csrfEsperado =
                (String) sessao.getAttribute(
                        "csrfConvidados");

        String csrfRecebido =
                request.getParameter("csrfToken");

        if (csrfEsperado == null
                || !csrfEsperado.equals(csrfRecebido)) {

            response.sendError(
                    HttpServletResponse.SC_FORBIDDEN,
                    "Formulario invalido ou expirado.");
            return;
        }

        String nome = request.getParameter("nome");
        String email = request.getParameter("email");

        try {
            if (finalizacaoService.buscarHorarioDefinitivo(
                    reuniaoId) != null) {

                throw new IllegalArgumentException(
                        "Esta reuniao ja foi finalizada. "
                        + "Nao e possivel adicionar convidados.");
            }

            participanteService.cadastrar(
                    reuniaoId,
                    nome,
                    email,
                    false
            );

            sessao.setAttribute(
                    "mensagemConvidados",
                    "Convidado cadastrado com sucesso!");

            response.sendRedirect(
                    request.getContextPath()
                    + "/reunioes/convidados");

        } catch (IllegalArgumentException e) {

            request.setAttribute("erro", e.getMessage());

            doGet(request, response);

        } catch (SQLException e) {

            registrarErro(e);

            request.setAttribute(
                    "erro",
                    "Nao foi possivel cadastrar o convidado.");

            doGet(request, response);
        }
    }

    private void sair(
            HttpServletRequest request,
            HttpServletResponse response)
            throws IOException {

        HttpSession sessao = request.getSession(false);

        if (sessao == null) {
            response.sendError(
                    HttpServletResponse.SC_FORBIDDEN,
                    "Sessao administrativa inexistente.");
            return;
        }

        String csrfEsperado =
                (String) sessao.getAttribute("csrfConvidados");

        String csrfRecebido =
                request.getParameter("csrfToken");

        if (csrfEsperado == null
                || !csrfEsperado.equals(csrfRecebido)) {

            response.sendError(
                    HttpServletResponse.SC_FORBIDDEN,
                    "Formulario invalido ou expirado.");
            return;
        }

        // Encerra a sessao e invalida seus tokens.
        sessao.invalidate();

        response.sendRedirect(
                request.getContextPath()
                + "/reunioes/convidados");
    }

    private Long obterReuniaoId(HttpSession sessao) {

        if (sessao == null) {
            return null;
        }

        Object valor =
                sessao.getAttribute("adminReuniaoId");

        if (valor instanceof Long) {
            return (Long) valor;
        }

        return null;
    }

    private boolean csrfValido(HttpServletRequest request) {
        HttpSession sessao = request.getSession(false);

        if (sessao == null) {
            return false;
        }

        Object esperado = sessao.getAttribute("csrfConvidados");
        String recebido = request.getParameter("csrfToken");

        if (!(esperado instanceof String token) || recebido == null) {
            return false;
        }

        return java.security.MessageDigest.isEqual(
                token.getBytes(java.nio.charset.StandardCharsets.UTF_8),
                recebido.getBytes(java.nio.charset.StandardCharsets.UTF_8));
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

    private void abrirPagina(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession sessao = request.getSession();
        String csrfToken = (String) sessao.getAttribute("csrfConvidados");

        if (csrfToken == null) {
            csrfToken = UUID.randomUUID().toString();
            sessao.setAttribute("csrfConvidados", csrfToken);
        }

        request.setAttribute("csrfToken", csrfToken);

        request.getRequestDispatcher(
                "/WEB-INF/views/convidados.jsp")
                .forward(request, response);
    }

    private void registrarErro(SQLException e) {

        getServletContext().log(
                "Erro no gerenciamento de convidados. SQLState: " + e.getSQLState());
    }
}
