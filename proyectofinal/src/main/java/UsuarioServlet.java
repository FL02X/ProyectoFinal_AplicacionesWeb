import com.datos.UsuarioDAO;
import com.modelo.Usuario;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.SQLException;
import java.util.List;

@WebServlet(name = "UsuarioServlet", urlPatterns = {"/UsuarioServlet"})
public class UsuarioServlet extends HttpServlet {

    private final UsuarioDAO usuarioDAO = new UsuarioDAO();

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        String accion = request.getParameter("accion");
        if (accion == null || accion.isEmpty()) {
            accion = "listar";
        }

        try {
            if (accion.equals("listar")) {
                listarUsuarios(request, response);
            } else if (accion.equals("insertar")) {
                insertarUsuario(request, response);
            } else if (accion.equals("actualizar")) {
                actualizarUsuario(request, response);
            } else if (accion.equals("eliminar")) {
                eliminarUsuario(request, response);
            } else if (accion.equals("desbloquear")) {
                desbloquearUsuario(request, response);
            } else {
                listarUsuarios(request, response);
            }
        } catch (NumberFormatException e) {
            request.getSession().setAttribute("mensajeError", "El identificador enviado no es valido.");
            response.sendRedirect("UsuarioServlet?accion=listar");
        } catch (SQLException e) {
            request.getSession().setAttribute("mensajeError", "Error al consultar la base de datos.");
            response.sendRedirect("UsuarioServlet?accion=listar");
        } catch (Exception e) {
            request.getSession().setAttribute("mensajeError", "Ocurrio un error inesperado.");
            response.sendRedirect("UsuarioServlet?accion=listar");
        }
    }

    private void listarUsuarios(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, ServletException, IOException {
        List<Usuario> lista = usuarioDAO.listar();
        request.setAttribute("listaUsuarios", lista);
        request.getRequestDispatcher("usuarios.jsp").forward(request, response);
    }

    private void insertarUsuario(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, IOException {
        String user = request.getParameter("usuario");
        String pass = request.getParameter("password");

        if (user == null || user.trim().length() < 3) {
            request.getSession().setAttribute("mensajeError", "El nombre de usuario debe tener al menos 3 caracteres.");
            response.sendRedirect("UsuarioServlet?accion=listar");
            return;
        }
        if (pass == null || pass.trim().length() < 4) {
            request.getSession().setAttribute("mensajeError", "La contrasena debe tener al menos 4 caracteres.");
            response.sendRedirect("UsuarioServlet?accion=listar");
            return;
        }

        usuarioDAO.insertar(user.trim(), pass.trim());
        request.getSession().setAttribute("mensajeExito", "Usuario registrado correctamente.");
        response.sendRedirect("UsuarioServlet?accion=listar");
    }

    private void actualizarUsuario(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, IOException {
        int id = Integer.parseInt(request.getParameter("id"));
        String user = request.getParameter("usuario");
        boolean bloqueado = "1".equals(request.getParameter("bloqueado"));
        String nuevaPass = request.getParameter("password");

        if (user == null || user.trim().length() < 3) {
            request.getSession().setAttribute("mensajeError", "El nombre de usuario debe tener al menos 3 caracteres.");
            response.sendRedirect("UsuarioServlet?accion=listar");
            return;
        }
        if (nuevaPass != null && !nuevaPass.trim().isEmpty() && nuevaPass.trim().length() < 4) {
            request.getSession().setAttribute("mensajeError", "La nueva contrasena debe tener al menos 4 caracteres.");
            response.sendRedirect("UsuarioServlet?accion=listar");
            return;
        }

        usuarioDAO.actualizar(id, user.trim(), bloqueado, nuevaPass);
        request.getSession().setAttribute("mensajeExito", "Usuario actualizado correctamente.");
        response.sendRedirect("UsuarioServlet?accion=listar");
    }

    private void eliminarUsuario(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, IOException {
        int id = Integer.parseInt(request.getParameter("id"));
        usuarioDAO.eliminar(id);
        request.getSession().setAttribute("mensajeExito", "Usuario eliminado correctamente.");
        response.sendRedirect("UsuarioServlet?accion=listar");
    }

    private void desbloquearUsuario(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, IOException {
        int id = Integer.parseInt(request.getParameter("id"));
        usuarioDAO.desbloquear(id);
        request.getSession().setAttribute("mensajeExito", "Cuenta desbloqueada correctamente.");
        response.sendRedirect("UsuarioServlet?accion=listar");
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
