package br.ufpr.tads.agendamento.servlet;

import static org.junit.jupiter.api.Assertions.*;

import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Arrays;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.stream.Stream;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import org.junit.jupiter.api.Test;

class ContratoRotasTest {

    private static final Map<Class<? extends HttpServlet>, List<String>>
            ROTAS = Map.of(
                    NovaReuniaoServlet.class,
                    List.of("/reunioes/nova", "/reunioes/criada"),
                    ParticipanteServlet.class,
                    List.of("/reunioes/convidados"),
                    DisponibilidadeServlet.class,
                    List.of("/reunioes/disponibilidade"),
                    ResultadoServlet.class,
                    List.of("/reunioes/resultado"),
                    FinalizacaoServlet.class,
                    List.of("/reunioes/finalizar"),
                    EnvioConvitesServlet.class,
                    List.of("/reunioes/enviar-convites"),
                    ExclusaoReuniaoServlet.class,
                    List.of("/reunioes/excluir")
            );

    @Test
    void devePreservarAsRotasDaAplicacao() {

        for (var entrada : ROTAS.entrySet()) {

            WebServlet anotacao =
                    entrada.getKey().getAnnotation(WebServlet.class);

            assertNotNull(
                    anotacao,
                    "Servlet sem mapeamento: "
                            + entrada.getKey().getSimpleName());

            List<String> rotas = Stream.concat(
                    Arrays.stream(anotacao.value()),
                    Arrays.stream(anotacao.urlPatterns())
            ).toList();

            assertEquals(
                    Set.copyOf(entrada.getValue()),
                    Set.copyOf(rotas),
                    "Mapeamento incorreto: "
                            + entrada.getKey().getSimpleName());
        }
    }

    @Test
    void naoDeveHaverRotasDuplicadas() {

        Set<String> usadas = new HashSet<>();

        for (var entrada : ROTAS.entrySet()) {

            WebServlet anotacao =
                    entrada.getKey().getAnnotation(WebServlet.class);

            assertNotNull(anotacao);

            List<String> rotas = Stream.concat(
                    Arrays.stream(anotacao.value()),
                    Arrays.stream(anotacao.urlPatterns())
            ).toList();

            for (String rota : rotas) {
                assertTrue(
                        usadas.add(rota),
                        "Rota duplicada: " + rota);
            }
        }

        assertEquals(8, usadas.size());
    }

    @Test
    void deveManterPaginasDeErroPersonalizadas()
            throws Exception {

        Path arquivo = Path.of(
                "src", "main", "webapp",
                "WEB-INF", "web.xml");

        String conteudo = Files.readString(arquivo);

        for (int codigo : List.of(400, 403, 404, 405, 500)) {
            assertTrue(
                    conteudo.contains(
                            "<error-code>" + codigo + "</error-code>"),
                    "Pagina de erro ausente: " + codigo);
        }

        assertTrue(
                conteudo.contains("/WEB-INF/views/erro.jsp"));
    }

    @Test
    void deveManterSessaoPorCookieHttpOnly()
            throws Exception {

        Path arquivo = Path.of(
                "src", "main", "webapp",
                "WEB-INF", "web.xml");

        String conteudo = Files.readString(arquivo);

        assertTrue(
                conteudo.contains("<http-only>true</http-only>"));

        assertTrue(
                conteudo.contains("<tracking-mode>COOKIE</tracking-mode>"));
    }
}