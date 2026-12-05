
package br.ufpr.tads.agendamento.servlet;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.lang.reflect.Proxy;
import java.util.HashMap;
import java.util.Map;
import java.util.concurrent.atomic.AtomicInteger;

import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import org.junit.jupiter.api.Test;

class ParticipanteServletSegurancaTest {

    @Test
    void rejeitaTokenMalformadoSemConsultarBanco() throws Exception {
        ParticipanteServlet servlet = new ParticipanteServlet();

        Resposta resposta = executar(servlet, "192.0.2.10", "incorreto");

        assertEquals(1, resposta.encaminhamentos());
        assertNull(resposta.codigoErro());
    }

    @Test
    void bloqueiaTentativasAcimaDoLimite() throws Exception {
        ParticipanteServlet servlet = new ParticipanteServlet();

        for (int i = 0; i < 10; i++) {
            Resposta resposta = executar(
                    servlet, "192.0.2.10", "incorreto");
            assertNull(resposta.codigoErro());
        }

        Resposta bloqueio = executar(
                servlet, "192.0.2.10", "incorreto");

        assertEquals(Integer.valueOf(429), bloqueio.codigoErro());
        assertTrue(Long.parseLong(
                bloqueio.cabecalhos().get("Retry-After")) > 0);
        assertEquals(0, bloqueio.encaminhamentos());
    }

    private Resposta executar(
            ParticipanteServlet servlet,
            String enderecoRemoto,
            String tokenAdmin) throws Exception {

        AtomicInteger encaminhamentos = new AtomicInteger();
        AtomicInteger codigoErro = new AtomicInteger();
        Map<String, String> cabecalhos = new HashMap<>();

        HttpSession sessao = (HttpSession) Proxy.newProxyInstance(
                HttpSession.class.getClassLoader(),
                new Class<?>[] {HttpSession.class},
                (proxy, metodo, argumentos) -> {
                    if ("getAttribute".equals(metodo.getName())) {
                        return "csrf";
                    }
                    throw new UnsupportedOperationException(
                            metodo.getName());
                });

        RequestDispatcher dispatcher = (RequestDispatcher)
                Proxy.newProxyInstance(
                        RequestDispatcher.class.getClassLoader(),
                        new Class<?>[] {RequestDispatcher.class},
                        (proxy, metodo, argumentos) -> {
                            if ("forward".equals(metodo.getName())) {
                                encaminhamentos.incrementAndGet();
                                return null;
                            }
                            throw new UnsupportedOperationException(
                                    metodo.getName());
                        });

        HttpServletRequest request = (HttpServletRequest)
                Proxy.newProxyInstance(
                        HttpServletRequest.class.getClassLoader(),
                        new Class<?>[] {HttpServletRequest.class},
                        (proxy, metodo, argumentos) -> {
                            return switch (metodo.getName()) {
                                case "setCharacterEncoding", "setAttribute" -> null;
                                case "getSession" -> sessao;
                                case "getRemoteAddr" -> enderecoRemoto;
                                case "getRequestDispatcher" -> dispatcher;
                                case "getParameter" -> switch ((String) argumentos[0]) {
                                    case "acao" -> "acessar";
                                    case "csrfToken" -> "csrf";
                                    case "tokenAdmin" -> tokenAdmin;
                                    default -> null;
                                };
                                default -> throw new UnsupportedOperationException(
                                        metodo.getName());
                            };
                        });

        HttpServletResponse response = (HttpServletResponse)
                Proxy.newProxyInstance(
                        HttpServletResponse.class.getClassLoader(),
                        new Class<?>[] {HttpServletResponse.class},
                        (proxy, metodo, argumentos) -> {
                            return switch (metodo.getName()) {
                                case "setCharacterEncoding" -> null;
                                case "setHeader" -> {
                                    cabecalhos.put(
                                            (String) argumentos[0],
                                            (String) argumentos[1]);
                                    yield null;
                                }
                                case "sendError" -> {
                                    codigoErro.set((Integer) argumentos[0]);
                                    yield null;
                                }
                                default -> throw new UnsupportedOperationException(
                                        metodo.getName());
                            };
                        });

        servlet.doPost(request, response);

        return new Resposta(
                codigoErro.get() == 0 ? null : codigoErro.get(),
                encaminhamentos.get(), cabecalhos);
    }

    private record Resposta(
            Integer codigoErro,
            int encaminhamentos,
            Map<String, String> cabecalhos) {
    }
}
