package com.modelo;

public class Producto {

    private int id;
    private String nombre;
    private double precio;
    private int stock;
    private boolean activo;
    private int idCategoria;
    private String nombreCategoria;
    private Integer idUsuario;
    private String proveedoresTexto;
    private String proveedoresIds;

    public Producto() {
    }

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public String getNombre() {
        return nombre;
    }

    public void setNombre(String nombre) {
        this.nombre = nombre;
    }

    public double getPrecio() {
        return precio;
    }

    public void setPrecio(double precio) {
        this.precio = precio;
    }

    public int getStock() {
        return stock;
    }

    public void setStock(int stock) {
        this.stock = stock;
    }

    public boolean isActivo() {
        return activo;
    }

    public void setActivo(boolean activo) {
        this.activo = activo;
    }

    public int getIdCategoria() {
        return idCategoria;
    }

    public void setIdCategoria(int idCategoria) {
        this.idCategoria = idCategoria;
    }

    public String getNombreCategoria() {
        return nombreCategoria;
    }

    public void setNombreCategoria(String nombreCategoria) {
        this.nombreCategoria = nombreCategoria;
    }

    public Integer getIdUsuario() {
        return idUsuario;
    }

    public void setIdUsuario(Integer idUsuario) {
        this.idUsuario = idUsuario;
    }

    public String getProveedoresTexto() {
        return proveedoresTexto;
    }

    public void setProveedoresTexto(String proveedoresTexto) {
        this.proveedoresTexto = proveedoresTexto;
    }

    public String getProveedoresIds() {
        return proveedoresIds;
    }

    public void setProveedoresIds(String proveedoresIds) {
        this.proveedoresIds = proveedoresIds;
    }
}
