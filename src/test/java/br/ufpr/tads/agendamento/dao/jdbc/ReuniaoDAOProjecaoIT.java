
package br.ufpr.tads.agendamento.dao.jdbc;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNotNull;
import static org.junit.jupiter.api.Assertions.assertNull;

import java.sql.Connection;
import java.sql.SQLException;
import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

import br.ufpr.tads.agendamento.model.ModoDivisao;
import br.ufpr.tads.agendamento.model.Reuniao;
import br.ufpr.tads.agendamento.service.ExclusaoReuniaoService;
import br.ufpr.tads.agendamento.service.ReuniaoService;
import br.ufpr.tads.agendamento.util.Conexao;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

class ReuniaoDAOProjecaoIT {

    private static final String BANCO_TESTE =
            "agendamento_reunioes_test";

    private final ReuniaoDAOImpl reuniaoDAO = new ReuniaoDAOImpl();
    private Reuniao reuniaoCriada;

    @BeforeAll
    static void verificarBancoDeTestes() throws SQLException {
        assertEquals(BANCO_TESTE, System.getenv("DB_NAME"),
                "A integracao deve usar apenas o banco de testes.");

        try (Connection conexao = Conexao.conectar()) {
            assertEquals(BANCO_TESTE, conexao.getCatalog(),
                    "A conexao deve apontar para o banco de testes.");
        }
    }

    @BeforeEach
    void criarReuniao() throws SQLException {
        Reuniao reuniao = new Reuniao();
        reuniao.setTitulo("Teste projecao " + UUID.randomUUID());
        reuniao.setDescricao("Teste de acesso sem retorno de tokens.");
        reuniao.setLocalReuniao("Laboratorio");
        reuniao.setNomeProponente("Proponente Teste");
        reuniao.setEmailProponente("proponente@exemplo.com");
        reuniao.setDataInicio(LocalDate.of(2030, 1, 10));
        reuniao.setDataFim(LocalDate.of(2030, 1, 11));
        reuniao.setModoDivisao(ModoDivisao.DIA);

        reuniaoCriada = new ReuniaoService().criar(reuniao);
        assertNotNull(reuniaoCriada.getTokenPublico());
        assertNotNull(reuniaoCriada.getTokenAdmin());
    }

    @AfterEach
    void excluirReuniao() throws SQLException {
        if (reuniaoCriada != null
                && reuniaoCriada.getId() != null) {
            new ExclusaoReuniaoService().excluir(reuniaoCriada.getId());
        }
    }

    @Test
    void consultaPorIdNaoDevolveTokens() throws SQLException {
        Reuniao resultado = reuniaoDAO.buscarPorId(reuniaoCriada.getId());
        conferirProjecao(resultado);
    }

    @Test
    void buscaPorTokenPublicoNaoDevolveTokens() throws SQLException {
        Reuniao resultado = reuniaoDAO.buscarPorTokenPublico(
                reuniaoCriada.getTokenPublico());
        conferirProjecao(resultado);
    }

    @Test
    void buscaPorTokenAdminNaoDevolveTokens() throws SQLException {
        Reuniao resultado = reuniaoDAO.buscarPorTokenAdmin(
                reuniaoCriada.getTokenAdmin());
        conferirProjecao(resultado);
    }

    @Test
    void listagemNaoDevolveTokens() throws SQLException {
        List<Reuniao> reunioes = reuniaoDAO.listar();
        Reuniao resultado = reunioes.stream()
                .filter(item -> reuniaoCriada.getId().equals(item.getId()))
                .findFirst()
                .orElse(null);

        conferirProjecao(resultado);
    }

    private void conferirProjecao(Reuniao resultado) {
        assertNotNull(resultado);
        assertEquals(reuniaoCriada.getId(), resultado.getId());
        assertEquals(reuniaoCriada.getTitulo(), resultado.getTitulo());
        assertEquals(reuniaoCriada.getEmailProponente(),
                resultado.getEmailProponente());
        assertNull(resultado.getTokenAdmin());
        assertNull(resultado.getTokenPublico());
    }
}
