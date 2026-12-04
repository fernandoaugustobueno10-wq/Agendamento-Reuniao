package br.ufpr.tads.agendamento.util;

import static org.junit.jupiter.api.Assertions.*;

import org.junit.jupiter.api.Test;

class PoliticaAmbienteTest {

    private static final String URL =
            "jdbc:mysql://127.0.0.1:3306/agendamento_reunioes"
            + "?connectionTimeZone=UTC&characterEncoding=UTF-8";

    @Test
    void devePreservarConexaoLocal() {
        assertEquals(
                URL,
                PoliticaAmbiente.urlJdbc(URL, "development"));

        assertEquals(
                URL,
                PoliticaAmbiente.urlJdbc(URL, null));
    }

    @Test
    void producaoDeveExigirVerificacaoTls() {
        String endereco =
                PoliticaAmbiente.urlJdbc(URL, "production");

        assertTrue(
                endereco.contains("sslMode=VERIFY_IDENTITY"));

        assertTrue(
                endereco.contains("connectTimeout=10000"));

        assertTrue(
                endereco.contains("socketTimeout=15000"));
    }

    @Test
    void producaoDeveRejeitarRoot() {
        assertThrows(
                IllegalStateException.class,
                () -> PoliticaAmbiente.validarBanco(
                        "root",
                        "agendamento_reunioes",
                        "production"));
    }

    @Test
    void producaoDeveRejeitarBancoDeTestes() {
        assertThrows(
                IllegalStateException.class,
                () -> PoliticaAmbiente.validarBanco(
                        "agendamento_app",
                        "agendamento_reunioes_test",
                        "production"));
    }

    @Test
    void deveRejeitarIdentificadoresDeBancoInvalidos() {
        assertThrows(
                IllegalArgumentException.class,
                () -> PoliticaAmbiente.validarBanco(
                        "agendamento_app",
                        "agendamento_reunioes;DROP",
                        "production"));

        assertThrows(
                IllegalArgumentException.class,
                () -> PoliticaAmbiente.validarBanco(
                        "agendamento_app",
                        "../sistema",
                        "development"));
    }

    @Test
    void usuarioRestritoDeveSerAceito() {
        assertDoesNotThrow(
                () -> PoliticaAmbiente.validarBanco(
                        "agendamento_app",
                        "agendamento_reunioes",
                        "production"));
    }

    @Test
    void ambienteDesconhecidoDeveSerRejeitado() {
        assertThrows(
                IllegalArgumentException.class,
                () -> PoliticaAmbiente.normalizarAmbiente(
                        "producaoo"));
    }

    @Test
    void deveIdentificarAmbienteDeProducao() {
        assertTrue(
                PoliticaAmbiente.emProducao("PRODUCTION"));

        assertFalse(
                PoliticaAmbiente.emProducao("development"));

        assertFalse(
                PoliticaAmbiente.emProducao(null));
    }

    @Test
    void urlJdbcNaoDeveAceitarHostExterno() {
        assertThrows(
                IllegalArgumentException.class,
                () -> PoliticaAmbiente.urlJdbc(
                        "jdbc:mysql://servidor-externo:3306/banco",
                        "production"));
    }
}