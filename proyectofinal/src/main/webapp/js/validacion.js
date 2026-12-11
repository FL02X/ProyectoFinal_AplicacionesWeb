document.addEventListener("DOMContentLoaded", function () {
    var formularios = document.querySelectorAll(".needs-validation");

    for (var i = 0; i < formularios.length; i++) {
        formularios[i].addEventListener("submit", function (event) {
            if (!this.checkValidity()) {
                event.preventDefault();
                event.stopPropagation();
            }
            this.classList.add("was-validated");
        });
    }
});
