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