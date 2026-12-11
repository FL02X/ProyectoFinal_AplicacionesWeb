package com.datos;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class ConexionBD {

    private static ConexionBD instancia;
    private static final String URL = "jdbc:sqlserver://sql.bsite.net\\MSSQL2016;databaseName=jlpalacio_itson2026;encrypt=false;trustServerCertificate=true;";
    private static final String USER = "jlpalacio_itson2026";
    private static final String PASSWORD = "itson2026";
    private static final String DRIVER = "com.microsoft.sqlserver.jdbc.SQLServerDriver";

    private ConexionBD() {
        try {
            Class.forName(DRIVER);
        } catch (ClassNotFoundException e) {
            throw new RuntimeException("No se encontro el driver de SQL Server: " + e.getMessage());
        }
    }

    public static ConexionBD getInstancia() {
        if (instancia == null) {
            instancia = new ConexionBD();
        }
        return instancia;
    }

    public Connection abrirConexion() throws SQLException {
        return DriverManager.getConnection(URL, USER, PASSWORD);
    }

    public static Connection getConexion() throws SQLException {
        return getInstancia().abrirConexion();
    }
}
