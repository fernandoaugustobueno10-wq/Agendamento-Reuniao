"use strict";

(() => {
    function iniciar() {
        const alvo = document.querySelector("main")
            || document.querySelector('[role="main"]')
            || document.querySelector(".container")
            || document.querySelector("h1");

        if (alvo && !document.querySelector(".a11y-skip-link")) {
            if (!alvo.id) {
                alvo.id = document.getElementById("conteudo-principal")
                    ? "conteudo-principal-a11y"
                    : "conteudo-principal";
            }

            if (!alvo.hasAttribute("tabindex")) {
                alvo.setAttribute("tabindex", "-1");
            }

            const atalho = document.createElement("a");
            atalho.className = "a11y-skip-link";
            atalho.href = `#${encodeURIComponent(alvo.id)}`;
            atalho.textContent = "Pular para o conteúdo principal";

            atalho.addEventListener("click", () => {
                window.requestAnimationFrame(() => {
                    alvo.focus({ preventScroll: true });
                });
            });

            document.body.prepend(atalho);
        }

        for (const cabecalho of document.querySelectorAll(
            "table thead th:not([scope])"
        )) {
            cabecalho.setAttribute("scope", "col");
        }

        const seletoresErro =
            ".erro, .delete-error, .error-message";

        for (const mensagem of document.querySelectorAll(
            seletoresErro
        )) {
            if (!mensagem.hasAttribute("role")
                    && mensagem.textContent.trim()) {
                mensagem.setAttribute("role", "alert");
            }
        }

        const seletoresStatus = [
            ".mensagem",
            ".final-success",
            ".fin-success",
            ".guests-message",
            "#copyMessage",
            "#mensagemCopia"
        ].join(", ");

        for (const mensagem of document.querySelectorAll(
            seletoresStatus
        )) {
            if (!mensagem.hasAttribute("role")) {
                mensagem.setAttribute("role", "status");
            }

            if (!mensagem.hasAttribute("aria-live")) {
                mensagem.setAttribute("aria-live", "polite");
            }
        }
    }

    if (document.readyState === "loading") {
        document.addEventListener(
            "DOMContentLoaded",
            iniciar,
            { once: true }
        );
    } else {
        iniciar();
    }
})();