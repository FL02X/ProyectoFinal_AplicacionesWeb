import com.datos.CategoriaDAO;
import com.datos.ProductoDAO;
import com.datos.ProveedorDAO;
import com.modelo.Categoria;
import com.modelo.Producto;
import com.modelo.Proveedor;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.SQLException;
import java.util.List;

@WebServlet(name = "ProductoServlet", urlPatterns = {"/ProductoServlet"})
public class ProductoServlet extends HttpServlet {

    private final ProductoDAO productoDAO = new ProductoDAO();
    private final CategoriaDAO categoriaDAO = new CategoriaDAO();
    private final ProveedorDAO proveedorDAO = new ProveedorDAO();

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        String accion = request.getParameter("accion");
        if (accion == null || accion.isEmpty()) {
            accion = "listar";
        }

        try {
            if (accion.equals("listar")) {
                listarProductos(request, response);
            } else if (accion.equals("insertar")) {
                insertarProducto(request, response);
            } else if (accion.equals("actualizar")) {
                actualizarProducto(request, response);
            } else if (accion.equals("eliminar")) {
                eliminarProducto(request, response);
            } else {
                listarProductos(request, response);
            }
        } catch (NumberFormatException e) {
            request.getSession().setAttribute("mensajeError", "Precio, stock o categoria deben ser valores numericos validos.");
            response.sendRedirect("ProductoServlet?accion=listar");
        } catch (SQLException e) {
            request.getSession().setAttribute("mensajeError", "Error al operar productos en la base de datos.");
            response.sendRedirect("ProductoServlet?accion=listar");
        } catch (Exception e) {
            request.getSession().setAttribute("mensajeError", "Ocurrio un error inesperado.");
            response.sendRedirect("ProductoServlet?accion=listar");
        }
    }

    private void listarProductos(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, ServletException, IOException {
        List<Producto> listaProductos = productoDAO.listar();
        List<Categoria> listaCategorias = categoriaDAO.listar();
        List<Proveedor> listaProveedores = proveedorDAO.listar();

        request.setAttribute("listaProductos", listaProductos);
        request.setAttribute("listaCategorias", listaCategorias);
        request.setAttribute("listaProveedores", listaProveedores);
        request.getRequestDispatcher("productos.jsp").forward(request, response);
    }

    private void insertarProducto(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, IOException {
        String nombre = request.getParameter("nombre");
        String precioStr = request.getParameter("precio");
        String stockStr = request.getParameter("stock");
        String categoriaStr = request.getParameter("idCategoria");
        String[] proveedores = request.getParameterValues("proveedores");

        if (nombre == null || nombre.trim().length() < 2) {
            request.getSession().setAttribute("mensajeError", "El nombre del producto debe tener al menos 2 caracteres.");
            response.sendRedirect("ProductoServlet?accion=listar");
            return;
        }

        double precio = Double.parseDouble(precioStr);
        int stock = Integer.parseInt(stockStr);
        int idCategoria = Integer.parseInt(categoriaStr);

        if (precio <= 0 || stock < 0 || idCategoria <= 0) {
            request.getSession().setAttribute("mensajeError", "El precio debe ser mayor a 0, el stock mayor o igual a 0 y debes elegir una categoria.");
            response.sendRedirect("ProductoServlet?accion=listar");
            return;
        }

        Producto p = new Producto();
        p.setNombre(nombre.trim());
        p.setPrecio(precio);
        p.setStock(stock);
        p.setIdCategoria(idCategoria);

        HttpSession sesion = request.getSession(false);
        if (sesion != null && sesion.getAttribute("idUsuario") != null) {
            p.setIdUsuario((Integer) sesion.getAttribute("idUsuario"));
        }

        int nuevoId = productoDAO.insertar(p);
        if (nuevoId > 0) {
            proveedorDAO.guardarProveedoresDeProducto(nuevoId, proveedores);
        }

        request.getSession().setAttribute("mensajeExito", "Producto registrado correctamente.");
        response.sendRedirect("ProductoServlet?accion=listar");
    }

    private void actualizarProducto(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, IOException {
        int id = Integer.parseInt(request.getParameter("id"));
        String nombre = request.getParameter("nombre");
        double precio = Double.parseDouble(request.getParameter("precio"));
        int stock = Integer.parseInt(request.getParameter("stock"));
        int idCategoria = Integer.parseInt(request.getParameter("idCategoria"));
        String[] proveedores = request.getParameterValues("proveedores");

        if (nombre == null || nombre.trim().length() < 2) {
            request.getSession().setAttribute("mensajeError", "El nombre del producto debe tener al menos 2 caracteres.");
            response.sendRedirect("ProductoServlet?accion=listar");
            return;
        }
        if (precio <= 0 || stock < 0 || idCategoria <= 0) {
            request.getSession().setAttribute("mensajeError", "Datos numericos invalidos para el producto.");
            response.sendRedirect("ProductoServlet?accion=listar");
            return;
        }

        Producto p = new Producto();
        p.setId(id);
        p.setNombre(nombre.trim());
        p.setPrecio(precio);
        p.setStock(stock);
        p.setIdCategoria(idCategoria);

        productoDAO.actualizar(p);
        proveedorDAO.guardarProveedoresDeProducto(id, proveedores);

        request.getSession().setAttribute("mensajeExito", "Producto actualizado correctamente.");
        response.sendRedirect("ProductoServlet?accion=listar");
    }

    private void eliminarProducto(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, IOException {
        int id = Integer.parseInt(request.getParameter("id"));
        productoDAO.eliminarLogico(id);
        request.getSession().setAttribute("mensajeExito", "Producto dado de baja correctamente.");
        response.sendRedirect("ProductoServlet?accion=listar");
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response);
    }
}
