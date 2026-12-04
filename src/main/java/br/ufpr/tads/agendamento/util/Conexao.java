package br.ufpr.tads.agendamento.util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public final class Conexao {

    private static final String HOST = "127.0.0.1";
    private static final int PORTA = 3306;
    private static final String BANCO_PADRAO = "agendamento_reunioes";

    private Conexao() {
    }

    public static Connection conectar() throws SQLException {
        String usuario = System.getenv("DB_USER");
        String senha = System.getenv("DB_PASSWORD");
        String banco = System.getenv("DB_NAME");

        if (usuario == null || usuario.isBlank()
                || senha == null || senha.isEmpty()) {
            throw new SQLException(
                    "Configure as variaveis DB_USER e DB_PASSWORD.");
        }

        if (banco == null || banco.isBlank()) {
            banco = BANCO_PADRAO;
        }

        if (!banco.matches("[a-zA-Z0-9_]+")) {
            throw new SQLException(
                    "Nome do banco de dados invalido.");
        }

        String url = "jdbc:mysql://" + HOST + ":" + PORTA
                + "/" + banco
                + "?connectionTimeZone=UTC"
                + "&characterEncoding=UTF-8";

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            throw new SQLException(
                    "Driver JDBC do MySQL nao encontrado.", e);
        }

        PoliticaAmbiente.validarBanco(
                usuario,
                banco,
                System.getenv("APP_ENV"));

        return DriverManager.getConnection(
                PoliticaAmbiente.urlJdbc(
                        url,
                        System.getenv("APP_ENV")),
                usuario,
                senha);
    }
}