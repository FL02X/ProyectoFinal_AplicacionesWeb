IF OBJECT_ID('usuarios', 'U') IS NULL
BEGIN
    CREATE TABLE usuarios (
        id INT IDENTITY(1,1) PRIMARY KEY,
        usuario VARCHAR(50) NOT NULL UNIQUE,
        password_hash VARCHAR(128) NOT NULL,
        intentos_fallidos INT NOT NULL DEFAULT 0,
        bloqueado BIT NOT NULL DEFAULT 0,
        fecha_bloqueo DATETIME NULL
    );
END
GO

IF OBJECT_ID('categorias', 'U') IS NULL
BEGIN
    CREATE TABLE categorias (
        id INT IDENTITY(1,1) PRIMARY KEY,
        nombre VARCHAR(100) NOT NULL,
        descripcion VARCHAR(255) NULL,
        activo BIT NOT NULL DEFAULT 1
    );
END
GO

IF OBJECT_ID('proveedores', 'U') IS NULL
BEGIN
    CREATE TABLE proveedores (
        id INT IDENTITY(1,1) PRIMARY KEY,
        nombre VARCHAR(120) NOT NULL,
        telefono VARCHAR(30) NULL,
        correo VARCHAR(100) NULL,
        activo BIT NOT NULL DEFAULT 1
    );
END
GO

IF OBJECT_ID('productos', 'U') IS NULL
BEGIN
    CREATE TABLE productos (
        id INT IDENTITY(1,1) PRIMARY KEY,
        nombre VARCHAR(120) NOT NULL,
        precio DECIMAL(10,2) NOT NULL,
        stock INT NOT NULL DEFAULT 0,
        activo BIT NOT NULL DEFAULT 1,
        id_categoria INT NOT NULL,
        id_usuario INT NULL,
        CONSTRAINT FK_productos_categorias FOREIGN KEY (id_categoria) REFERENCES categorias(id),
        CONSTRAINT FK_productos_usuarios FOREIGN KEY (id_usuario) REFERENCES usuarios(id)
    );
END
GO

IF OBJECT_ID('producto_proveedor', 'U') IS NULL
BEGIN
    CREATE TABLE producto_proveedor (
        id_producto INT NOT NULL,
        id_proveedor INT NOT NULL,
        precio_compra DECIMAL(10,2) NOT NULL DEFAULT 0,
        CONSTRAINT PK_producto_proveedor PRIMARY KEY (id_producto, id_proveedor),
        CONSTRAINT FK_pp_producto FOREIGN KEY (id_producto) REFERENCES productos(id),
        CONSTRAINT FK_pp_proveedor FOREIGN KEY (id_proveedor) REFERENCES proveedores(id)
    );
END
GO

IF NOT EXISTS (SELECT 1 FROM categorias)
BEGIN
    INSERT INTO categorias (nombre, descripcion, activo) VALUES ('Electronica', 'Equipos y accesorios electronicos', 1);
    INSERT INTO categorias (nombre, descripcion, activo) VALUES ('Papeleria', 'Articulos de oficina y escuela', 1);
    INSERT INTO categorias (nombre, descripcion, activo) VALUES ('Hogar', 'Productos para el hogar', 1);
END
GO

IF NOT EXISTS (SELECT 1 FROM proveedores)
BEGIN
    INSERT INTO proveedores (nombre, telefono, correo, activo) VALUES ('Distribuidora Norte', '6441234567', 'ventas@norte.com', 1);
    INSERT INTO proveedores (nombre, telefono, correo, activo) VALUES ('Tecnologia Global', '6449876543', 'contacto@tecglobal.com', 1);
    INSERT INTO proveedores (nombre, telefono, correo, activo) VALUES ('Comercial Sonora', '6445551122', 'pedidos@sonora.com', 1);
END
GO

IF NOT EXISTS (SELECT 1 FROM productos)
BEGIN
    INSERT INTO productos (nombre, precio, stock, activo, id_categoria, id_usuario) VALUES ('Teclado USB', 350.00, 15, 1, 1, NULL);
    INSERT INTO productos (nombre, precio, stock, activo, id_categoria, id_usuario) VALUES ('Mouse Inalambrico', 280.50, 20, 1, 1, NULL);
    INSERT INTO productos (nombre, precio, stock, activo, id_categoria, id_usuario) VALUES ('Cuaderno Profesional', 45.00, 50, 1, 2, NULL);
    INSERT INTO productos (nombre, precio, stock, activo, id_categoria, id_usuario) VALUES ('Lampara de Escritorio', 420.00, 8, 1, 3, NULL);
END
GO

IF NOT EXISTS (SELECT 1 FROM producto_proveedor)
BEGIN
    INSERT INTO producto_proveedor (id_producto, id_proveedor, precio_compra) VALUES (1, 1, 250.00);
    INSERT INTO producto_proveedor (id_producto, id_proveedor, precio_compra) VALUES (1, 2, 240.00);
    INSERT INTO producto_proveedor (id_producto, id_proveedor, precio_compra) VALUES (2, 2, 190.00);
    INSERT INTO producto_proveedor (id_producto, id_proveedor, precio_compra) VALUES (3, 3, 25.00);
    INSERT INTO producto_proveedor (id_producto, id_proveedor, precio_compra) VALUES (4, 1, 310.00);
END
GO
