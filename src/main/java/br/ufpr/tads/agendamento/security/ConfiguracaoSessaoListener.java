package br.ufpr.tads.agendamento.security;

import br.ufpr.tads.agendamento.util.PoliticaAmbiente;

import jakarta.servlet.ServletContext;
import jakarta.servlet.ServletContextEvent;
import jakarta.servlet.ServletContextListener;
import jakarta.servlet.SessionCookieConfig;
import jakarta.servlet.annotation.WebListener;

@WebListener
public final class ConfiguracaoSessaoListener
        implements ServletContextListener {

    @Override
    public void contextInitialized(ServletContextEvent evento) {

        configurarCookies(
                evento.getServletContext(),
                System.getenv("APP_ENV"));
    }

    void configurarCookies(
            ServletContext contexto,
            String ambiente) {

        if (!PoliticaAmbiente.emProducao(ambiente)) {
            return;
        }

        SessionCookieConfig cookies =
                contexto.getSessionCookieConfig();

        cookies.setHttpOnly(true);
        cookies.setSecure(true);
    }
}