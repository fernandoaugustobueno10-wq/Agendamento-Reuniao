package br.ufpr.tads.agendamento.security;

import static org.junit.jupiter.api.Assertions.*;

import java.lang.reflect.Proxy;
import java.util.Map;
import java.util.TreeMap;
import java.util.concurrent.atomic.AtomicBoolean;

import jakarta.servlet.FilterChain;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import org.junit.jupiter.api.Test;

class CabecalhosSegurancaFilterTest {

    private static final String CONTEXTO =
            "/agendamento-reuniao";

    @Test
    void paginaDinamicaDeveTerCabecalhosDeSeguranca()
            throws Exception {

        Map<String, String> headers = executar(
                CONTEXTO + "/reunioes/convidados",
                null);

        assertEquals("DENY", headers.get("X-Frame-Options"));
        assertEquals(
                "nosniff",
                headers.get("X-Content-Type-Options"));

        assertEquals(
                "no-referrer",
                headers.get("Referrer-Policy"));

        assertTrue(
                headers.get("Cache-Control").contains("no-store"));

        assertTrue(
                headers.get("Content-Security-Policy")
                        .contains("frame-ancestors 'none'"));
    }

    @Test
    void recursoEstaticoNaoDeveReceberNoStoreObrigatorio()
            throws Exception {

        Map<String, String> headers = executar(
                CONTEXTO + "/assets/css/agenda.css",
                null);

        assertFalse(headers.containsKey("Cache-Control"));

        assertEquals(
                "nosniff",
                headers.get("X-Content-Type-Options"));
    }

    @Test
    void devePreservarPoliticaCspJaDefinida()
            throws Exception {

        String existente =
                "default-src 'self'; frame-ancestors 'none'";

        Map<String, String> headers = executar(
                CONTEXTO + "/reunioes/resultado",
                existente);

        assertEquals(
                existente,
                headers.get("Content-Security-Policy"));
    }

    private Map<String, String> executar(
            String caminho,
            String cspExistente) throws Exception {

        Map<String, String> headers =
                new TreeMap<>(String.CASE_INSENSITIVE_ORDER);

        if (cspExistente != null) {
            headers.put("Content-Security-Policy", cspExistente);
        }

        HttpServletRequest request =
                (HttpServletRequest) Proxy.newProxyInstance(
                        HttpServletRequest.class.getClassLoader(),
                        new Class<?>[] {HttpServletRequest.class},
                        (proxy, metodo, argumentos) -> {

                            if ("getRequestURI".equals(
                                    metodo.getName())) {
                                return caminho;
                            }

                            if ("getContextPath".equals(
                                    metodo.getName())) {
                                return CONTEXTO;
                            }

                            throw new UnsupportedOperationException(
                                    "Metodo nao esperado.");
                        });

        HttpServletResponse response =
                (HttpServletResponse) Proxy.newProxyInstance(
                        HttpServletResponse.class.getClassLoader(),
                        new Class<?>[] {HttpServletResponse.class},
                        (proxy, metodo, argumentos) -> {

                            if ("setHeader".equals(
                                    metodo.getName())) {

                                headers.put(
                                        (String) argumentos[0],
                                        (String) argumentos[1]);

                                return null;
                            }

                            if ("containsHeader".equals(
                                    metodo.getName())) {

                                return headers.containsKey(
                                        (String) argumentos[0]);
                            }

                            throw new UnsupportedOperationException(
                                    "Metodo nao esperado.");
                        });

        AtomicBoolean executouCadeia =
                new AtomicBoolean(false);

        FilterChain chain = (requisicao, resposta) ->
                executouCadeia.set(true);

        new CabecalhosSegurancaFilter().doFilter(
                request,
                response,
                chain);

        assertTrue(
                executouCadeia.get(),
                "O filtro nao continuou a cadeia.");

        return headers;
    }
}