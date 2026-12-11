import com.datos.ConexionBD;
import com.datos.UsuarioDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.Cookie;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

public class LoginServlet extends HttpServlet {

    private static final int MAX_INTENTOS = 3;

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");

        String txtUsuario = request.getParameter("usuario");
        String txtContrasena = request.getParameter("password");
        String recordar = request.getParameter("recordar");

        if (txtUsuario == null || txtUsuario.trim().isEmpty() || txtContrasena == null || txtContrasena.trim().isEmpty()) {
            redireccionarConError(request, response, "Todos los campos son obligatorios.");
            return;
        }

        txtUsuario = txtUsuario.trim();

        try (Connection conn = ConexionBD.getInstancia().abrirConexion()) {
            String sqlCheck = "SELECT id, password_hash, intentos_fallidos, bloqueado FROM usuarios WHERE usuario = ?";
            try (PreparedStatement ps = conn.prepareStatement(sqlCheck)) {
                ps.setString(1, txtUsuario);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        int idUsuario = rs.getInt("id");
                        String passBD = rs.getString("password_hash");
                        int intentos = rs.getInt("intentos_fallidos");
                        boolean bloqueado = rs.getBoolean("bloqueado");

                        if (bloqueado) {
                            redireccionarConError(request, response, "Esta cuenta se encuentra bloqueada por seguridad.");
                            return;
                        }

                        String passCifradoUsuario = UsuarioDAO.cifrarSHA512(txtContrasena);

                        if (passCifradoUsuario.equals(passBD)) {
                            String sqlReset = "UPDATE usuarios SET intentos_fallidos = 0, bloqueado = 0, fecha_bloqueo = NULL WHERE id = ?";
                            try (PreparedStatement psReset = conn.prepareStatement(sqlReset)) {
                                psReset.setInt(1, idUsuario);
                                psReset.executeUpdate();
                            }

                            manejarCookies(response, txtUsuario, txtContrasena, recordar);

                            HttpSession sesion = request.getSession();
                            sesion.setAttribute("usuario", txtUsuario);
                            sesion.setAttribute("idUsuario", Integer.valueOf(idUsuario));
                            response.sendRedirect("principal.jsp");
                            return;
                        } else {
                            intentos++;
                            if (intentos >= MAX_INTENTOS) {
                                String sqlBlock = "UPDATE usuarios SET intentos_fallidos = ?, bloqueado = 1, fecha_bloqueo = GETDATE() WHERE id = ?";
                                try (PreparedStatement psBlock = conn.prepareStatement(sqlBlock)) {
                                    psBlock.setInt(1, intentos);
                                    psBlock.setInt(2, idUsuario);
                                    psBlock.executeUpdate();
                                }
                                redireccionarConError(request, response, "Contrasena incorrecta. Tu cuenta ha sido bloqueada.");
                            } else {
                                String sqlIntentos = "UPDATE usuarios SET intentos_fallidos = ? WHERE id = ?";
                                try (PreparedStatement psIntentos = conn.prepareStatement(sqlIntentos)) {
                                    psIntentos.setInt(1, intentos);
                                    psIntentos.setInt(2, idUsuario);
                                    psIntentos.executeUpdate();
                                }
                                int restantes = MAX_INTENTOS - intentos;
                                redireccionarConError(request, response, "Contrasena incorrecta. Te quedan " + restantes + " intentos.");
                            }
                        }
                    } else {
                        redireccionarConError(request, response, "El usuario ingresado no existe.");
                    }
                }
            }
        } catch (SQLException e) {
            redireccionarConError(request, response, "No se pudo conectar con la base de datos.");
        } catch (Exception e) {
            redireccionarConError(request, response, "Ocurrio un error al iniciar sesion.");
        }
    }

    private void manejarCookies(HttpServletResponse response, String user, String pass, String recordar) {
        if (recordar != null && recordar.equals("on")) {
            Cookie userCookie = new Cookie("cookie_user", user);
            Cookie passCookie = new Cookie("cookie_pass", pass);
            userCookie.setMaxAge(86400);
            passCookie.setMaxAge(86400);
            response.addCookie(userCookie);
            response.addCookie(passCookie);
        } else {
            Cookie userCookie = new Cookie("cookie_user", "");
            Cookie passCookie = new Cookie("cookie_pass", "");
            userCookie.setMaxAge(0);
            passCookie.setMaxAge(0);
            response.addCookie(userCookie);
            response.addCookie(passCookie);
        }
    }

    private void redireccionarConError(HttpServletRequest request, HttpServletResponse response, String msg)
            throws ServletException, IOException {
        request.setAttribute("error", msg);
        request.getRequestDispatcher("index.jsp").forward(request, response);
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.sendRedirect("index.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response);
    }
}
