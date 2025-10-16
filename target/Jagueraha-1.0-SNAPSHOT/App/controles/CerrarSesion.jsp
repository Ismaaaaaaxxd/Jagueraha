<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    // Invalida la sesión actual
    session.invalidate();

    // Redirige al usuario a la página de login
    // Es importante usar una ruta absoluta o relativa correcta desde la raíz de la aplicación
    response.sendRedirect("../vista/Login.jsp"); // Ajusta esta ruta si tu Login.jsp está en otro lugar
%>
