import com.datos.CategoriaDAO;
import com.datos.ProductoDAO;
import com.google.gson.Gson;
import com.google.gson.JsonSyntaxException;
import com.modelo.Producto;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.BufferedReader;
import java.io.IOException;
import java.io.PrintWriter;
import java.sql.SQLException;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@WebServlet(name = "ProductoApiServlet", urlPatterns = {"/api/productos", "/api/productos/*"})
public class ProductoApiServlet extends HttpServlet {

    private final ProductoDAO productoDAO = new ProductoDAO();
    private final CategoriaDAO categoriaDAO = new CategoriaDAO();
    private final Gson gson = new Gson();

    private void prepararRespuestaJson(HttpServletResponse response) {
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
    }

    private void enviarJson(HttpServletResponse response, int codigo, Object cuerpo) throws IOException {
        response.setStatus(codigo);
        try (PrintWriter out = response.getWriter()) {
            out.print(gson.toJson(cuerpo));
        }
    }

    private void enviarMensaje(HttpServletResponse response, int codigo, String clave, String texto) throws IOException {
        Map<String, String> respuesta = new HashMap<String, String>();
        respuesta.put(clave, texto);
        enviarJson(response, codigo, respuesta);
    }

    private Integer obtenerIdDeRuta(HttpServletRequest request) {
        String pathInfo = request.getPathInfo();
        if (pathInfo == null || pathInfo.equals("/")) {
            return null;
        }
        String textoId = pathInfo.substring(1);
        if (textoId.endsWith("/")) {
            textoId = textoId.substring(0, textoId.length() - 1);
        }
        return Integer.valueOf(Integer.parseInt(textoId));
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        prepararRespuestaJson(response);

        try {
            String pathInfo = request.getPathInfo();

            if (pathInfo == null || pathInfo.equals("/")) {
                String buscar = request.getParameter("buscar");
                String categoriaParam = request.getParameter("categoriaId");
                int idCategoria = 0;

                if (categoriaParam != null && !categoriaParam.trim().isEmpty()) {
                    idCategoria = Integer.parseInt(categoriaParam.trim());
                }

                List<Producto> lista = productoDAO.buscar(buscar, idCategoria);
                enviarJson(response, HttpServletResponse.SC_OK, lista);
            } else {
                int id = obtenerIdDeRuta(request).intValue();
                Producto producto = productoDAO.buscarPorId(id);

                if (producto == null) {
                    enviarMensaje(response, HttpServletResponse.SC_NOT_FOUND, "error", "Producto no encontrado.");
                } else {
                    enviarJson(response, HttpServletResponse.SC_OK, producto);
                }
            }
        } catch (NumberFormatException e) {
            enviarMensaje(response, HttpServletResponse.SC_BAD_REQUEST, "error", "El parametro numerico no es valido.");
        } catch (SQLException e) {
            enviarMensaje(response, HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "error", "Error al consultar productos.");
        } catch (Exception e) {
            enviarMensaje(response, HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "error", "Error interno del servidor.");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        prepararRespuestaJson(response);

        try {
            BufferedReader lector = request.getReader();
            Producto producto = gson.fromJson(lector, Producto.class);

            if (producto == null || producto.getNombre() == null || producto.getNombre().trim().length() < 2) {
                enviarMensaje(response, HttpServletResponse.SC_BAD_REQUEST, "error", "El nombre del producto es obligatorio (minimo 2 caracteres).");
                return;
            }
            if (producto.getPrecio() <= 0) {
                enviarMensaje(response, HttpServletResponse.SC_BAD_REQUEST, "error", "El precio debe ser mayor a 0.");
                return;
            }
            if (producto.getStock() < 0) {
                enviarMensaje(response, HttpServletResponse.SC_BAD_REQUEST, "error", "El stock no puede ser negativo.");
                return;
            }
            if (producto.getIdCategoria() <= 0 || categoriaDAO.buscarPorId(producto.getIdCategoria()) == null) {
                enviarMensaje(response, HttpServletResponse.SC_BAD_REQUEST, "error", "La categoria seleccionada no existe.");
                return;
            }

            producto.setNombre(producto.getNombre().trim());
            HttpSession sesion = request.getSession(false);
            if (sesion != null && sesion.getAttribute("idUsuario") != null) {
                producto.setIdUsuario((Integer) sesion.getAttribute("idUsuario"));
            }

            int nuevoId = productoDAO.insertar(producto);
            Producto creado = productoDAO.buscarPorId(nuevoId);
            enviarJson(response, HttpServletResponse.SC_CREATED, creado);

        } catch (JsonSyntaxException e) {
            enviarMensaje(response, HttpServletResponse.SC_BAD_REQUEST, "error", "El formato JSON enviado no es valido.");
        } catch (SQLException e) {
            enviarMensaje(response, HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "error", "No se pudo guardar el producto.");
        } catch (Exception e) {
            enviarMensaje(response, HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "error", "Error interno del servidor.");
        }
    }

    @Override
    protected void doPut(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        prepararRespuestaJson(response);

        try {
            Integer id = obtenerIdDeRuta(request);
            if (id == null || id.intValue() <= 0) {
                enviarMensaje(response, HttpServletResponse.SC_BAD_REQUEST, "error", "Debes indicar el ID del producto en la URL.");
                return;
            }

            Producto existente = productoDAO.buscarPorId(id.intValue());
            if (existente == null) {
                enviarMensaje(response, HttpServletResponse.SC_NOT_FOUND, "error", "Producto no encontrado.");
                return;
            }

            BufferedReader lector = request.getReader();
            Producto datos = gson.fromJson(lector, Producto.class);

            if (datos == null || datos.getNombre() == null || datos.getNombre().trim().length() < 2) {
                enviarMensaje(response, HttpServletResponse.SC_BAD_REQUEST, "error", "El nombre del producto es obligatorio (minimo 2 caracteres).");
                return;
            }
            if (datos.getPrecio() <= 0) {
                enviarMensaje(response, HttpServletResponse.SC_BAD_REQUEST, "error", "El precio debe ser mayor a 0.");
                return;
            }
            if (datos.getStock() < 0) {
                enviarMensaje(response, HttpServletResponse.SC_BAD_REQUEST, "error", "El stock no puede ser negativo.");
                return;
            }
            if (datos.getIdCategoria() <= 0 || categoriaDAO.buscarPorId(datos.getIdCategoria()) == null) {
                enviarMensaje(response, HttpServletResponse.SC_BAD_REQUEST, "error", "La categoria seleccionada no existe.");
                return;
            }

            datos.setId(id.intValue());
            datos.setNombre(datos.getNombre().trim());
            productoDAO.actualizar(datos);

            Producto actualizado = productoDAO.buscarPorId(id.intValue());
            enviarJson(response, HttpServletResponse.SC_OK, actualizado);

        } catch (NumberFormatException e) {
            enviarMensaje(response, HttpServletResponse.SC_BAD_REQUEST, "error", "El ID de la URL no es valido.");
        } catch (JsonSyntaxException e) {
            enviarMensaje(response, HttpServletResponse.SC_BAD_REQUEST, "error", "El formato JSON enviado no es valido.");
        } catch (SQLException e) {
            enviarMensaje(response, HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "error", "No se pudo actualizar el producto.");
        } catch (Exception e) {
            enviarMensaje(response, HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "error", "Error interno del servidor.");
        }
    }

    @Override
    protected void doDelete(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        prepararRespuestaJson(response);

        try {
            Integer id = obtenerIdDeRuta(request);
            if (id == null || id.intValue() <= 0) {
                enviarMensaje(response, HttpServletResponse.SC_BAD_REQUEST, "error", "Debes indicar el ID del producto en la URL.");
                return;
            }

            Producto existente = productoDAO.buscarPorId(id.intValue());
            if (existente == null) {
                enviarMensaje(response, HttpServletResponse.SC_NOT_FOUND, "error", "Producto no encontrado.");
                return;
            }

            productoDAO.eliminarLogico(id.intValue());
            enviarMensaje(response, HttpServletResponse.SC_OK, "mensaje", "Producto dado de baja correctamente.");

        } catch (NumberFormatException e) {
            enviarMensaje(response, HttpServletResponse.SC_BAD_REQUEST, "error", "El ID de la URL no es valido.");
        } catch (SQLException e) {
            enviarMensaje(response, HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "error", "No se pudo eliminar el producto.");
        } catch (Exception e) {
            enviarMensaje(response, HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "error", "Error interno del servidor.");
        }
    }
}
