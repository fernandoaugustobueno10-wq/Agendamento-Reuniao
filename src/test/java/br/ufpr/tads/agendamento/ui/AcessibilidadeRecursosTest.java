package br.ufpr.tads.agendamento.ui;

import static org.junit.jupiter.api.Assertions.*;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.List;
import java.util.stream.Stream;

import org.junit.jupiter.api.Test;

class AcessibilidadeRecursosTest {

    private static final Path WEB_ROOT =
            Path.of("src", "main", "webapp");

    @Test
    void todasAsPaginasDevemCarregarRecursosDeAcessibilidade()
            throws IOException {

        List<Path> paginas;

        try (Stream<Path> arquivos = Files.walk(WEB_ROOT)) {
            paginas = arquivos
                    .filter(Files::isRegularFile)
                    .filter(path -> path.toString().endsWith(".jsp"))
                    .toList();
        }

        assertTrue(paginas.size() >= 8,
                "Numero inesperado de paginas JSP.");

        for (Path pagina : paginas) {
            String conteudo = Files.readString(
                    pagina, StandardCharsets.UTF_8);

            assertTrue(
                    conteudo.contains(
                            "/assets/css/acessibilidade.css"),
                    "CSS ausente: " + pagina);

            assertTrue(
                    conteudo.contains(
                            "/assets/js/acessibilidade.js"),
                    "JavaScript ausente: " + pagina);
        }
    }

    @Test
    void cssDeveFornecerFocoVisivelEMovimentoReduzido()
            throws IOException {

        Path css = WEB_ROOT.resolve(
                "assets/css/acessibilidade.css");

        String conteudo = Files.readString(
                css, StandardCharsets.UTF_8);

        assertTrue(conteudo.contains(":focus-visible"));
        assertTrue(conteudo.contains("prefers-reduced-motion"));
        assertTrue(conteudo.contains(".a11y-skip-link"));
    }

    @Test
    void javascriptDeveUsarManipulacaoSeguraDoDom()
            throws IOException {

        Path js = WEB_ROOT.resolve(
                "assets/js/acessibilidade.js");

        String conteudo = Files.readString(
                js, StandardCharsets.UTF_8);

        assertTrue(conteudo.contains("document.createElement"));
        assertTrue(conteudo.contains("textContent"));
        assertTrue(conteudo.contains("aria-live"));
        assertTrue(conteudo.contains("scope"));

        assertFalse(
                conteudo.contains(".innerHTML"),
                "Evite insercao de HTML nao confiavel.");
    }
}