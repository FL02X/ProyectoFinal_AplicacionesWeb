package com.modelo;

import java.sql.Timestamp;

public class Usuario {

    private int id;
    private String usuario;
    private String passwordHash;
    private int intentosFallidos;
    private boolean bloqueado;
    private Timestamp fechaBloqueo;

    public Usuario() {
    }

    public Usuario(int id, String usuario, int intentosFallidos, boolean bloqueado, Timestamp fechaBloqueo) {
        this.id = id;
        this.usuario = usuario;
        this.intentosFallidos = intentosFallidos;
        this.bloqueado = bloqueado;
        this.fechaBloqueo = fechaBloqueo;
    }

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public String getUsuario() {
        return usuario;
    }

    public void setUsuario(String usuario) {
        this.usuario = usuario;
    }

    public String getPasswordHash() {
        return passwordHash;
    }

    public void setPasswordHash(String passwordHash) {
        this.passwordHash = passwordHash;
    }

    public int getIntentosFallidos() {
        return intentosFallidos;
    }

    public void setIntentosFallidos(int intentosFallidos) {
        this.intentosFallidos = intentosFallidos;
    }

    public boolean isBloqueado() {
        return bloqueado;
    }

    public void setBloqueado(boolean bloqueado) {
        this.bloqueado = bloqueado;
    }

    public Timestamp getFechaBloqueo() {
        return fechaBloqueo;
    }

    public void setFechaBloqueo(Timestamp fechaBloqueo) {
        this.fechaBloqueo = fechaBloqueo;
    }
}
