package br.ufpr.tads.agendamento.service;

public final class ConsoleEmailService implements EmailService {

    @Override
    public void enviar(
            String destinatario,
            String assunto,
            String mensagem) {

        if (destinatario == null || destinatario.isBlank()
                || assunto == null || assunto.isBlank()
                || mensagem == null || mensagem.isBlank()) {

            throw new IllegalArgumentException(
                    "Dados do convite incompletos.");
        }

        System.out.println(
                "SIMULACAO: convite processado. "
                + "Nenhum e-mail foi enviado.");
    }

    @Override
    public boolean envioReal() {
        return false;
    }
}