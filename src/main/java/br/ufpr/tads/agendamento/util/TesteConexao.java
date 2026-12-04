package br.ufpr.tads.agendamento.util;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

public final class TesteConexao {

    private TesteConexao() {
    }

    public static void main(String[] args) {
        String sql = "SELECT 1";

        try (Connection conexao = Conexao.conectar();
             PreparedStatement comando =
                     conexao.prepareStatement(sql);
             ResultSet resultado = comando.executeQuery()) {

            if (resultado.next() && resultado.getInt(1) == 1) {
                System.out.println("Conexao com MySQL realizada com sucesso!");
                System.out.println("Banco: " + conexao.getCatalog());
                System.out.println("Teste SQL: OK");
            } else {
                throw new SQLException(
                        "Resultado inesperado ao testar conexao.");
            }

        } catch (SQLException e) {
            System.err.println(
                    "Falha na conexao com MySQL. "
                    + "Verifique o servidor, banco e credenciais.");
            System.exit(1);
        }
    }
}