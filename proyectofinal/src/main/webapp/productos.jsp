<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="com.modelo.Producto"%>
<%@page import="com.modelo.Categoria"%>
<%@page import="com.modelo.Proveedor"%>
<%
    String usuarioLogueado = (String) session.getAttribute("usuario");

    List<Producto> listaProductos = (List<Producto>) request.getAttribute("listaProductos");
    List<Categoria> listaCategorias = (List<Categoria>) request.getAttribute("listaCategorias");
    List<Proveedor> listaProveedores = (List<Proveedor>) request.getAttribute("listaProveedores");

    if (listaProductos == null || listaCategorias == null || listaProveedores == null) {
        response.sendRedirect("ProductoServlet?accion=listar");
        return;
    }

    String msgExito = (String) session.getAttribute("mensajeExito");
    String msgError = (String) session.getAttribute("mensajeError");
    session.removeAttribute("mensajeExito");
    session.removeAttribute("mensajeError");
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Catalogo de Productos - MiTiendaWeb</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="css/estilos.css" rel="stylesheet">
</head>
<body class="bg-light">

    <%@include file="menu.jsp" %>

    <main class="container my-4">
        <% if (msgExito != null) { %>
            <div class="alert alert-success alert-dismissible fade show" role="alert">
                <%= msgExito %>
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
        <% } %>
        <% if (msgError != null) { %>
            <div class="alert alert-danger alert-dismissible fade show" role="alert">
                <%= msgError %>
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
        <% } %>

        <div class="card shadow-sm border-0 mb-3">
            <div class="card-body">
                <div class="row g-2 align-items-end">
                    <div class="col-md-6">
                        <label for="txtBuscar" class="form-label fw-bold">Buscar producto en tiempo real</label>
                        <input type="text" id="txtBuscar" class="form-control" placeholder="Escribe el nombre del producto...">
                    </div>
                    <div class="col-md-4">
                        <label for="selectFiltroCategoria" class="form-label fw-bold">Filtrar por categoria</label>
                        <select id="selectFiltroCategoria" class="form-select">
                            <option value="0">Todas las categorias</option>
                        </select>
                    </div>
                    <div class="col-md-2 d-grid">
                        <button type="button" id="btnLimpiarFiltro" class="btn btn-outline-secondary">Limpiar</button>
                    </div>
                </div>
            </div>
        </div>

        <div class="card shadow-sm border-0">
            <div class="card-header bg-warning text-dark d-flex justify-content-between align-items-center py-3">
                <h4 class="mb-0 fw-bold">Catalogo de Productos</h4>
                <button type="button" class="btn btn-dark btn-sm fw-bold" data-bs-toggle="modal" data-bs-target="#modalNuevoProducto">
                    + Nuevo Producto
                </button>
            </div>
            <div class="card-body p-0">
                <div class="table-responsive">
                    <table class="table table-striped table-hover align-middle mb-0">
                        <thead class="table-dark">
                            <tr>
                                <th>ID</th>
                                <th>Nombre</th>
                                <th>Categoria</th>
                                <th>Precio</th>
                                <th class="text-center">Stock</th>
                                <th>Proveedores</th>
                                <th class="text-center">Acciones</th>
                            </tr>
                        </thead>
                        <tbody id="tbodyProductos">
                            <% if (listaProductos.isEmpty()) { %>
                                <tr><td colspan="7" class="text-center py-4 text-muted">No hay productos registrados.</td></tr>
                            <% } else {
                                for (int i = 0; i < listaProductos.size(); i++) {
                                    Producto p = listaProductos.get(i);
                                    String provTexto = (p.getProveedoresTexto() != null && !p.getProveedoresTexto().isEmpty()) ? p.getProveedoresTexto() : "Sin proveedor";
                                    String provIds = (p.getProveedoresIds() != null) ? p.getProveedoresIds() : ""; %>
                                <tr>
                                    <td><strong>#<%= p.getId() %></strong></td>
                                    <td><strong><%= p.getNombre() %></strong></td>
                                    <td><span class="badge bg-info text-dark"><%= p.getNombreCategoria() %></span></td>
                                    <td>$<%= String.format("%.2f", p.getPrecio()) %></td>
                                    <td class="text-center"><span class="badge bg-secondary"><%= p.getStock() %></span></td>
                                    <td><%= provTexto %></td>
                                    <td class="text-center">
                                        <button type="button" class="btn btn-warning btn-sm"
                                                data-id="<%= p.getId() %>"
                                                data-nombre="<%= p.getNombre() %>"
                                                data-precio="<%= p.getPrecio() %>"
                                                data-stock="<%= p.getStock() %>"
                                                data-categoria="<%= p.getIdCategoria() %>"
                                                data-proveedores="<%= provIds %>"
                                                onclick="abrirModalEditarDesdeBoton(this)">
                                            Editar
                                        </button>
                                        <a href="ProductoServlet?accion=eliminar&id=<%= p.getId() %>"
                                           class="btn btn-danger btn-sm"
                                           onclick="return confirm('Dar de baja este producto?');">
                                            Eliminar
                                        </a>
                                    </td>
                                </tr>
                            <%  }
                               } %>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </main>

    <div class="modal fade" id="modalNuevoProducto" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog">
            <div class="modal-content">
                <form action="ProductoServlet" method="POST" class="needs-validation" novalidate>
                    <input type="hidden" name="accion" value="insertar">
                    <div class="modal-header bg-dark text-white">
                        <h5 class="modal-title">Registrar Nuevo Producto</h5>
                        <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
                    </div>
                    <div class="modal-body">
                        <div class="mb-3">
                            <label class="form-label fw-bold">Nombre</label>
                            <input type="text" class="form-control" name="nombre" required minlength="2" maxlength="120" placeholder="Ej. Monitor 24 pulgadas">
                            <div class="invalid-feedback">Escribe un nombre valido (minimo 2 caracteres).</div>
                        </div>
                        <div class="row g-2 mb-3">
                            <div class="col-6">
                                <label class="form-label fw-bold">Precio</label>
                                <input type="number" class="form-control" name="precio" required min="0.01" step="0.01" placeholder="0.00">
                                <div class="invalid-feedback">Ingresa un precio mayor a 0.</div>
                            </div>
                            <div class="col-6">
                                <label class="form-label fw-bold">Stock</label>
                                <input type="number" class="form-control" name="stock" required min="0" step="1" value="0">
                                <div class="invalid-feedback">El stock debe ser 0 o mayor.</div>
                            </div>
                        </div>
                        <div class="mb-3">
                            <label class="form-label fw-bold">Categoria</label>
                            <select class="form-select" name="idCategoria" required>
                                <option value="">Selecciona una categoria</option>
                                <% for (int i = 0; i < listaCategorias.size(); i++) {
                                    Categoria c = listaCategorias.get(i); %>
                                    <option value="<%= c.getId() %>"><%= c.getNombre() %></option>
                                <% } %>
                            </select>
                            <div class="invalid-feedback">Selecciona una categoria.</div>
                        </div>
                        <div class="mb-2">
                            <label class="form-label fw-bold d-block">Proveedores</label>
                            <% for (int i = 0; i < listaProveedores.size(); i++) {
                                Proveedor pr = listaProveedores.get(i); %>
                                <div class="form-check">
                                    <input class="form-check-input" type="checkbox" name="proveedores" value="<%= pr.getId() %>" id="new_prov_<%= pr.getId() %>">
                                    <label class="form-check-label" for="new_prov_<%= pr.getId() %>"><%= pr.getNombre() %></label>
                                </div>
                            <% } %>
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancelar</button>
                        <button type="submit" class="btn btn-primary fw-bold">Guardar</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <div class="modal fade" id="modalEditarProducto" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog">
            <div class="modal-content">
                <form action="ProductoServlet" method="POST" class="needs-validation" novalidate>
                    <input type="hidden" name="accion" value="actualizar">
                    <input type="hidden" id="edit_prod_id" name="id">
                    <div class="modal-header bg-warning text-dark">
                        <h5 class="modal-title fw-bold">Modificar Producto</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                    </div>
                    <div class="modal-body">
                        <div class="mb-3">
                            <label class="form-label fw-bold">Nombre</label>
                            <input type="text" class="form-control" id="edit_prod_nombre" name="nombre" required minlength="2" maxlength="120">
                            <div class="invalid-feedback">Escribe un nombre valido (minimo 2 caracteres).</div>
                        </div>
                        <div class="row g-2 mb-3">
                            <div class="col-6">
                                <label class="form-label fw-bold">Precio</label>
                                <input type="number" class="form-control" id="edit_prod_precio" name="precio" required min="0.01" step="0.01">
                                <div class="invalid-feedback">Ingresa un precio mayor a 0.</div>
                            </div>
                            <div class="col-6">
                                <label class="form-label fw-bold">Stock</label>
                                <input type="number" class="form-control" id="edit_prod_stock" name="stock" required min="0" step="1">
                                <div class="invalid-feedback">El stock debe ser 0 o mayor.</div>
                            </div>
                        </div>
                        <div class="mb-3">
                            <label class="form-label fw-bold">Categoria</label>
                            <select class="form-select" id="edit_prod_categoria" name="idCategoria" required>
                                <option value="">Selecciona una categoria</option>
                                <% for (int i = 0; i < listaCategorias.size(); i++) {
                                    Categoria c = listaCategorias.get(i); %>
                                    <option value="<%= c.getId() %>"><%= c.getNombre() %></option>
                                <% } %>
                            </select>
                            <div class="invalid-feedback">Selecciona una categoria.</div>
                        </div>
                        <div class="mb-2">
                            <label class="form-label fw-bold d-block">Proveedores</label>
                            <% for (int i = 0; i < listaProveedores.size(); i++) {
                                Proveedor pr = listaProveedores.get(i); %>
                                <div class="form-check">
                                    <input class="form-check-input edit-prov-check" type="checkbox" name="proveedores" value="<%= pr.getId() %>" id="edit_prov_<%= pr.getId() %>">
                                    <label class="form-check-label" for="edit_prov_<%= pr.getId() %>"><%= pr.getNombre() %></label>
                                </div>
                            <% } %>
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancelar</button>
                        <button type="submit" class="btn btn-warning fw-bold">Actualizar</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
    <script src="js/validacion.js"></script>
    <script>
        var contexto = "<%= request.getContextPath() %>";

        document.addEventListener("DOMContentLoaded", function () {
            cargarSelectCategorias();

            document.getElementById("txtBuscar").addEventListener("input", function () {
                buscarProductosConFetch();
            });

            document.getElementById("selectFiltroCategoria").addEventListener("change", function () {
                buscarProductosConFetch();
            });

            document.getElementById("btnLimpiarFiltro").addEventListener("click", function () {
                document.getElementById("txtBuscar").value = "";
                document.getElementById("selectFiltroCategoria").value = "0";
                buscarProductosConFetch();
            });
        });

        function cargarSelectCategorias() {
            fetch(contexto + "/api/categorias")
                .then(function (resp) {
                    return resp.json();
                })
                .then(function (categorias) {
                    var select = document.getElementById("selectFiltroCategoria");
                    for (var i = 0; i < categorias.length; i++) {
                        var opcion = document.createElement("option");
                        opcion.value = categorias[i].id;
                        opcion.textContent = categorias[i].nombre;
                        select.appendChild(opcion);
                    }
                });
        }

        function buscarProductosConFetch() {
            var texto = document.getElementById("txtBuscar").value.trim();
            var categoriaId = document.getElementById("selectFiltroCategoria").value;
            var url = contexto + "/api/productos?buscar=" + encodeURIComponent(texto) + "&categoriaId=" + encodeURIComponent(categoriaId);

            fetch(url)
                .then(function (resp) {
                    return resp.json();
                })
                .then(function (productos) {
                    dibujarTablaProductos(productos);
                });
        }

        function dibujarTablaProductos(productos) {
            var tbody = document.getElementById("tbodyProductos");
            tbody.innerHTML = "";

            if (productos.length === 0) {
                var trVacio = document.createElement("tr");
                var tdVacio = document.createElement("td");
                tdVacio.colSpan = 7;
                tdVacio.className = "text-center py-4 text-muted";
                tdVacio.textContent = "No se encontraron productos.";
                trVacio.appendChild(tdVacio);
                tbody.appendChild(trVacio);
                return;
            }

            for (var i = 0; i < productos.length; i++) {
                var p = productos[i];
                var tr = document.createElement("tr");

                var tdId = document.createElement("td");
                var strongId = document.createElement("strong");
                strongId.textContent = "#" + p.id;
                tdId.appendChild(strongId);

                var tdNombre = document.createElement("td");
                var strongNombre = document.createElement("strong");
                strongNombre.textContent = p.nombre;
                tdNombre.appendChild(strongNombre);

                var tdCat = document.createElement("td");
                var spanCat = document.createElement("span");
                spanCat.className = "badge bg-info text-dark";
                spanCat.textContent = p.nombreCategoria || "";
                tdCat.appendChild(spanCat);

                var tdPrecio = document.createElement("td");
                tdPrecio.textContent = "$" + Number(p.precio).toFixed(2);

                var tdStock = document.createElement("td");
                tdStock.className = "text-center";
                var spanStock = document.createElement("span");
                spanStock.className = "badge bg-secondary";
                spanStock.textContent = p.stock;
                tdStock.appendChild(spanStock);

                var tdProv = document.createElement("td");
                tdProv.textContent = (p.proveedoresTexto && p.proveedoresTexto !== "") ? p.proveedoresTexto : "Sin proveedor";

                var tdAcc = document.createElement("td");
                tdAcc.className = "text-center";

                var btnEditar = document.createElement("button");
                btnEditar.type = "button";
                btnEditar.className = "btn btn-warning btn-sm me-1";
                btnEditar.textContent = "Editar";
                btnEditar.setAttribute("data-id", p.id);
                btnEditar.setAttribute("data-nombre", p.nombre);
                btnEditar.setAttribute("data-precio", p.precio);
                btnEditar.setAttribute("data-stock", p.stock);
                btnEditar.setAttribute("data-categoria", p.idCategoria);
                btnEditar.setAttribute("data-proveedores", p.proveedoresIds || "");
                btnEditar.onclick = function () {
                    abrirModalEditarDesdeBoton(this);
                };

                var linkEliminar = document.createElement("a");
                linkEliminar.href = "ProductoServlet?accion=eliminar&id=" + p.id;
                linkEliminar.className = "btn btn-danger btn-sm";
                linkEliminar.textContent = "Eliminar";
                linkEliminar.onclick = function () {
                    return confirm("Dar de baja este producto?");
                };

                tdAcc.appendChild(btnEditar);
                tdAcc.appendChild(linkEliminar);

                tr.appendChild(tdId);
                tr.appendChild(tdNombre);
                tr.appendChild(tdCat);
                tr.appendChild(tdPrecio);
                tr.appendChild(tdStock);
                tr.appendChild(tdProv);
                tr.appendChild(tdAcc);

                tbody.appendChild(tr);
            }
        }

        function abrirModalEditarDesdeBoton(boton) {
            document.getElementById("edit_prod_id").value = boton.getAttribute("data-id");
            document.getElementById("edit_prod_nombre").value = boton.getAttribute("data-nombre");
            document.getElementById("edit_prod_precio").value = boton.getAttribute("data-precio");
            document.getElementById("edit_prod_stock").value = boton.getAttribute("data-stock");
            document.getElementById("edit_prod_categoria").value = boton.getAttribute("data-categoria");

            var idsTexto = boton.getAttribute("data-proveedores") || "";
            var listaIds = idsTexto.split(",");
            var checks = document.querySelectorAll(".edit-prov-check");
            for (var i = 0; i < checks.length; i++) {
                checks[i].checked = false;
                for (var j = 0; j < listaIds.length; j++) {
                    if (checks[i].value === listaIds[j]) {
                        checks[i].checked = true;
                    }
                }
            }

            var modal = new bootstrap.Modal(document.getElementById("modalEditarProducto"));
            modal.show();
        }
    </script>
</body>
</html>
