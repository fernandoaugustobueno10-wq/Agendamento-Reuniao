
package br.ufpr.tads.agendamento.security;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.lang.reflect.Proxy;
import java.util.concurrent.atomic.AtomicBoolean;
import java.util.concurrent.atomic.AtomicReference;

import jakarta.servlet.ServletContext;
import jakarta.servlet.SessionCookieConfig;

import org.junit.jupiter.api.Test;

class ConfiguracaoSessaoListenerTest {

    @Test
    void producaoDeveAtivarCookiesSeguros() {
        ContextoSimulado simulado = new ContextoSimulado();

        new ConfiguracaoSessaoListener()
                .configurarCookies(simulado.contexto, "production");

        assertTrue(simulado.secure.get());
        assertTrue(simulado.httpOnly.get());
        assertEquals("Lax", simulado.sameSite.get());
    }

    @Test
    void desenvolvimentoDevePreservarConfiguracaoLocal() {
        ContextoSimulado simulado = new ContextoSimulado();

        new ConfiguracaoSessaoListener()
                .configurarCookies(simulado.contexto, "development");

        assertFalse(simulado.secure.get());
        assertFalse(simulado.httpOnly.get());
        assertEquals("Lax", simulado.sameSite.get());
    }

    @Test
    void testesDevemConfigurarSameSite() {
        ContextoSimulado simulado = new ContextoSimulado();

        new ConfiguracaoSessaoListener()
                .configurarCookies(simulado.contexto, "test");

        assertEquals("Lax", simulado.sameSite.get());
        assertFalse(simulado.secure.get());
    }

    @Test
    void ambientePadraoDeveConfigurarSameSite() {
        ContextoSimulado simulado = new ContextoSimulado();

        new ConfiguracaoSessaoListener()
                .configurarCookies(simulado.contexto, null);

        assertEquals("Lax", simulado.sameSite.get());
        assertFalse(simulado.secure.get());
    }

    @Test
    void ambienteInvalidoDeveSerRejeitado() {
        ContextoSimulado simulado = new ContextoSimulado();

        assertThrows(
                IllegalArgumentException.class,
                () -> new ConfiguracaoSessaoListener()
                        .configurarCookies(
                                simulado.contexto,
                                "ambiente-invalido"));

        assertNull(simulado.sameSite.get());
        assertFalse(simulado.secure.get());
        assertFalse(simulado.httpOnly.get());
    }

    private static final class ContextoSimulado {

        private final AtomicBoolean secure =
                new AtomicBoolean(false);

        private final AtomicBoolean httpOnly =
                new AtomicBoolean(false);

        private final AtomicReference<String> sameSite =
                new AtomicReference<>();

        private final ServletContext contexto;

        private ContextoSimulado() {

            SessionCookieConfig cookies =
                    (SessionCookieConfig) Proxy.newProxyInstance(
                            SessionCookieConfig.class.getClassLoader(),
                            new Class<?>[]{SessionCookieConfig.class},
                            (proxy, metodo, argumentos) -> {

                                switch (metodo.getName()) {
                                    case "setSecure":
                                        secure.set(
                                                (Boolean) argumentos[0]);
                                        return null;

                                    case "setHttpOnly":
                                        httpOnly.set(
                                                (Boolean) argumentos[0]);
                                        return null;

                                    case "setAttribute":
                                        String nome =
                                                (String) argumentos[0];

                                        String valor =
                                                (String) argumentos[1];

                                        if (!"SameSite".equalsIgnoreCase(nome)) {
                                            throw new IllegalArgumentException(
                                                    "Atributo inesperado.");
                                        }

                                        sameSite.set(valor);
                                        return null;

                                    default:
                                        throw new UnsupportedOperationException(
                                                "Metodo nao esperado.");
                                }
                            });

            contexto = (ServletContext) Proxy.newProxyInstance(
                    ServletContext.class.getClassLoader(),
                    new Class<?>[]{ServletContext.class},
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
}
