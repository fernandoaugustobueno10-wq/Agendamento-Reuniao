
package br.ufpr.tads.agendamento.security;

import java.util.HashMap;
import java.util.Map;
import java.util.Objects;
import java.util.concurrent.TimeUnit;
import java.util.function.LongSupplier;

public final class LimiteTentativasAcesso {

    private static final int MAX_TENTATIVAS = 10;
    private static final int MAX_ORIGENS = 4096;
    private static final long JANELA_NANOS =
            TimeUnit.MINUTES.toNanos(10);

    private final Map<String, Registro> registros = new HashMap<>();
    private final LongSupplier relogio;

    public LimiteTentativasAcesso() {
        this(System::nanoTime);
    }

    LimiteTentativasAcesso(LongSupplier relogio) {
        this.relogio = Objects.requireNonNull(relogio);
    }

    public synchronized long registrarTentativa(String enderecoRemoto) {
        String origem = normalizarOrigem(enderecoRemoto);
        long agora = relogio.getAsLong();
        Registro registro = registros.get(origem);

        if (registro != null && expirou(registro, agora)) {
            registros.remove(origem);
            registro = null;
        }

        if (registro == null) {
            if (registros.size() >= MAX_ORIGENS) {
                registros.entrySet().removeIf(
                        entrada -> expirou(entrada.getValue(), agora));
            }

            if (registros.size() >= MAX_ORIGENS) {
                return 60;
            }

            registros.put(origem, new Registro(agora));
            return 0;
        }

        if (registro.tentativas >= MAX_TENTATIVAS) {
            long restante = JANELA_NANOS
                    - (agora - registro.inicioNanos);
            return Math.max(1, (restante + 999_999_999L)
                    / 1_000_000_000L);
        }

        registro.tentativas++;
        return 0;
    }

    public synchronized void registrarSucesso(String enderecoRemoto) {
        registros.remove(normalizarOrigem(enderecoRemoto));
    }

    private static boolean expirou(Registro registro, long agora) {
        long decorrido = agora - registro.inicioNanos;
        return decorrido < 0 || decorrido >= JANELA_NANOS;
    }

    private static String normalizarOrigem(String enderecoRemoto) {
        if (enderecoRemoto == null
                || enderecoRemoto.isBlank()
                || enderecoRemoto.length() > 128) {
            return "origem-desconhecida";
        }
        return enderecoRemoto;
    }

    private static final class Registro {
        private final long inicioNanos;
        private int tentativas = 1;

        private Registro(long inicioNanos) {
            this.inicioNanos = inicioNanos;
        }
    }
}
