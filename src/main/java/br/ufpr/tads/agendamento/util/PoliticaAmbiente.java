package br.ufpr.tads.agendamento.util;

import java.util.Locale;

public final class PoliticaAmbiente {

    private static final String PRODUCAO = "production";

    private PoliticaAmbiente() {
    }

    public static String normalizarAmbiente(String ambiente) {

        if (ambiente == null || ambiente.isBlank()) {
            return "development";
        }

        String valor = ambiente.trim().toLowerCase(Locale.ROOT);

        if (!"development".equals(valor)
                && !"test".equals(valor)
                && !PRODUCAO.equals(valor)) {

            throw new IllegalArgumentException(
                    "APP_ENV deve ser development, test ou production.");
        }

        return valor;
    }

    public static boolean emProducao(String ambiente) {
        return PRODUCAO.equals(normalizarAmbiente(ambiente));
    }

    public static void validarBanco(
            String usuario,
            String banco,
            String ambiente) {

        boolean producao = emProducao(ambiente);

        if (usuario == null || usuario.isBlank()) {
            throw new IllegalArgumentException(
                    "Configure DB_USER.");
        }

        if (banco == null
                || !banco.matches("[A-Za-z0-9_]{1,64}")) {

            throw new IllegalArgumentException(
                    "Nome de banco de dados invalido.");
        }

        if (producao) {

            if ("root".equalsIgnoreCase(usuario.trim())) {
                throw new IllegalStateException(
                        "A conta root nao e permitida em producao.");
            }

            if (banco.toLowerCase(Locale.ROOT)
                    .endsWith("_test")) {

                throw new IllegalStateException(
                        "Banco de testes nao permitido em producao.");
            }
        }
    }

    public static String urlJdbc(
            String urlBase,
            String ambiente) {

        if (urlBase == null
                || !urlBase.matches(
                        "jdbc:mysql://127\\.0\\.0\\.1:3306/"
                        + "[A-Za-z0-9_]{1,64}"
                        + "\\?connectionTimeZone=UTC"
                        + "&characterEncoding=UTF-8")) {

            throw new IllegalArgumentException(
                    "Endereco JDBC nao permitido.");
        }

        if (!emProducao(ambiente)) {
            return urlBase;
        }

        return urlBase
                + "&sslMode=VERIFY_IDENTITY"
                + "&connectTimeout=10000"
                + "&socketTimeout=15000";
    }
}