
package br.ufpr.tads.agendamento.security;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.util.concurrent.TimeUnit;
import java.util.concurrent.atomic.AtomicLong;
import org.junit.jupiter.api.Test;

class LimiteTentativasAcessoTest {

    @Test
    void permiteDezTentativasEBloqueiaAProxima() {
        AtomicLong tempo = new AtomicLong(0);
        LimiteTentativasAcesso limite =
                new LimiteTentativasAcesso(tempo::get);

        for (int i = 0; i < 10; i++) {
            assertEquals(0, limite.registrarTentativa("192.0.2.10"));
        }

        assertEquals(600, limite.registrarTentativa("192.0.2.10"));
    }

    @Test
    void origensDiferentesPossuemLimitesSeparados() {
        LimiteTentativasAcesso limite =
                new LimiteTentativasAcesso(() -> 0L);

        for (int i = 0; i < 10; i++) {
            limite.registrarTentativa("192.0.2.10");
        }

        assertTrue(limite.registrarTentativa("192.0.2.10") > 0);
        assertEquals(0, limite.registrarTentativa("192.0.2.11"));
    }

    @Test
    void limpaTentativasAposAutenticacaoCorreta() {
        LimiteTentativasAcesso limite =
                new LimiteTentativasAcesso(() -> 0L);

        for (int i = 0; i < 10; i++) {
            limite.registrarTentativa("192.0.2.10");
        }

        limite.registrarSucesso("192.0.2.10");

        assertEquals(0, limite.registrarTentativa("192.0.2.10"));
    }

    @Test
    void liberaNovasTentativasAposDezMinutos() {
        AtomicLong tempo = new AtomicLong(0);
        LimiteTentativasAcesso limite =
                new LimiteTentativasAcesso(tempo::get);

        for (int i = 0; i < 10; i++) {
            limite.registrarTentativa("192.0.2.10");
        }

        tempo.set(TimeUnit.MINUTES.toNanos(10));

        assertEquals(0, limite.registrarTentativa("192.0.2.10"));
    }

    @Test
    void informaTempoRestanteParaNovaTentativa() {
        AtomicLong tempo = new AtomicLong(0);
        LimiteTentativasAcesso limite =
                new LimiteTentativasAcesso(tempo::get);

        for (int i = 0; i < 10; i++) {
            limite.registrarTentativa("192.0.2.10");
        }

        tempo.set(TimeUnit.SECONDS.toNanos(90));

        assertEquals(510, limite.registrarTentativa("192.0.2.10"));
    }

    @Test
    void origemVaziaNaoCausaExcecao() {
        LimiteTentativasAcesso limite =
                new LimiteTentativasAcesso(() -> 0L);

        assertEquals(0, limite.registrarTentativa(null));
        assertEquals(0, limite.registrarTentativa(""));
    }
}
