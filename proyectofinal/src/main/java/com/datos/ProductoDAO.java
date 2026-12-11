package com.datos;

import com.modelo.Producto;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Types;
import java.util.ArrayList;
import java.util.List;

public class ProductoDAO {

    private final ProveedorDAO proveedorDAO = new ProveedorDAO();

    public List<Producto> listar() throws SQLException {
        return buscar("", 0);
    }

    public List<Producto> buscar(String texto, int idCategoria) throws SQLException {
        List<Producto> lista = new ArrayList<Producto>();
        String sql = "SELECT p.id, p.nombre, p.precio, p.stock, p.activo, p.id_categoria, c.nombre AS nombre_categoria, p.id_usuario "
                   + "FROM productos p INNER JOIN categorias c ON p.id_categoria = c.id "
                   + "WHERE p.activo = 1";

        boolean tieneTexto = (texto != null && !texto.trim().isEmpty());
        boolean tieneCategoria = (idCategoria > 0);

        if (tieneTexto) {
            sql = sql + " AND p.nombre LIKE ?";
        }
        if (tieneCategoria) {
            sql = sql + " AND p.id_categoria = ?";
        }
        sql = sql + " ORDER BY p.id DESC";

        try (Connection conn = ConexionBD.getInstancia().abrirConexion();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            int indice = 1;
            if (tieneTexto) {
                ps.setString(indice, "%" + texto.trim() + "%");
                indice++;
            }
            if (tieneCategoria) {
                ps.setInt(indice, idCategoria);
            }

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Producto p = leerProducto(rs);
                    lista.add(p);
                }
            }
        }
        return lista;
    }

    public Producto buscarPorId(int id) throws SQLException {
        String sql = "SELECT p.id, p.nombre, p.precio, p.stock, p.activo, p.id_categoria, c.nombre AS nombre_categoria, p.id_usuario "
                   + "FROM productos p INNER JOIN categorias c ON p.id_categoria = c.id "
                   + "WHERE p.id = ? AND p.activo = 1";

        try (Connection conn = ConexionBD.getInstancia().abrirConexion();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return leerProducto(rs);
                }
            }
        }
        return null;
    }

    public int insertar(Producto producto) throws SQLException {
        String sql = "INSERT INTO productos (nombre, precio, stock, activo, id_categoria, id_usuario) VALUES (?, ?, ?, 1, ?, ?)";

        try (Connection conn = ConexionBD.getInstancia().abrirConexion();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {

            ps.setString(1, producto.getNombre());
            ps.setDouble(2, producto.getPrecio());
            ps.setInt(3, producto.getStock());
            ps.setInt(4, producto.getIdCategoria());
            if (producto.getIdUsuario() != null) {
                ps.setInt(5, producto.getIdUsuario().intValue());
            } else {
                ps.setNull(5, Types.INTEGER);
            }

            ps.executeUpdate();
            try (ResultSet rs = ps.getGeneratedKeys()) {
                if (rs.next()) {
                    int nuevoId = rs.getInt(1);
                    producto.setId(nuevoId);
                    return nuevoId;
                }
            }
        }
        return 0;
    }

    public boolean actualizar(Producto producto) throws SQLException {
        String sql = "UPDATE productos SET nombre = ?, precio = ?, stock = ?, id_categoria = ? WHERE id = ? AND activo = 1";

        try (Connection conn = ConexionBD.getInstancia().abrirConexion();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, producto.getNombre());
            ps.setDouble(2, producto.getPrecio());
            ps.setInt(3, producto.getStock());
            ps.setInt(4, producto.getIdCategoria());
            ps.setInt(5, producto.getId());
            return ps.executeUpdate() > 0;
        }
    }

    public boolean eliminarLogico(int id) throws SQLException {
        String sql = "UPDATE productos SET activo = 0 WHERE id = ? AND activo = 1";

        try (Connection conn = ConexionBD.getInstancia().abrirConexion();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        }
    }

    private Producto leerProducto(ResultSet rs) throws SQLException {
        Producto p = new Producto();
        p.setId(rs.getInt("id"));
        p.setNombre(rs.getString("nombre"));
        p.setPrecio(rs.getDouble("precio"));
        p.setStock(rs.getInt("stock"));
        p.setActivo(rs.getBoolean("activo"));
        p.setIdCategoria(rs.getInt("id_categoria"));
        p.setNombreCategoria(rs.getString("nombre_categoria"));
        int idUser = rs.getInt("id_usuario");
        if (!rs.wasNull()) {
            p.setIdUsuario(Integer.valueOf(idUser));
        }
        p.setProveedoresTexto(proveedorDAO.obtenerNombresPorProducto(p.getId()));
        p.setProveedoresIds(proveedorDAO.obtenerIdsPorProducto(p.getId()));
        return p;
    }
}
