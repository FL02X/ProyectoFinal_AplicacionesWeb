<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    HttpSession sesionActual = request.getSession(false);
    String destino = (sesionActual != null && sesionActual.getAttribute("usuario") != null) ? "principal.jsp" : "index.jsp";
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Error 404 - Pagina no encontrada</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body class="bg-light d-flex align-items-center min-vh-100">
    <div class="container">
        <div class="row justify-content-center">
            <div class="col-md-6">
                <div class="card shadow-sm border-0 text-center">
                    <div class="card-body p-5">
                        <h1 class="display-3 fw-bold text-warning">404</h1>
                        <h4 class="mb-3">Pagina no encontrada</h4>
                        <p class="text-muted mb-4">
                            La ruta que intentaste abrir no existe o fue movida.
                        </p>
                        <a href="<%= request.getContextPath() %>/<%= destino %>" class="btn btn-primary">
                            Volver al inicio
                        </a>
                    </div>
                </div>
            </div>
        </div>
    </div>
</body>
</html>
