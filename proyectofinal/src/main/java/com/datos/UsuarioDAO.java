package com.datos;

import com.modelo.Usuario;
import java.io.UnsupportedEncodingException;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class UsuarioDAO {

    public static String cifrarSHA512(String passwordPlana) {
        try {
            MessageDigest md = MessageDigest.getInstance("SHA-512");
            byte[] digest = md.digest(passwordPlana.getBytes("UTF-8"));
            StringBuilder sb = new StringBuilder();
            for (int i = 0; i < digest.length; i++) {
                sb.append(String.format("%02x", digest[i]));
            }
            return sb.toString().toUpperCase();
        } catch (UnsupportedEncodingException e) {
            throw new RuntimeException("Error al cifrar: " + e.getMessage());
        } catch (NoSuchAlgorithmException e) {
            throw new RuntimeException("Error al cifrar: " + e.getMessage());
        }
    }

    public List<Usuario> listar() throws SQLException {
        List<Usuario> lista = new ArrayList<Usuario>();
        String sql = "SELECT id, usuario, intentos_fallidos, bloqueado, fecha_bloqueo FROM usuarios ORDER BY id DESC";

        try (Connection conn = ConexionBD.getInstancia().abrirConexion();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                Usuario u = new Usuario();
                u.setId(rs.getInt("id"));
                u.setUsuario(rs.getString("usuario"));
                u.setIntentosFallidos(rs.getInt("intentos_fallidos"));
                u.setBloqueado(rs.getBoolean("bloqueado"));
                u.setFechaBloqueo(rs.getTimestamp("fecha_bloqueo"));
                lista.add(u);
            }
        }
        return lista;
    }

    public boolean insertar(String nombreUsuario, String passwordPlana) throws SQLException {
        String sql = "INSERT INTO usuarios (usuario, password_hash, intentos_fallidos, bloqueado, fecha_bloqueo) VALUES (?, ?, 0, 0, NULL)";
        String hashCifrado = cifrarSHA512(passwordPlana);

        try (Connection conn = ConexionBD.getInstancia().abrirConexion();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, nombreUsuario);
            ps.setString(2, hashCifrado);
            return ps.executeUpdate() > 0;
        }
    }

    public boolean actualizar(int id, String nombreUsuario, boolean bloqueado, String nuevaPassPlana) throws SQLException {
        boolean actualizaPass = (nuevaPassPlana != null && !nuevaPassPlana.trim().isEmpty());
        String sql;

        if (actualizaPass) {
            sql = "UPDATE usuarios SET usuario = ?, bloqueado = ?, password_hash = ? WHERE id = ?";
        } else {
            sql = "UPDATE usuarios SET usuario = ?, bloqueado = ? WHERE id = ?";
        }

        try (Connection conn = ConexionBD.getInstancia().abrirConexion();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, nombreUsuario);
            ps.setBoolean(2, bloqueado);

            if (actualizaPass) {
                ps.setString(3, cifrarSHA512(nuevaPassPlana));
                ps.setInt(4, id);
            } else {
                ps.setInt(3, id);
            }
            return ps.executeUpdate() > 0;
        }
    }

    public boolean desbloquear(int id) throws SQLException {
        String sql = "UPDATE usuarios SET intentos_fallidos = 0, bloqueado = 0, fecha_bloqueo = NULL WHERE id = ?";
        try (Connection conn = ConexionBD.getInstancia().abrirConexion();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        }
    }

    public boolean eliminar(int id) throws SQLException {
        String sql = "DELETE FROM usuarios WHERE id = ?";
        try (Connection conn = ConexionBD.getInstancia().abrirConexion();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        }
    }
}
