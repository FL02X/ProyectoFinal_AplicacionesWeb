<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    HttpSession sesionActiva = request.getSession(false);
    if (sesionActiva != null && sesionActiva.getAttribute("usuario") != null) {
        response.sendRedirect("principal.jsp");
        return;
    }

    String usuarioCookie = "";
    String passwordCookie = "";
    String recordarCheck = "";

    Cookie[] cookies = request.getCookies();
    if (cookies != null) {
        for (int i = 0; i < cookies.length; i++) {
            if (cookies[i].getName().equals("cookie_user")) {
                usuarioCookie = cookies[i].getValue();
            }
            if (cookies[i].getName().equals("cookie_pass")) {
                passwordCookie = cookies[i].getValue();
            }
        }
    }

    if (!usuarioCookie.isEmpty() && !passwordCookie.isEmpty()) {
        recordarCheck = "checked";
    }
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Inicio de Sesion - MiTiendaWeb</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="css/estilos.css" rel="stylesheet">
</head>
<body class="bg-light d-flex align-items-center min-vh-100">
    <div class="container">
        <div class="row justify-content-center">
            <div class="col-sm-10 col-md-6 col-lg-4">
                <div class="card shadow-sm border-0">
                    <div class="card-header bg-dark text-white text-center py-3">
                        <h4 class="mb-0">Acceso al Sistema</h4>
                    </div>
                    <div class="card-body p-4">
                        <% if (request.getAttribute("error") != null) { %>
                            <div class="alert alert-danger" role="alert">
                                <%= request.getAttribute("error") %>
                            </div>
                        <% } %>

                        <form id="loginForm" action="LoginServlet" method="POST" class="needs-validation" novalidate>
                            <div class="mb-3">
                                <label for="usuario" class="form-label fw-bold">Usuario</label>
                                <input type="text" class="form-control" id="usuario" name="usuario"
                                       value="<%= usuarioCookie %>" required minlength="3" placeholder="Ingresa tu usuario">
                                <div class="invalid-feedback">Escribe tu nombre de usuario.</div>
                            </div>

                            <div class="mb-3">
                                <label for="password" class="form-label fw-bold">Contrasena</label>
                                <input type="password" class="form-control" id="password" name="password"
                                       value="<%= passwordCookie %>" required minlength="3" placeholder="Ingresa tu contrasena">
                                <div class="invalid-feedback">Escribe tu contrasena.</div>
                            </div>

                            <div class="form-check mb-3">
                                <input type="checkbox" class="form-check-input" id="recordar" name="recordar" <%= recordarCheck %>>
                                <label class="form-check-label" for="recordar">Recordar mis credenciales</label>
                            </div>

                            <div class="d-grid">
                                <button type="submit" class="btn btn-primary fw-bold">Ingresar</button>
                            </div>
                        </form>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
    <script src="js/validacion.js"></script>
</body>
</html>
