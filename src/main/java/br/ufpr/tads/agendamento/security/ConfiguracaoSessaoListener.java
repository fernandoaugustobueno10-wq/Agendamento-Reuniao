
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

    private static final String SAME_SITE = "SameSite";
    private static final String SAME_SITE_LAX = "Lax";

    @Override
    public void contextInitialized(ServletContextEvent evento) {
        configurarCookies(
                evento.getServletContext(),
                System.getenv("APP_ENV"));
    }

    void configurarCookies(
            ServletContext contexto,
            String ambiente) {

        boolean producao =
                PoliticaAmbiente.emProducao(ambiente);

        SessionCookieConfig cookies =
                contexto.getSessionCookieConfig();

        cookies.setAttribute(SAME_SITE, SAME_SITE_LAX);

        if (producao) {
            cookies.setHttpOnly(true);
            cookies.setSecure(true);
        }
    }
}
