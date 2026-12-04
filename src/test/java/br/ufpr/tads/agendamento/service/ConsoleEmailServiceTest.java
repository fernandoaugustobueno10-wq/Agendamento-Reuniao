package br.ufpr.tads.agendamento.service;

import static org.junit.jupiter.api.Assertions.*;

import java.io.ByteArrayOutputStream;
import java.io.PrintStream;
import java.nio.charset.StandardCharsets;

import org.junit.jupiter.api.Test;

class ConsoleEmailServiceTest {

    @Test
    void naoDeveExporDadosPessoaisOuTokensNoConsole() throws Exception {

        String email = "segredo@example.com";
        String assunto = "Reuniao confidencial";
        String token = "TOKEN-SEGREDO-DO-TESTE";

        ByteArrayOutputStream buffer =
                new ByteArrayOutputStream();

        PrintStream original = System.out;

        try (PrintStream captura = new PrintStream(
                buffer,
                true,
                StandardCharsets.UTF_8)) {

            System.setOut(captura);

            new ConsoleEmailService().enviar(
                    email,
                    assunto,
                    "Mensagem contendo " + token);

        } finally {
            System.setOut(original);
        }

        String log = buffer.toString(StandardCharsets.UTF_8);

        assertFalse(log.contains(token));
        assertFalse(log.contains(email));
        assertFalse(log.contains(assunto));

        assertFalse(new ConsoleEmailService().envioReal());
    }

    @Test
    void deveRejeitarDadosIncompletos() {

        ConsoleEmailService servico =
                new ConsoleEmailService();

        assertThrows(
                IllegalArgumentException.class,
                () -> servico.enviar("", "Assunto", "Mensagem"));

        assertThrows(
                IllegalArgumentException.class,
                () -> servico.enviar(
                        "teste@example.com", "", "Mensagem"));

        assertThrows(
                IllegalArgumentException.class,
                () -> servico.enviar(
                        "teste@example.com", "Assunto", ""));
    }
}