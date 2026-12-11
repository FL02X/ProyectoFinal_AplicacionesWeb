<nav class="navbar navbar-expand-lg navbar-dark bg-dark">
    <div class="container-fluid">
        <a class="navbar-brand fw-bold" href="principal.jsp">MiTiendaWeb</a>
        <button class="navbar-toggler" type="button" data-bs-toggle="collapse"
                data-bs-target="#menuNavegacion" aria-controls="menuNavegacion"
                aria-expanded="false" aria-label="Alternar navegacion">
            <span class="navbar-toggler-icon"></span>
        </button>
        <div class="collapse navbar-collapse" id="menuNavegacion">
            <ul class="navbar-nav me-auto mb-2 mb-lg-0">
                <li class="nav-item">
                    <a class="nav-link" href="principal.jsp">Inicio</a>
                </li>
                <li class="nav-item dropdown">
                    <a class="nav-link dropdown-toggle" href="#" role="button" data-bs-toggle="dropdown">
                        Catalogos
                    </a>
                    <ul class="dropdown-menu">
                        <li><a class="dropdown-item" href="UsuarioServlet?accion=listar">Usuarios</a></li>
                        <li><a class="dropdown-item" href="CategoriaServlet?accion=listar">Categorias</a></li>
                        <li><a class="dropdown-item" href="ProductoServlet?accion=listar">Productos</a></li>
                    </ul>
                </li>
                <li class="nav-item">
                    <a class="nav-link" href="api_productos.jsp">API REST (fetch)</a>
                </li>
            </ul>
            <div class="d-flex align-items-center">
                <span class="navbar-text text-white me-3">
                    Usuario: <span class="badge bg-primary fs-6"><%= session.getAttribute("usuario") %></span>
                </span>
                <a href="LogoutServlet" class="btn btn-outline-danger btn-sm">Cerrar Sesion</a>
            </div>
        </div>
    </div>
</nav>
