package com.filtros;

import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.io.PrintWriter;

public class AuthFilter implements Filter {

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse res = (HttpServletResponse) response;

        String ruta = req.getRequestURI().substring(req.getContextPath().length());

        boolean esPublica = ruta.equals("")
                || ruta.equals("/")
                || ruta.equals("/index.jsp")
                || ruta.equals("/LoginServlet")
                || ruta.equals("/LogoutServlet")
                || ruta.equals("/error404.jsp")
                || ruta.equals("/error500.jsp")
                || ruta.startsWith("/css/")
                || ruta.startsWith("/js/");

        if (esPublica) {
            chain.doFilter(request, response);
            return;
        }

        HttpSession sesion = req.getSession(false);
        boolean autenticado = (sesion != null && sesion.getAttribute("usuario") != null);

        if (!autenticado) {
            if (ruta.startsWith("/api/")) {
                res.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
                res.setContentType("application/json");
                res.setCharacterEncoding("UTF-8");
                try (PrintWriter out = res.getWriter()) {
                    out.print("{\"error\":\"Sesion no iniciada. Debes iniciar sesion primero.\"}");
                }
            } else {
                res.sendRedirect(req.getContextPath() + "/index.jsp");
            }
            return;
        }

        res.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
        res.setHeader("Pragma", "no-cache");
        res.setDateHeader("Expires", 0);

        chain.doFilter(request, response);
    }
}
