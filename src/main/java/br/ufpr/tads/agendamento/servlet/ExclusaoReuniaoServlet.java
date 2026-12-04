package br.ufpr.tads.agendamento.servlet;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.sql.SQLException;
import java.util.UUID;

import br.ufpr.tads.agendamento.dao.jdbc.ReuniaoDAOImpl;
import br.ufpr.tads.agendamento.model.Reuniao;
import br.ufpr.tads.agendamento.service.ExclusaoReuniaoService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/reunioes/excluir")
public class ExclusaoReuniaoServlet extends HttpServlet {

    private final ExclusaoReuniaoService exclusaoService =
            new ExclusaoReuniaoService();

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
            response.sendRedirect(
                    request.getContextPath()
                    + "/reunioes/convidados");
            return;
        }

        try {
            Reuniao reuniao = reuniaoDAO.buscarPorId(reuniaoId);

            if (reuniao == null) {
                sessao.removeAttribute("adminReuniaoId");
                sessao.removeAttribute("csrfExclusao");

                response.sendRedirect(
                        request.getContextPath()
                        + "/reunioes/convidados");
                return;
            }

            String csrfToken =
                    (String) sessao.getAttribute("csrfExclusao");

            if (csrfToken == null) {
                csrfToken = UUID.randomUUID().toString();

                sessao.setAttribute("csrfExclusao", csrfToken);
            }

            request.setAttribute("reuniao", reuniao);
            request.setAttribute("csrfToken", csrfToken);

            abrirPagina(request, response);

        } catch (SQLException e) {
            registrarErro("Erro ao consultar reuniao para exclusao", e);

            response.sendError(
                    HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                    "Nao foi possivel consultar a reuniao.");
        }
    }

    @Override
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        configurarResposta(response);

        HttpSession sessao = request.getSession(false);
        Long reuniaoId = obterReuniaoId(sessao);

        if (reuniaoId == null) {
            response.sendError(
                    HttpServletResponse.SC_FORBIDDEN,
                    "Acesso administrativo necessario.");
            return;
        }

        String csrfEsperado =
                (String) sessao.getAttribute("csrfExclusao");

        String csrfRecebido = request.getParameter("csrfToken");

        if (!csrfValido(csrfEsperado, csrfRecebido)) {
            response.sendError(
                    HttpServletResponse.SC_FORBIDDEN,
                    "Formulario invalido ou expirado.");
            return;
        }

        String confirmacao = request.getParameter("confirmacao");
        String ciencia = request.getParameter("ciencia");

        if (!"EXCLUIR".equals(confirmacao)
                || !"SIM".equals(ciencia)) {

            request.setAttribute(
                    "erro",
                    "Marque a confirmacao e digite EXCLUIR.");

            doGet(request, response);
            return;
        }

        try {
            exclusaoService.excluir(reuniaoId);

            sessao.invalidate();

            response.sendRedirect(
                    request.getContextPath()
                    + "/reunioes/nova?excluida=1");

        } catch (IllegalArgumentException e) {
            request.setAttribute("erro", e.getMessage());
            doGet(request, response);

        } catch (SQLException e) {
            registrarErro("Erro ao excluir reuniao", e);

            request.setAttribute(
                    "erro",
                    "Nao foi possivel excluir a reuniao.");

            doGet(request, response);
        }
    }

    private boolean csrfValido(
            String esperado,
            String recebido) {

        if (esperado == null || recebido == null) {
            return false;
        }

        return MessageDigest.isEqual(
                esperado.getBytes(StandardCharsets.UTF_8),
                recebido.getBytes(StandardCharsets.UTF_8));
    }

    private Long obterReuniaoId(HttpSession sessao) {

        if (sessao == null) {
            return null;
        }

        Object valor = sessao.getAttribute("adminReuniaoId");

        if (valor instanceof Long reuniaoId
                && reuniaoId > 0) {
            return reuniaoId;
        }

        return null;
    }

    private void configurarResposta(HttpServletResponse response) {
        response.setCharacterEncoding("UTF-8");
        response.setHeader("Cache-Control", "no-store");
        response.setHeader("Pragma", "no-cache");
        response.setHeader("Referrer-Policy", "no-referrer");
        response.setHeader("X-Content-Type-Options", "nosniff");
        response.setHeader("X-Frame-Options", "DENY");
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

        request.getRequestDispatcher(
                "/WEB-INF/views/excluir-reuniao.jsp")
                .forward(request, response);
    }

    private void registrarErro(String mensagem, SQLException e) {
        getServletContext().log(
                mensagem + ". SQLState: " + e.getSQLState());
    }
}