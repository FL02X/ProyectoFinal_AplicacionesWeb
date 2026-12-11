package com.datos;

import com.modelo.Proveedor;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class ProveedorDAO {

    public List<Proveedor> listar() throws SQLException {
        List<Proveedor> lista = new ArrayList<Proveedor>();
        String sql = "SELECT id, nombre, telefono, correo, activo FROM proveedores WHERE activo = 1 ORDER BY nombre ASC";

        try (Connection conn = ConexionBD.getInstancia().abrirConexion();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                Proveedor p = new Proveedor();
                p.setId(rs.getInt("id"));
                p.setNombre(rs.getString("nombre"));
                p.setTelefono(rs.getString("telefono"));
                p.setCorreo(rs.getString("correo"));
                p.setActivo(rs.getBoolean("activo"));
                lista.add(p);
            }
        }
        return lista;
    }

    public String obtenerNombresPorProducto(int idProducto) throws SQLException {
        String sql = "SELECT pr.nombre FROM producto_proveedor pp INNER JOIN proveedores pr ON pp.id_proveedor = pr.id WHERE pp.id_producto = ? ORDER BY pr.nombre ASC";
        StringBuilder texto = new StringBuilder();

        try (Connection conn = ConexionBD.getInstancia().abrirConexion();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, idProducto);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    if (texto.length() > 0) {
                        texto.append(", ");
                    }
                    texto.append(rs.getString("nombre"));
                }
            }
        }
        return texto.toString();
    }

    public String obtenerIdsPorProducto(int idProducto) throws SQLException {
        String sql = "SELECT id_proveedor FROM producto_proveedor WHERE id_producto = ? ORDER BY id_proveedor ASC";
        StringBuilder ids = new StringBuilder();

        try (Connection conn = ConexionBD.getInstancia().abrirConexion();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, idProducto);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    if (ids.length() > 0) {
                        ids.append(",");
                    }
                    ids.append(rs.getInt("id_proveedor"));
                }
            }
        }
        return ids.toString();
    }

    public void guardarProveedoresDeProducto(int idProducto, String[] idsProveedores) throws SQLException {
        String sqlBorrar = "DELETE FROM producto_proveedor WHERE id_producto = ?";
        String sqlInsertar = "INSERT INTO producto_proveedor (id_producto, id_proveedor, precio_compra) VALUES (?, ?, 0)";

        try (Connection conn = ConexionBD.getInstancia().abrirConexion()) {
            try (PreparedStatement psBorrar = conn.prepareStatement(sqlBorrar)) {
                psBorrar.setInt(1, idProducto);
                psBorrar.executeUpdate();
            }

            if (idsProveedores != null) {
                try (PreparedStatement psInsertar = conn.prepareStatement(sqlInsertar)) {
                    for (int i = 0; i < idsProveedores.length; i++) {
                        int idProv = Integer.parseInt(idsProveedores[i]);
                        psInsertar.setInt(1, idProducto);
                        psInsertar.setInt(2, idProv);
                        psInsertar.executeUpdate();
                    }
                }
            }
        }
    }
}
