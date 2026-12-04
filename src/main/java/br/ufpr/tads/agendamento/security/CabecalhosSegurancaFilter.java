package br.ufpr.tads.agendamento.security;

import java.io.IOException;

import jakarta.servlet.DispatcherType;
import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebFilter(
        filterName = "CabecalhosSegurancaFilter",
        urlPatterns = "/*",
        dispatcherTypes = {
                DispatcherType.REQUEST,
                DispatcherType.ERROR
        }
)
public final class CabecalhosSegurancaFilter implements Filter {

    private static final String POLITICA_CONTEUDO =
            "frame-ancestors 'none'; "
            + "object-src 'none'; "
            + "base-uri 'self'; "
            + "form-action 'self'";

    @Override
    public void doFilter(
            ServletRequest request,
            ServletResponse response,
            FilterChain chain)
            throws IOException, ServletException {

        if (request instanceof HttpServletRequest requisicao
                && response instanceof HttpServletResponse resposta) {

            configurarCabecalhos(requisicao, resposta);
        }

        chain.doFilter(request, response);
    }

    private void configurarCabecalhos(
            HttpServletRequest request,
            HttpServletResponse response) {

        response.setHeader("X-Content-Type-Options", "nosniff");
        response.setHeader("X-Frame-Options", "DENY");
        response.setHeader("Referrer-Policy", "no-referrer");

        response.setHeader(
                "Permissions-Policy",
                "camera=(), microphone=(), geolocation=()");

        if (!response.containsHeader("Content-Security-Policy")) {
            response.setHeader(
                    "Content-Security-Policy",
                    POLITICA_CONTEUDO);
        }

        String caminho = request.getRequestURI();
        String contexto = request.getContextPath();

        boolean arquivoEstatico =
                caminho.startsWith(contexto + "/assets/");

        if (!arquivoEstatico) {
            response.setHeader(
                    "Cache-Control",
                    "no-store, max-age=0");

            response.setHeader("Pragma", "no-cache");
        }
    }
}