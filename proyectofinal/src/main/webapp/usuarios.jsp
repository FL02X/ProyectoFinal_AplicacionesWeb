<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="com.modelo.Usuario"%>
<%
    String usuarioLogueado = (String) session.getAttribute("usuario");

    List<Usuario> listaUsuarios = (List<Usuario>) request.getAttribute("listaUsuarios");
    if (listaUsuarios == null) {
        response.sendRedirect("UsuarioServlet?accion=listar");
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
    <title>Catalogo de Usuarios - MiTiendaWeb</title>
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
            <div class="card-header bg-primary text-white d-flex justify-content-between align-items-center py-3">
                <h4 class="mb-0">Catalogo de Usuarios</h4>
                <button type="button" class="btn btn-light btn-sm fw-bold" data-bs-toggle="modal" data-bs-target="#modalNuevoUsuario">
                    + Nuevo Usuario
                </button>
            </div>
            <div class="card-body p-0">
                <div class="table-responsive">
                    <table class="table table-striped table-hover align-middle mb-0">
                        <thead class="table-dark">
                            <tr>
                                <th>ID</th>
                                <th>Nombre de Usuario</th>
                                <th class="text-center">Intentos Fallidos</th>
                                <th class="text-center">Estado</th>
                                <th>Fecha Bloqueo</th>
                                <th class="text-center">Acciones</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% if (listaUsuarios.isEmpty()) { %>
                                <tr><td colspan="6" class="text-center py-4 text-muted">No existen usuarios registrados.</td></tr>
                            <% } else {
                                for (int i = 0; i < listaUsuarios.size(); i++) {
                                    Usuario u = listaUsuarios.get(i); %>
                                <tr>
                                    <td><strong>#<%= u.getId() %></strong></td>
                                    <td><strong><%= u.getUsuario() %></strong></td>
                                    <td class="text-center"><span class="badge bg-secondary"><%= u.getIntentosFallidos() %> / 3</span></td>
                                    <td class="text-center">
                                        <% if (u.isBloqueado()) { %>
                                            <span class="badge bg-danger">Bloqueado</span>
                                        <% } else { %>
                                            <span class="badge bg-success">Activo</span>
                                        <% } %>
                                    </td>
                                    <td><%= (u.getFechaBloqueo() != null) ? u.getFechaBloqueo() : "--" %></td>
                                    <td class="text-center">
                                        <button type="button" class="btn btn-warning btn-sm"
                                                data-id="<%= u.getId() %>"
                                                data-usuario="<%= u.getUsuario() %>"
                                                data-bloqueado="<%= u.isBloqueado() ? "1" : "0" %>"
                                                onclick="abrirModalEditar(this)">
                                            Editar
                                        </button>
                                        <% if (u.isBloqueado()) { %>
                                            <a href="UsuarioServlet?accion=desbloquear&id=<%= u.getId() %>"
                                               class="btn btn-info btn-sm text-white"
                                               onclick="return confirm('Desbloquear este usuario?');">
                                                Desbloquear
                                            </a>
                                        <% } %>
                                        <a href="UsuarioServlet?accion=eliminar&id=<%= u.getId() %>"
                                           class="btn btn-danger btn-sm"
                                           onclick="return confirm('Eliminar este usuario?');">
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

    <div class="modal fade" id="modalNuevoUsuario" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog">
            <div class="modal-content">
                <form action="UsuarioServlet" method="POST" class="needs-validation" novalidate>
                    <input type="hidden" name="accion" value="insertar">
                    <div class="modal-header bg-primary text-white">
                        <h5 class="modal-title">Registrar Nuevo Usuario</h5>
                        <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
                    </div>
                    <div class="modal-body">
                        <div class="mb-3">
                            <label class="form-label fw-bold">Nombre de Usuario</label>
                            <input type="text" class="form-control" name="usuario" required minlength="3" placeholder="Ej. jperez">
                            <div class="invalid-feedback">Ingresa un nombre de al menos 3 caracteres.</div>
                        </div>
                        <div class="mb-3">
                            <label class="form-label fw-bold">Contrasena Inicial</label>
                            <input type="password" class="form-control" name="password" required minlength="4" placeholder="Minimo 4 caracteres">
                            <div class="invalid-feedback">La contrasena debe tener al menos 4 caracteres.</div>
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

    <div class="modal fade" id="modalEditarUsuario" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog">
            <div class="modal-content">
                <form action="UsuarioServlet" method="POST" class="needs-validation" novalidate>
                    <input type="hidden" name="accion" value="actualizar">
                    <input type="hidden" id="edit_id" name="id">
                    <div class="modal-header bg-warning text-dark">
                        <h5 class="modal-title fw-bold">Modificar Usuario</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                    </div>
                    <div class="modal-body">
                        <div class="mb-3">
                            <label class="form-label fw-bold">Nombre de Usuario</label>
                            <input type="text" class="form-control" id="edit_usuario" name="usuario" required minlength="3">
                            <div class="invalid-feedback">Ingresa un nombre de al menos 3 caracteres.</div>
                        </div>
                        <div class="mb-3">
                            <label class="form-label fw-bold">Estado de Acceso</label>
                            <select class="form-select" id="edit_bloqueado" name="bloqueado">
                                <option value="0">Activo</option>
                                <option value="1">Bloqueado</option>
                            </select>
                        </div>
                        <div class="mb-3">
                            <label class="form-label fw-bold">Nueva Contrasena (Opcional)</label>
                            <input type="password" class="form-control" name="password" minlength="4" placeholder="Dejar vacio para conservar">
                            <div class="invalid-feedback">Si escribes contrasena debe tener al menos 4 caracteres.</div>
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
        function abrirModalEditar(boton) {
            document.getElementById("edit_id").value = boton.getAttribute("data-id");
            document.getElementById("edit_usuario").value = boton.getAttribute("data-usuario");
            document.getElementById("edit_bloqueado").value = boton.getAttribute("data-bloqueado");

            var modal = new bootstrap.Modal(document.getElementById("modalEditarUsuario"));
            modal.show();
        }
    </script>
</body>
</html>
