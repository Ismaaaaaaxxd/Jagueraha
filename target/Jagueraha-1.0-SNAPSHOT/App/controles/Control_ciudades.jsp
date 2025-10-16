<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ include file="../conexion/Conexion.jsp" %>
<%@page import="java.sql.PreparedStatement" %>
<%@page import="java.sql.ResultSet" %>
<%@page import="java.sql.SQLException" %>
<%@page import="jakarta.servlet.http.HttpServletResponse" %>

<%
    response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
    response.setHeader("Pragma", "no-cache");
    response.setDateHeader("Expires", 0);
    response.setContentType("text/plain;charset=UTF-8");

    PreparedStatement ps = null;
    ResultSet rs = null;

    String tipo = request.getParameter("campo");
    String ciudad = request.getParameter("ciudad") != null ? request.getParameter("ciudad").trim() : "";
    String pk = request.getParameter("pk");

    try {
        if (conn == null) {
            out.print("error_bd: No se pudo conectar a la base de datos.");
            return;
        }
        if (tipo == null || tipo.isEmpty()) {
            out.print("error: tipo de operación no especificado");
            return;
        }

        switch (tipo) {
            case "guardar":
                if (ciudad.isEmpty()) {
                    out.print("nombre_vacio");
                    break;
                }
                ps = conn.prepareStatement("SELECT COUNT(*) FROM Ciudades WHERE LOWER(nombre) = LOWER(?)");
                ps.setString(1, ciudad);
                rs = ps.executeQuery();
                if (rs.next() && rs.getInt(1) > 0) {
                    out.print("ciudad_existe");
                    break;
                }
                rs.close();
                ps.close();
                
                ps = conn.prepareStatement("INSERT INTO Ciudades(nombre) VALUES(?)");
                ps.setString(1, ciudad);
                ps.executeUpdate();
                out.print("exito");
                break;

            case "modificar":
                if (ciudad.isEmpty()) {
                    out.print("nombre_vacio");
                    break;
                }
                if (pk == null || pk.isEmpty()) {
                    out.print("error: ID no especificado");
                    break;
                }
                ps = conn.prepareStatement("SELECT COUNT(*) FROM Ciudades WHERE LOWER(nombre) = LOWER(?) AND id <> ?");
                ps.setString(1, ciudad);
                ps.setInt(2, Integer.parseInt(pk));
                rs = ps.executeQuery();
                if (rs.next() && rs.getInt(1) > 0) {
                    out.print("ciudad_existe");
                    break;
                }
                rs.close();
                ps.close();

                ps = conn.prepareStatement("UPDATE Ciudades SET nombre=? WHERE id=?");
                ps.setString(1, ciudad);
                ps.setInt(2, Integer.parseInt(pk));
                if (ps.executeUpdate() > 0) {
                    out.print("exito");
                } else {
                    out.print("no_encontrado");
                }
                break;

            case "listar":
                ps = conn.prepareStatement("SELECT id, nombre FROM Ciudades ORDER BY nombre ASC");
                rs = ps.executeQuery();
                while (rs.next()) {
        %>
            <tr>
                <td><%= rs.getInt("id") %></td>
                <td><%= rs.getString("nombre") %></td>
                <td>
                    <a style="cursor: pointer" onclick="datosModif('<%= rs.getInt("id") %>', '<%= rs.getString("nombre").replace("'", "\\'") %>')">
                        <i class="fas fa-edit" style="color:green"></i>
                    </a>
                    <a style="cursor: pointer" onclick="dell(<%= rs.getInt("id") %>)">
                        <i class="fas fa-trash-alt" style="color:red"></i>
                    </a>
                        <a href="${pageContext.request.contextPath}/reporteCiudadPorId?id=<%= rs.getString("id")%>" target="_blank" class="nav-icon bi bi-printer" title="Imprimir"></a>
                </td>
            </tr>
        <%
                }
                break;

            case "eliminar":
                if (pk == null || pk.isEmpty()) {
                    out.print("error: ID no especificado");
                    break;
                }
                
                ps = conn.prepareStatement("DELETE FROM Ciudades WHERE id=?");
                ps.setInt(1, Integer.parseInt(pk));
                if (ps.executeUpdate() > 0) {
                    out.print("exito");
                } else {
                    out.print("no_encontrado");
                }
                break;

            default:
                out.print("error: tipo de operación no reconocido");
                break;
        }
    } catch (Exception e) {
        e.printStackTrace();
        out.print("error_bd: " + e.getMessage());
    } finally {
        if (rs != null) try { rs.close(); } catch (SQLException ignore) {}
        if (ps != null) try { ps.close(); } catch (SQLException ignore) {}
        if (conn != null) try { conn.close(); } catch (SQLException ignore) {}
    }
%>