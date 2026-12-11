<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    String usuarioLogueado = (String) session.getAttribute("usuario");
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Panel Principal - MiTiendaWeb</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="css/estilos.css" rel="stylesheet">
</head>
<body class="bg-light">

    <%@include file="menu.jsp" %>

    <main class="container my-5">
        <div class="card shadow-sm border-0 mb-4">
            <div class="card-header bg-primary text-white py-3">
                <h4 class="mb-0">Panel de Control</h4>
            </div>
            <div class="card-body p-4">
                <h5 class="card-title">Hola, <%= usuarioLogueado %></h5>
                <p class="card-text text-muted mb-0">
                    Bienvenido al sistema de gestion de inventario. Selecciona un modulo para administrar la informacion.
                </p>
            </div>
        </div>

        <div class="row g-3">
            <div class="col-md-6 col-lg-3">
                <div class="card h-100 shadow-sm border-0">
                    <div class="card-body d-flex flex-column">
                        <h5 class="card-title">Usuarios</h5>
                        <p class="card-text text-muted flex-grow-1">Alta, edicion, desbloqueo y eliminacion de cuentas de acceso.</p>
                        <a href="UsuarioServlet?accion=listar" class="btn btn-primary btn-sm">Ir a Usuarios</a>
                    </div>
                </div>
            </div>

            <div class="col-md-6 col-lg-3">
                <div class="card h-100 shadow-sm border-0">
                    <div class="card-body d-flex flex-column">
                        <h5 class="card-title">Categorias</h5>
                        <p class="card-text text-muted flex-grow-1">Catalogo de categorias para organizar los productos.</p>
                        <a href="CategoriaServlet?accion=listar" class="btn btn-success btn-sm">Ir a Categorias</a>
                    </div>
                </div>
            </div>

            <div class="col-md-6 col-lg-3">
                <div class="card h-100 shadow-sm border-0">
                    <div class="card-body d-flex flex-column">
                        <h5 class="card-title">Productos</h5>
                        <p class="card-text text-muted flex-grow-1">CRUD de productos con categorias, proveedores y busqueda en tiempo real.</p>
                        <a href="ProductoServlet?accion=listar" class="btn btn-warning btn-sm">Ir a Productos</a>
                    </div>
                </div>
            </div>

            <div class="col-md-6 col-lg-3">
                <div class="card h-100 shadow-sm border-0">
                    <div class="card-body d-flex flex-column">
                        <h5 class="card-title">API REST</h5>
                        <p class="card-text text-muted flex-grow-1">Consumo de GET, POST, PUT y DELETE usando fetch y JSON.</p>
                        <a href="api_productos.jsp" class="btn btn-dark btn-sm">Ir a API REST</a>
                    </div>
                </div>
            </div>
        </div>
    </main>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
