
package br.ufpr.tads.agendamento.servlet;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNull;

import java.lang.reflect.Proxy;
import java.util.concurrent.atomic.AtomicInteger;
import java.util.concurrent.atomic.AtomicReference;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import org.junit.jupiter.api.Test;

class ResultadoServletAutorizacaoTest {

    private static final String CONTEXTO = "/agendamento-reuniao";
    private static final String DESTINO =
            CONTEXTO + "/reunioes/convidados";

    @Test
    void semSessaoNemTokenRedireciona() throws Exception {
        Resposta resposta = executar(null, null);
        assertEquals(DESTINO, resposta.redirecionamento());
        assertNull(resposta.codigoErro());
    }

    @Test
    void tokenPublicoMalformadoERejeitadoAntesDeConsultarBanco()
            throws Exception {

        Resposta resposta = executar(null, "nao-e-um-uuid");

        assertEquals(Integer.valueOf(400), resposta.codigoErro());
        assertNull(resposta.redirecionamento());
    }

    @Test
    void tokenPublicoExtremamenteGrandeERejeitado()
            throws Exception {

        Resposta resposta = executar(null, "a".repeat(10000));

        assertEquals(Integer.valueOf(400), resposta.codigoErro());
        assertNull(resposta.redirecionamento());
    }

    @Test
    void sessaoSemPermissaoNaoAcessaResultado() throws Exception {
        Resposta resposta = executar(criarSessao(null), null);
        assertEquals(DESTINO, resposta.redirecionamento());
    }

    @Test
    void sessaoComIdInvalidoNaoAcessaResultado() throws Exception {
        Resposta resposta = executar(criarSessao(-1L), null);
        assertEquals(DESTINO, resposta.redirecionamento());
    }

    private Resposta executar(HttpSession sessao, String token)
            throws Exception {

        AtomicReference<String> redirecionamento =
                new AtomicReference<>();

        AtomicInteger codigoErro = new AtomicInteger(0);

        HttpServletRequest request = (HttpServletRequest)
                Proxy.newProxyInstance(
                        HttpServletRequest.class.getClassLoader(),
                        new Class<?>[] {HttpServletRequest.class},
                        (proxy, metodo, argumentos) -> {
                            return switch (metodo.getName()) {
                                case "setCharacterEncoding" -> null;
                                case "getContextPath" -> CONTEXTO;
                                case "getSession" -> sessao;
                                case "getParameter" ->
                                        "token".equals(argumentos[0])
                                                ? token : null;
                                default ->
                                        throw new UnsupportedOperationException(
                                                metodo.getName());
                            };
                        });

        HttpServletResponse response = (HttpServletResponse)
                Proxy.newProxyInstance(
                        HttpServletResponse.class.getClassLoader(),
                        new Class<?>[] {HttpServletResponse.class},
                        (proxy, metodo, argumentos) -> {
                            return switch (metodo.getName()) {
                                case "setCharacterEncoding", "setHeader" ->
                                        null;

                                case "sendRedirect" -> {
                                    redirecionamento.set(
                                            (String) argumentos[0]);
                                    yield null;
                                }

                                case "sendError" -> {
                                    codigoErro.set(
                                            (Integer) argumentos[0]);
                                    yield null;
                                }

                                default ->
                                        throw new UnsupportedOperationException(
                                                metodo.getName());
                            };
                        });

        new ResultadoServlet().doGet(request, response);

        return new Resposta(
                redirecionamento.get(),
                codigoErro.get() == 0
                        ? null : codigoErro.get());
    }

    private HttpSession criarSessao(Long reuniaoId) {

        return (HttpSession) Proxy.newProxyInstance(
                HttpSession.class.getClassLoader(),
                new Class<?>[] {HttpSession.class},
                (proxy, metodo, argumentos) -> {
                    if ("getAttribute".equals(metodo.getName())) {
                        return reuniaoId;
                    }

                    throw new UnsupportedOperationException(
                            metodo.getName());
                });
    }

    private record Resposta(
            String redirecionamento,
            Integer codigoErro) {
    }
}
