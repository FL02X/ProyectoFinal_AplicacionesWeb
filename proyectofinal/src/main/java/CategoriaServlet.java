import com.datos.CategoriaDAO;
import com.modelo.Categoria;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.SQLException;
import java.util.List;

@WebServlet(name = "CategoriaServlet", urlPatterns = {"/CategoriaServlet"})
public class CategoriaServlet extends HttpServlet {

    private final CategoriaDAO categoriaDAO = new CategoriaDAO();

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        String accion = request.getParameter("accion");
        if (accion == null || accion.isEmpty()) {
            accion = "listar";
        }

        try {
            if (accion.equals("listar")) {
                listarCategorias(request, response);
            } else if (accion.equals("insertar")) {
                insertarCategoria(request, response);
            } else if (accion.equals("actualizar")) {
                actualizarCategoria(request, response);
            } else if (accion.equals("eliminar")) {
                eliminarCategoria(request, response);
            } else {
                listarCategorias(request, response);
            }
        } catch (NumberFormatException e) {
            request.getSession().setAttribute("mensajeError", "El identificador de categoria no es valido.");
            response.sendRedirect("CategoriaServlet?accion=listar");
        } catch (SQLException e) {
            request.getSession().setAttribute("mensajeError", "Error al operar categorias en la base de datos.");
            response.sendRedirect("CategoriaServlet?accion=listar");
        } catch (Exception e) {
            request.getSession().setAttribute("mensajeError", "Ocurrio un error inesperado.");
            response.sendRedirect("CategoriaServlet?accion=listar");
        }
    }

    private void listarCategorias(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, ServletException, IOException {
        List<Categoria> lista = categoriaDAO.listar();
        request.setAttribute("listaCategorias", lista);
        request.getRequestDispatcher("categorias.jsp").forward(request, response);
    }

    private void insertarCategoria(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, IOException {
        String nombre = request.getParameter("nombre");
        String descripcion = request.getParameter("descripcion");

        if (nombre == null || nombre.trim().length() < 2) {
            request.getSession().setAttribute("mensajeError", "El nombre de la categoria debe tener al menos 2 caracteres.");
            response.sendRedirect("CategoriaServlet?accion=listar");
            return;
        }

        if (descripcion == null) {
            descripcion = "";
        }

        Categoria c = new Categoria();
        c.setNombre(nombre.trim());
        c.setDescripcion(descripcion.trim());

        categoriaDAO.insertar(c);
        request.getSession().setAttribute("mensajeExito", "Categoria registrada correctamente.");
        response.sendRedirect("CategoriaServlet?accion=listar");
    }

    private void actualizarCategoria(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, IOException {
        int id = Integer.parseInt(request.getParameter("id"));
        String nombre = request.getParameter("nombre");
        String descripcion = request.getParameter("descripcion");

        if (nombre == null || nombre.trim().length() < 2) {
            request.getSession().setAttribute("mensajeError", "El nombre de la categoria debe tener al menos 2 caracteres.");
            response.sendRedirect("CategoriaServlet?accion=listar");
            return;
        }

        if (descripcion == null) {
            descripcion = "";
        }

        Categoria c = new Categoria();
        c.setId(id);
        c.setNombre(nombre.trim());
        c.setDescripcion(descripcion.trim());

        categoriaDAO.actualizar(c);
        request.getSession().setAttribute("mensajeExito", "Categoria actualizada correctamente.");
        response.sendRedirect("CategoriaServlet?accion=listar");
    }

    private void eliminarCategoria(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, IOException {
        int id = Integer.parseInt(request.getParameter("id"));
        categoriaDAO.eliminarLogico(id);
        request.getSession().setAttribute("mensajeExito", "Categoria eliminada correctamente.");
        response.sendRedirect("CategoriaServlet?accion=listar");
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
