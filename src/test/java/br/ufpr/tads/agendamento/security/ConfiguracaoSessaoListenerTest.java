package br.ufpr.tads.agendamento.security;

import static org.junit.jupiter.api.Assertions.*;

import java.lang.reflect.Proxy;
import java.util.concurrent.atomic.AtomicBoolean;

import jakarta.servlet.ServletContext;
import jakarta.servlet.SessionCookieConfig;

import org.junit.jupiter.api.Test;

class ConfiguracaoSessaoListenerTest {

    @Test
    void producaoDeveAtivarCookiesSeguros() {

        AtomicBoolean secure = new AtomicBoolean(false);
        AtomicBoolean httpOnly = new AtomicBoolean(false);

        ServletContext contexto =
                criarContexto(secure, httpOnly);

        new ConfiguracaoSessaoListener()
                .configurarCookies(contexto, "production");

        assertTrue(secure.get());
        assertTrue(httpOnly.get());
    }

    @Test
    void desenvolvimentoDevePreservarConfiguracaoLocal() {

        AtomicBoolean secure = new AtomicBoolean(false);
        AtomicBoolean httpOnly = new AtomicBoolean(false);

        ServletContext contexto =
                criarContexto(secure, httpOnly);

        new ConfiguracaoSessaoListener()
                .configurarCookies(contexto, "development");

        assertFalse(secure.get());
        assertFalse(httpOnly.get());
    }

    private ServletContext criarContexto(
            AtomicBoolean secure,
            AtomicBoolean httpOnly) {

        SessionCookieConfig cookies =
                (SessionCookieConfig) Proxy.newProxyInstance(
                        SessionCookieConfig.class.getClassLoader(),
                        new Class<?>[] {SessionCookieConfig.class},
                        (proxy, metodo, argumentos) -> {

                            if ("setSecure".equals(metodo.getName())) {
                                secure.set((Boolean) argumentos[0]);
                                return null;
                            }

                            if ("setHttpOnly".equals(metodo.getName())) {
                                httpOnly.set((Boolean) argumentos[0]);
                                return null;
                            }

                            throw new UnsupportedOperationException(
                                    "Metodo nao esperado.");
                        });

        return (ServletContext) Proxy.newProxyInstance(
                ServletContext.class.getClassLoader(),
                new Class<?>[] {ServletContext.class},
                (proxy, metodo, argumentos) -> {

                    if ("getSessionCookieConfig".equals(
                            metodo.getName())) {
                        return cookies;
                    }

                    throw new UnsupportedOperationException(
                            "Metodo nao esperado.");
                });
    }
}