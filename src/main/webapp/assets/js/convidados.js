"use strict";

document.addEventListener("DOMContentLoaded", () => {
    const mensagem = document.getElementById("copyMessage");
    const botoes = document.querySelectorAll(".guests-copy");

    for (const botao of botoes) {
        botao.addEventListener("click", async () => {
            const token = botao.getAttribute("data-token");

            if (!token || !mensagem) {
                return;
            }

            try {
                await navigator.clipboard.writeText(token);
                mensagem.textContent = "Token individual copiado.";
            } catch {
                mensagem.textContent =
                    "Não foi possível copiar automaticamente. " +
                    "Selecione o token e copie manualmente.";
            }
        });
    }
});
document.addEventListener("DOMContentLoaded", () => {
    const mensagem = document.getElementById("copyMessage");
    const botoes = document.querySelectorAll(".guests-invite-copy");

    for (const botao of botoes) {
        botao.addEventListener("click", async () => {
            const token = botao.dataset.token;
            const nome = botao.dataset.nome?.trim() || "participante";
            const email = botao.dataset.email?.trim() || "";
            const reuniao = botao.dataset.reuniao?.trim() || "Reunião";
            const caminho = botao.dataset.url;

            if (!token || !caminho || !mensagem) {
                return;
            }

            try {
                const url = new URL(caminho, window.location.origin);

                if (url.origin !== window.location.origin) {
                    throw new Error("Destino inesperado");
                }

                const convite = [
                    `Olá, ${nome}!`,
                    "",
                    `Você foi convidado(a) para a reunião: ${reuniao}.`,
                    "",
                    "Acesse a página:",
                    url.toString(),
                    "",
                    "Seu token individual de acesso:",
                    token,
                    "",
                    email ? `E-mail cadastrado: ${email}` : "",
                    "Informe seu token na página e registre sua disponibilidade.",
                    "Este token é pessoal. Não o compartilhe publicamente."
                ].filter((linha) => linha !== null).join("\n");

                await navigator.clipboard.writeText(convite);

                mensagem.textContent =
                    "Convite completo copiado. Envie-o apenas ao participante correspondente.";
            } catch {
                mensagem.textContent =
                    "Não foi possível copiar o convite. " +
                    "Verifique as permissões da área de transferência.";
            }
        });
    }
});