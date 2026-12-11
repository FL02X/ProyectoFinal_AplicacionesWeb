<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    String usuarioLogueado = (String) session.getAttribute("usuario");
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>API REST de Productos - MiTiendaWeb</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="css/estilos.css" rel="stylesheet">
</head>
<body class="bg-light">

    <%@include file="menu.jsp" %>

    <main class="container my-4">
        <div class="row g-4">
            <div class="col-lg-4">
                <div class="card shadow-sm border-0">
                    <div class="card-header bg-dark text-white py-3">
                        <h5 class="mb-0" id="tituloFormApi">Crear Producto (POST)</h5>
                    </div>
                    <div class="card-body">
                        <div id="alertaApi" class="alert d-none" role="alert"></div>

                        <form id="formApiProducto" class="needs-validation" novalidate>
                            <input type="hidden" id="apiId" value="">

                            <div class="mb-3">
                                <label for="apiNombre" class="form-label fw-bold">Nombre</label>
                                <input type="text" class="form-control" id="apiNombre" required minlength="2" maxlength="120">
                                <div class="invalid-feedback">Escribe un nombre valido.</div>
                            </div>

                            <div class="mb-3">
                                <label for="apiPrecio" class="form-label fw-bold">Precio</label>
                                <input type="number" class="form-control" id="apiPrecio" required min="0.01" step="0.01">
                                <div class="invalid-feedback">Ingresa un precio mayor a 0.</div>
                            </div>

                            <div class="mb-3">
                                <label for="apiStock" class="form-label fw-bold">Stock</label>
                                <input type="number" class="form-control" id="apiStock" required min="0" step="1" value="1">
                                <div class="invalid-feedback">Ingresa un stock valido.</div>
                            </div>

                            <div class="mb-3">
                                <label for="apiCategoria" class="form-label fw-bold">Categoria</label>
                                <select class="form-select" id="apiCategoria" required>
                                    <option value="">Cargando categorias...</option>
                                </select>
                                <div class="invalid-feedback">Selecciona una categoria.</div>
                            </div>

                            <div class="d-grid gap-2">
                                <button type="submit" class="btn btn-primary fw-bold" id="btnGuardarApi">Guardar con POST</button>
                                <button type="button" class="btn btn-outline-secondary" id="btnCancelarEdicion">Cancelar / Limpiar</button>
                            </div>
                        </form>
                    </div>
                </div>
            </div>

            <div class="col-lg-8">
                <div class="card shadow-sm border-0 mb-3">
                    <div class="card-header bg-primary text-white d-flex justify-content-between align-items-center py-3">
                        <h5 class="mb-0">Productos desde API REST (/api/productos)</h5>
                        <button type="button" class="btn btn-light btn-sm fw-bold" id="btnRecargarApi">Recargar (GET)</button>
                    </div>
                    <div class="card-body">
                        <div class="mb-3">
                            <input type="text" id="apiBuscar" class="form-control" placeholder="Buscar por nombre usando fetch...">
                        </div>

                        <div class="table-responsive">
                            <table class="table table-striped table-hover align-middle mb-0">
                                <thead class="table-dark">
                                    <tr>
                                        <th>ID</th>
                                        <th>Nombre</th>
                                        <th>Categoria</th>
                                        <th>Precio</th>
                                        <th class="text-center">Stock</th>
                                        <th class="text-center">Acciones</th>
                                    </tr>
                                </thead>
                                <tbody id="tbodyApiProductos">
                                    <tr><td colspan="6" class="text-center py-3 text-muted">Cargando...</td></tr>
                                </tbody>
                            </table>
                        </div>
                    </div>
                </div>

                <div class="card shadow-sm border-0">
                    <div class="card-header bg-secondary text-white py-2">
                        <small class="fw-bold">Ultima respuesta de la API (HTTP <span id="lblCodigoHttp">--</span>)</small>
                    </div>
                    <div class="card-body p-0">
                        <pre id="preRespuestaJson" class="bg-dark text-info p-3 mb-0" style="max-height: 220px; overflow: auto;">Esperando peticion...</pre>
                    </div>
                </div>
            </div>
        </div>
    </main>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        var contexto = "<%= request.getContextPath() %>";

        document.addEventListener("DOMContentLoaded", function () {
            cargarCategoriasApi();
            cargarProductosApi();

            document.getElementById("btnRecargarApi").addEventListener("click", function () {
                cargarProductosApi();
            });

            document.getElementById("apiBuscar").addEventListener("input", function () {
                cargarProductosApi();
            });

            document.getElementById("btnCancelarEdicion").addEventListener("click", function () {
                limpiarFormularioApi();
            });

            document.getElementById("formApiProducto").addEventListener("submit", function (event) {
                event.preventDefault();
                if (!this.checkValidity()) {
                    this.classList.add("was-validated");
                    return;
                }
                guardarProductoApi();
            });
        });

        function mostrarAlertaApi(texto, tipo) {
            var alerta = document.getElementById("alertaApi");
            alerta.className = "alert alert-" + tipo;
            alerta.textContent = texto;
        }

        function mostrarJson(codigo, datos) {
            document.getElementById("lblCodigoHttp").textContent = codigo;
            document.getElementById("preRespuestaJson").textContent = JSON.stringify(datos, null, 2);
        }

        function cargarCategoriasApi() {
            fetch(contexto + "/api/categorias")
                .then(function (resp) {
                    return resp.json();
                })
                .then(function (categorias) {
                    var select = document.getElementById("apiCategoria");
                    select.innerHTML = "";

                    var primera = document.createElement("option");
                    primera.value = "";
                    primera.textContent = "Selecciona una categoria";
                    select.appendChild(primera);

                    for (var i = 0; i < categorias.length; i++) {
                        var opcion = document.createElement("option");
                        opcion.value = categorias[i].id;
                        opcion.textContent = categorias[i].nombre;
                        select.appendChild(opcion);
                    }
                });
        }

        function cargarProductosApi() {
            var texto = document.getElementById("apiBuscar").value.trim();
            var url = contexto + "/api/productos?buscar=" + encodeURIComponent(texto);

            fetch(url)
                .then(function (resp) {
                    var codigo = resp.status;
                    return resp.json().then(function (datos) {
                        mostrarJson(codigo, datos);
                        if (codigo === 200) {
                            dibujarTablaApi(datos);
                        } else {
                            mostrarAlertaApi(datos.error || "Error al cargar productos.", "danger");
                        }
                    });
                });
        }

        function dibujarTablaApi(lista) {
            var tbody = document.getElementById("tbodyApiProductos");
            tbody.innerHTML = "";

            if (lista.length === 0) {
                var trVacio = document.createElement("tr");
                var tdVacio = document.createElement("td");
                tdVacio.colSpan = 6;
                tdVacio.className = "text-center py-3 text-muted";
                tdVacio.textContent = "No hay productos.";
                trVacio.appendChild(tdVacio);
                tbody.appendChild(trVacio);
                return;
            }

            for (var i = 0; i < lista.length; i++) {
                var p = lista[i];
                var tr = document.createElement("tr");

                var tdId = document.createElement("td");
                tdId.textContent = "#" + p.id;

                var tdNombre = document.createElement("td");
                tdNombre.textContent = p.nombre;

                var tdCat = document.createElement("td");
                tdCat.textContent = p.nombreCategoria || "";

                var tdPrecio = document.createElement("td");
                tdPrecio.textContent = "$" + Number(p.precio).toFixed(2);

                var tdStock = document.createElement("td");
                tdStock.className = "text-center";
                tdStock.textContent = p.stock;

                var tdAcc = document.createElement("td");
                tdAcc.className = "text-center";

                var btnEditar = document.createElement("button");
                btnEditar.type = "button";
                btnEditar.className = "btn btn-warning btn-sm me-1";
                btnEditar.textContent = "Editar (PUT)";
                btnEditar.onclick = crearFuncionEditar(p);

                var btnEliminar = document.createElement("button");
                btnEliminar.type = "button";
                btnEliminar.className = "btn btn-danger btn-sm";
                btnEliminar.textContent = "Eliminar (DELETE)";
                btnEliminar.onclick = crearFuncionEliminar(p.id);

                tdAcc.appendChild(btnEditar);
                tdAcc.appendChild(btnEliminar);

                tr.appendChild(tdId);
                tr.appendChild(tdNombre);
                tr.appendChild(tdCat);
                tr.appendChild(tdPrecio);
                tr.appendChild(tdStock);
                tr.appendChild(tdAcc);

                tbody.appendChild(tr);
            }
        }

        function crearFuncionEditar(producto) {
            return function () {
                document.getElementById("apiId").value = producto.id;
                document.getElementById("apiNombre").value = producto.nombre;
                document.getElementById("apiPrecio").value = producto.precio;
                document.getElementById("apiStock").value = producto.stock;
                document.getElementById("apiCategoria").value = producto.idCategoria;
                document.getElementById("tituloFormApi").textContent = "Editar Producto #" + producto.id + " (PUT)";
                document.getElementById("btnGuardarApi").textContent = "Actualizar con PUT";
            };
        }

        function crearFuncionEliminar(id) {
            return function () {
                if (!confirm("Eliminar producto #" + id + " mediante DELETE?")) {
                    return;
                }
                fetch(contexto + "/api/productos/" + id, {
                    method: "DELETE"
                })
                .then(function (resp) {
                    var codigo = resp.status;
                    return resp.json().then(function (datos) {
                        mostrarJson(codigo, datos);
                        if (codigo === 200) {
                            mostrarAlertaApi(datos.mensaje || "Eliminado.", "success");
                            cargarProductosApi();
                        } else {
                            mostrarAlertaApi(datos.error || "No se pudo eliminar.", "danger");
                        }
                    });
                });
            };
        }

        function guardarProductoApi() {
            var id = document.getElementById("apiId").value;
            var cuerpo = {
                nombre: document.getElementById("apiNombre").value.trim(),
                precio: Number(document.getElementById("apiPrecio").value),
                stock: parseInt(document.getElementById("apiStock").value, 10),
                idCategoria: parseInt(document.getElementById("apiCategoria").value, 10)
            };

            var metodo = "POST";
            var url = contexto + "/api/productos";
            if (id !== "") {
                metodo = "PUT";
                url = contexto + "/api/productos/" + id;
            }

            fetch(url, {
                method: metodo,
                headers: {
                    "Content-Type": "application/json"
                },
                body: JSON.stringify(cuerpo)
            })
            .then(function (resp) {
                var codigo = resp.status;
                return resp.json().then(function (datos) {
                    mostrarJson(codigo, datos);
                    if (codigo === 200 || codigo === 201) {
                        mostrarAlertaApi("Operacion exitosa (HTTP " + codigo + ").", "success");
                        limpiarFormularioApi();
                        cargarProductosApi();
                    } else {
                        mostrarAlertaApi(datos.error || "Error al guardar.", "danger");
                    }
                });
            });
        }

        function limpiarFormularioApi() {
            var form = document.getElementById("formApiProducto");
            form.reset();
            form.classList.remove("was-validated");
            document.getElementById("apiId").value = "";
            document.getElementById("tituloFormApi").textContent = "Crear Producto (POST)";
            document.getElementById("btnGuardarApi").textContent = "Guardar con POST";
        }
    </script>
</body>
</html>
