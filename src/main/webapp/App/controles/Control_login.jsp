<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ include file="../conexion/Conexion.jsp" %> <%-- ¡Aquí se incluye tu Conexion.jsp! --%>
<%@page import="java.sql.PreparedStatement" %>
<%@page import="java.sql.ResultSet" %>
<%@page import="java.sql.SQLException" %>
<%@page import="jakarta.servlet.http.HttpSession" %>
<%@page import="java.net.URLEncoder" %>

<%
    // Configuración para evitar caché
    response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
    response.setHeader("Pragma", "no-cache");
    response.setDateHeader("Expires", 0);
    response.setContentType("text/plain;charset=UTF-8");

    String usuario = request.getParameter("usuario");
    String contrasena = request.getParameter("contrasena");

    PreparedStatement ps = null;
    ResultSet rs = null;
    // Connection conn ya está declarada e inicializada por Conexion.jsp

    try {
        // Verificar si la conexión fue exitosa en Conexion.jsp
        if (conn == null) {
            String errorMessage = URLEncoder.encode("Error de conexión a la base de datos. Por favor, intente de nuevo más tarde.", "UTF-8");
            // CORRECCIÓN: Redirigir a la ruta correcta de login.jsp
            response.sendRedirect("Login.jsp?error=" + errorMessage);
            return; // Detener la ejecución si no hay conexión
        }

        // Modificación: Unir con la tabla 'puesto' para obtener el nombre del rol
        String sql = "SELECT u.id, u.nombre, p.rol FROM Usuarios u JOIN puesto p ON u.rol = p.id WHERE u.usuario = ? AND u.contrasena = ?";
        ps = conn.prepareStatement(sql);
        ps.setString(1, usuario);
        ps.setString(2, contrasena);
        rs = ps.executeQuery();

        if (rs.next()) {
            // Credenciales correctas
            int idUsuario = rs.getInt("id");
            String nombreUsuario = rs.getString("nombre");
            String rolUsuario = rs.getString("rol"); // Obtener el nombre del rol

            // Guardar el ID, nombre y rol del usuario en la sesión
            HttpSession sesion = request.getSession();
            // Cambiado a nombres de atributos consistentes con Facturacion.jsp y Usuarios.jsp
            sesion.setAttribute("idUsuarioLogueado", idUsuario);
            sesion.setAttribute("nombreUsuarioLogueado", nombreUsuario);
            sesion.setAttribute("rolUsuarioLogueado", rolUsuario); 

            // Redirigir al usuario a la página principal o a la de Clientes (o la que sea tu dashboard)
            response.sendRedirect("../vista/Clientes.jsp"); 
        } else {
            // Credenciales incorrectas
            String errorMessage = URLEncoder.encode("Usuario o contraseña incorrectos.", "UTF-8");
            response.sendRedirect("../vista/Login.jsp?error=" + errorMessage);
        }
    } catch (SQLException e) {
        e.printStackTrace();
        String errorMessage = URLEncoder.encode("Error de base de datos al intentar iniciar sesión: " + e.getMessage(), "UTF-8");
        response.sendRedirect("../vista/Login.jsp?error=" + errorMessage);
    } catch (Exception e) {
        e.printStackTrace();
        String errorMessage = URLEncoder.encode("Ocurrió un error inesperado al iniciar sesión: " + e.getMessage(), "UTF-8");
        response.sendRedirect("../vista/Login.jsp?error=" + errorMessage);
    } finally {
        // Cerrar recursos
        if (rs != null) try { rs.close(); } catch (SQLException e) { System.err.println("Error closing ResultSet: " + e.getMessage()); }
        if (ps != null) try { ps.close(); } catch (SQLException e) { System.err.println("Error closing PreparedStatement: " + e.getMessage()); }
        // Asegurarse de cerrar la conexión si no es nula
        if (conn != null) try { conn.close(); } catch (SQLException e) { System.err.println("Error closing Connection: " + e.getMessage()); }
    }
%>
