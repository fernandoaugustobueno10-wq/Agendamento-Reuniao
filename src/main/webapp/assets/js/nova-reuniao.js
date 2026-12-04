"use strict";

document.addEventListener("DOMContentLoaded", () => {
    const modo = document.getElementById("modoDivisao");
    const camposHoras = document.getElementById("camposHoras");
    const ajuda = document.getElementById("modoAjuda");
    const dataInicio = document.getElementById("dataInicio");
    const dataFim = document.getElementById("dataFim");

    if (!modo || !camposHoras || !ajuda) {
        return;
    }

    const campos = [
        document.getElementById("horaInicio"),
        document.getElementById("horaFim"),
        document.getElementById("duracaoMinutos")
    ];

    const explicacoes = {
        DIA: "Cada dia do intervalo sera uma opcao de disponibilidade.",
        PERIODOS: "Cada dia sera dividido em manha, tarde e noite.",
        HORAS: "O sistema criara intervalos conforme a duracao escolhida."
    };

    const atualizarModo = () => {
        const horarioPersonalizado = modo.value === "HORAS";

        camposHoras.hidden = !horarioPersonalizado;

        campos.forEach((campo) => {
            if (campo) {
                campo.required = horarioPersonalizado;
                campo.disabled = !horarioPersonalizado;
            }
        });

        ajuda.textContent = explicacoes[modo.value] || "";
    };

    const atualizarDatas = () => {
        if (!dataInicio || !dataFim) {
            return;
        }

        dataFim.min = dataInicio.value;

        if (dataFim.value && dataInicio.value &&
                dataFim.value < dataInicio.value) {
            dataFim.setCustomValidity(
                "A data final deve ser igual ou posterior a inicial."
            );
        } else {
            dataFim.setCustomValidity("");
        }
    };

    modo.addEventListener("change", atualizarModo);
    dataInicio?.addEventListener("change", atualizarDatas);
    dataFim?.addEventListener("change", atualizarDatas);

    atualizarModo();
    atualizarDatas();
});