<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="com.modelo.Categoria"%>
<%
    String usuarioLogueado = (String) session.getAttribute("usuario");

    List<Categoria> listaCategorias = (List<Categoria>) request.getAttribute("listaCategorias");
    if (listaCategorias == null) {
        response.sendRedirect("CategoriaServlet?accion=listar");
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
    <title>Catalogo de Categorias - MiTiendaWeb</title>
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

        <div class="card shadow-sm border-0">
            <div class="card-header bg-success text-white d-flex justify-content-between align-items-center py-3">
                <h4 class="mb-0">Catalogo de Categorias</h4>
                <button type="button" class="btn btn-light btn-sm fw-bold" data-bs-toggle="modal" data-bs-target="#modalNuevaCategoria">
                    + Nueva Categoria
                </button>
            </div>
            <div class="card-body p-0">
                <div class="table-responsive">
                    <table class="table table-striped table-hover align-middle mb-0">
                        <thead class="table-dark">
                            <tr>
                                <th>ID</th>
                                <th>Nombre</th>
                                <th>Descripcion</th>
                                <th class="text-center">Acciones</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% if (listaCategorias.isEmpty()) { %>
                                <tr><td colspan="4" class="text-center py-4 text-muted">No hay categorias registradas.</td></tr>
                            <% } else {
                                for (int i = 0; i < listaCategorias.size(); i++) {
                                    Categoria c = listaCategorias.get(i);
                                    String desc = (c.getDescripcion() != null) ? c.getDescripcion() : ""; %>
                                <tr>
                                    <td><strong>#<%= c.getId() %></strong></td>
                                    <td><strong><%= c.getNombre() %></strong></td>
                                    <td><%= desc %></td>
                                    <td class="text-center">
                                        <button type="button" class="btn btn-warning btn-sm"
                                                data-id="<%= c.getId() %>"
                                                data-nombre="<%= c.getNombre() %>"
                                                data-descripcion="<%= desc %>"
                                                onclick="abrirModalEditarCategoria(this)">
                                            Editar
                                        </button>
                                        <a href="CategoriaServlet?accion=eliminar&id=<%= c.getId() %>"
                                           class="btn btn-danger btn-sm"
                                           onclick="return confirm('Dar de baja esta categoria?');">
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

    <div class="modal fade" id="modalNuevaCategoria" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog">
            <div class="modal-content">
                <form action="CategoriaServlet" method="POST" class="needs-validation" novalidate>
                    <input type="hidden" name="accion" value="insertar">
                    <div class="modal-header bg-success text-white">
                        <h5 class="modal-title">Registrar Nueva Categoria</h5>
                        <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
                    </div>
                    <div class="modal-body">
                        <div class="mb-3">
                            <label class="form-label fw-bold">Nombre</label>
                            <input type="text" class="form-control" name="nombre" required minlength="2" maxlength="100" placeholder="Ej. Electronica">
                            <div class="invalid-feedback">El nombre es obligatorio (minimo 2 caracteres).</div>
                        </div>
                        <div class="mb-3">
                            <label class="form-label fw-bold">Descripcion</label>
                            <textarea class="form-control" name="descripcion" rows="3" maxlength="255" placeholder="Descripcion corta"></textarea>
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancelar</button>
                        <button type="submit" class="btn btn-success fw-bold">Guardar</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <div class="modal fade" id="modalEditarCategoria" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog">
            <div class="modal-content">
                <form action="CategoriaServlet" method="POST" class="needs-validation" novalidate>
                    <input type="hidden" name="accion" value="actualizar">
                    <input type="hidden" id="edit_cat_id" name="id">
                    <div class="modal-header bg-warning text-dark">
                        <h5 class="modal-title fw-bold">Modificar Categoria</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                    </div>
                    <div class="modal-body">
                        <div class="mb-3">
                            <label class="form-label fw-bold">Nombre</label>
                            <input type="text" class="form-control" id="edit_cat_nombre" name="nombre" required minlength="2" maxlength="100">
                            <div class="invalid-feedback">El nombre es obligatorio (minimo 2 caracteres).</div>
                        </div>
                        <div class="mb-3">
                            <label class="form-label fw-bold">Descripcion</label>
                            <textarea class="form-control" id="edit_cat_descripcion" name="descripcion" rows="3" maxlength="255"></textarea>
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
        function abrirModalEditarCategoria(boton) {
            document.getElementById("edit_cat_id").value = boton.getAttribute("data-id");
            document.getElementById("edit_cat_nombre").value = boton.getAttribute("data-nombre");
            document.getElementById("edit_cat_descripcion").value = boton.getAttribute("data-descripcion");

            var modal = new bootstrap.Modal(document.getElementById("modalEditarCategoria"));
            modal.show();
        }
    </script>
</body>
</html>
